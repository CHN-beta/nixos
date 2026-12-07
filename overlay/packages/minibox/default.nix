{
  stdenvNoCC,
  fetchPnpmDeps,
  lib,
  pnpmConfigHook,
  nodejs,
  pnpm,
}:
stdenvNoCC.mkDerivation rec {
  pname = "minibox";
  version = "0.1.0";
  src = ./.;
  nativeBuildInputs = [
    pnpmConfigHook
    nodejs
    pnpm
  ];
  pnpmDeps = fetchPnpmDeps {
    inherit pname version src;
    fetcherVersion = 5;
    hash = "sha256-PRJP8Hx1qDyDLzwfcJIsiJYrkV4RMWFv/Y2WoJY6a0g=";
  };
  buildPhase = ''
    runHook preBuild
    pnpm build
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r .next/standalone/{*,.*} $out
    cp -r public $out
    cp -r .next/static $out/.next/static
    rm $out/node_modules/.pnpm/node_modules/semver
    runHook postInstall
  '';
}
