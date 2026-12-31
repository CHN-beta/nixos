{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  cacert,
  cmake,
  curl,
  git,
  ninja,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  python3,
  zstd,
  rocmPackages,
  amdgpuTargets ? [ "gfx1151" ],
}:

let
  rev = "ca2bea57ff07ab64cc8ec3b6ce21e08dd39e349b";
  version = "0-unstable-2026-12-21";

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "hrx-system";
    inherit rev;
    hash = "sha256-L/bn2NALmKVoG99tchJUQSJgDEirRBLuip2oeqWQyZE=";
  };

  deps = stdenvNoCC.mkDerivation {
    pname = "hrx-system-deps";
    inherit version src;
    nativeBuildInputs = [
      cacert
      curl
      python3
    ];
    dontConfigure = true;
    buildPhase = ''
      runHook preBuild
      python3 ${./hrx-deps.py} fetch . "$out"
      runHook postBuild
    '';
    dontInstall = true;
    dontFixup = true;
    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-GOUMx81BvlVjpqlqPQgfNC7sEsl3rNmiMJIM2V5NLUE=";
  };

  serveWebDeps = fetchPnpmDeps {
    pname = "hrx-loom-serve-web-deps";
    inherit version;
    src = "${src}/build_tools/serve_web";
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = "sha256-gNxP7KLjj3aeVqgi3KnW6JmXgxJWkAH3tMn7uvOP5xg=";
  };

  loomTools = [
    "loom-serve"
    "loom-compile"
    "loom-import-cxx"
    "loom-format"
    "loom-benchmark"
    "loom-test"
  ];

  fetchPython = python3.withPackages (ps: [
    ps.huggingface-hub
    ps.pyyaml
    ps.tqdm
  ]);

  targetList = lib.concatStringsSep ";" amdgpuTargets;
in
rocmPackages.llvm.rocmClangStdenv.mkDerivation {
  pname = "hrx-loom";
  inherit version src;

  postPatch = ''
    python3 ${./hrx-deps.py} rewrite . "${deps}"
    substituteInPlace build_tools/serve_web/CMakeLists.txt \
      --replace-fail \
        'COMMAND ''${_install} install --frozen-lockfile --ignore-scripts' \
        'COMMAND ${pnpm_10}/bin/pnpm install --offline --frozen-lockfile --ignore-scripts'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    git
    nodejs
    pnpm_10
    python3
    zstd
    rocmPackages.llvm.clang
  ];

  env.npm_config_manage_package_manager_versions = "false";

  preBuild = ''
    export HOME="$TMPDIR"
    mkdir -p "$TMPDIR/pnpm-store"
    tar --zstd -xf "${serveWebDeps}/pnpm-store.tar.zst" -C "$TMPDIR/pnpm-store"
    chmod -R u+w "$TMPDIR/pnpm-store"
    export npm_config_store_dir="$TMPDIR/pnpm-store"
  '';

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DIREE_ROCM_DEPENDENCY_MODE=pinned"
    "-DIREE_HAL_AMDGPU_TARGETS=${targetList}"
    "-DIREE_HAL_AMDGPU_DEVICE_TOOLCHAIN=llvm-tools"
    "-DIREE_HAL_AMDGPU_DEVICE_TOOLCHAIN_LLVM_TOOLS_DIR=${rocmPackages.llvm.clang}/bin"
    "-DIREE_HAL_AMDGPU_DEVICE_TOOLCHAIN_ROCM_DEVICE_LIB_PATH=${rocmPackages.rocm-device-libs}/amdgcn/bitcode"
    "-DIREE_BUILD_TESTS=OFF"
    "-DIREE_ENABLE_WERROR_FLAG=OFF"
    "-DCMAKE_EXE_LINKER_FLAGS=-fuse-ld=lld"
    "-DCMAKE_SHARED_LINKER_FLAGS=-fuse-ld=lld"
    "-DCMAKE_MODULE_LINKER_FLAGS=-fuse-ld=lld"
    "-DLOOM_TARGET_ALL_AMD=ON"
    "-DLOOM_ARCH_AMDGPU_TARGETS=${targetList}"
    "-DLOOM_IMPORT_CXX=ON"
  ];

  ninjaFlags =
    [
      "libhrx/tools/hrx-info"
      "runtime/src/iree/tools/iree-profile/iree-profile"
    ]
    ++ map (tool: "loom/src/loom/tools/${tool}/${tool}") loomTools;

  installPhase = ''
    runHook preInstall
    install -Dm755 libhrx/tools/hrx-info $out/bin/hrx-info
    install -Dm755 runtime/src/iree/tools/iree-profile/iree-profile $out/bin/iree-profile
    for tool in ${lib.concatStringsSep " " loomTools}; do
      install -Dm755 "loom/src/loom/tools/$tool/$tool" "$out/bin/$tool"
    done
    mkdir -p "$out/share/loom"
    cp -r "$src/loom/py" "$out/share/loom/py"
    cat > $out/bin/loom-fetch <<EOF
    #!${fetchPython}/bin/python3
    import sys
    sys.path.insert(0, "$out/share/loom/py")
    from loom.model.fetch_main import main
    sys.exit(main())
    EOF
    chmod +x $out/bin/loom-fetch
    runHook postInstall
  '';

  passthru = { inherit deps serveWebDeps rev; };

  meta = {
    description = "AMD HRX Loom compiler, runtime, and serving tools built from source";
    homepage = "[https://github.com/ROCm/hrx](https://github.com/ROCm/hrx)Cm/hrx-system)";
    license = with lib.licenses; [
      asl20
      llvm-exception
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "loom-serve";
  };
}
