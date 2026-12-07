{
  stdenv,
  lib,
  nodejs,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  makeWrapper,
  python3,
  dart-sass,
  node-gyp,
  bash,
  jemalloc,
  ffmpeg-headless,
  src,
  pnpmDepsHash,
}:
let
  pnpm = pnpm_12;
  packageJson = builtins.fromJSON (builtins.readFile "${src}/package.json");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "misskey";
  version = packageJson.version;

  inherit src;

  postPatch = ''
    substituteInPlace pnpm-workspace.yaml \
      --replace-fail 'engineStrict: true' 'engineStrict: false'
  '';

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    makeWrapper
    python3
    dart-sass
    node-gyp # for sharp and re2
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      postPatch
      ;
    inherit pnpm;
    fetcherVersion = 5;
    hash = pnpmDepsHash;
  };

  env = {
    CYPRESS_INSTALL_BINARY = "0";
    NODE_ENV = "production";
    PNPM_CONFIG_VERIFY_DEPS_BEFORE_RUN = "false";
  };

  preBuild = ''
    patchShebangs packages/*/node_modules/.bin
    patchShebangs packages/*/*/node_modules/.bin
    patchShebangs packages-private/*/node_modules/.bin
  '';

  buildPhase = ''
    runHook preBuild

    # https://github.com/NixOS/nixpkgs/pull/296697/files#r1617546739
    (
      cd node_modules/.pnpm/node_modules/v-code-diff
      pnpm run postinstall
    )

    # https://github.com/NixOS/nixpkgs/pull/296697/files#r1617595593
    export npm_config_nodedir=${nodejs}
    (
      cd node_modules/.pnpm/node_modules/re2
      pnpm run rebuild --nodedir=${nodejs}
    )

    # Force sass-embedded npm package to use our dart-sass instead of bundled binaries.
    substituteInPlace node_modules/.pnpm/sass-embedded@*/node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'

    pnpm build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    sed -i '/"packageManager":/d' package.json
    cp -r . $out
    mkdir -p $out/files

    makeWrapper ${pnpm}/bin/pnpm $out/bin/misskey \
      --add-flag "--config.store-dir=/tmp/pnpm-store" \
      --add-flag "--config.verify-deps-before-run=false" \
      --add-flag run \
      --add-flag migrateandstart \
      --set-default NODE_ENV production \
      --set COREPACK_ENABLE_STRICT 0 \
      --prefix PATH : ${
        lib.makeBinPath [
          nodejs
          pnpm
          bash
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          jemalloc
          ffmpeg-headless
          stdenv.cc.cc
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "Open source, federated social media platform";
    homepage = "https://misskey-hub.net/";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.unix;
    mainProgram = "misskey";
  };
})
