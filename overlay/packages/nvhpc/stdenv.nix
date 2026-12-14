{
  src,
  stdenv,
  lib,
  autoPatchelfHook,
  wrapCCWith,
  overrideCC,
  makeSetupHook,
  writeScript,
  overrideInStdenv,
  symlinkJoin,
  patchelf,
  gcc,
  glibc,
  zlib,
  zstd,
  flock,
  numactl,
  bash,
  cudaPackages_13_4,
  cudaPackages ? cudaPackages_13_4,
}:
let
  cudaRoot = symlinkJoin {
    name = "nvhpc-cuda-${src.cudaVersion}";
    paths = [
      cudaPackages.cuda_nvcc
      cudaPackages.cuda_cudart
      cudaPackages.cuda_culibos
      cudaPackages.cuda_crt
      cudaPackages.cccl
    ];
    postBuild = ''
      if [ -d "$out/lib" ] && [ ! -e "$out/lib64" ]; then
        ln -s lib "$out/lib64"
      fi
      if [ -d "$out/lib/stubs" ] && [ ! -e "$out/targets/x86_64-linux/lib/stubs" ]; then
        mkdir -p "$out/targets/x86_64-linux/lib"
        ln -s ../../../lib/stubs "$out/targets/x86_64-linux/lib/stubs"
      fi
    '';
  };

  mathRoot = symlinkJoin {
    name = "nvhpc-math-libs-${src.cudaVersion}";
    paths = [
      cudaPackages.libcublas.lib
      cudaPackages.libcublas.include
      cudaPackages.libcufft.lib
      cudaPackages.libcufft.include
      cudaPackages.libcusolver.lib
      cudaPackages.libcusolver.include
      cudaPackages.libcurand.lib
      cudaPackages.libcurand.include
      cudaPackages.libnvjitlink.lib
      cudaPackages.libcusparse.lib
      cudaPackages.libcusparse.include
    ];
    postBuild = ''
      if [ -d "$out/lib" ] && [ ! -e "$out/lib64" ]; then
        ln -s lib "$out/lib64"
      fi
    '';
  };

  ncclRoot = symlinkJoin {
    name = "nvhpc-nccl-${src.cudaVersion}";
    paths = [
      cudaPackages.nccl.out
      cudaPackages.nccl.dev
    ];
    postBuild = ''
      if [ -d "$out/lib" ] && [ ! -e "$out/lib64" ]; then
        ln -s lib "$out/lib64"
      fi
    '';
  };

  runtimeLibDirs = [
    "${nvhpc.lib}/lib"
    "${nvhpc.qd}/lib"
    "${cudaPackages.cuda_cudart}/lib"
    "${cudaPackages.libcublas.lib}/lib"
    "${cudaPackages.libcufft.lib}/lib"
    "${cudaPackages.libcusolver.lib}/lib"
    "${cudaPackages.libcurand.lib}/lib"
    "${cudaPackages.libnvjitlink.lib}/lib"
    "${cudaPackages.libcusparse.lib}/lib"
    "${cudaPackages.nccl.out}/lib"
  ];

  nvhpc = stdenv.mkDerivation {
    pname = "nvhpc";
    inherit (src) src version;
    outputs = [
      "out"
      "lib"
      "qd"
    ];
    buildInputs = [
      stdenv.cc.cc.lib
      zlib
      zstd
      numactl
    ];
    nativeBuildInputs = [
      autoPatchelfHook
      flock
    ];
    langFortran = true;
    dontConfigure = true;
    dontBuild = true;
    dontMoveLib64 = true;
    # Keep $qd/include intact instead of moving it to $out/include
    outputInclude = "qd";
    installPhase = ''
      mkdir -p $out $lib/lib

      # Keep only compilers/ from the NVHPC tarball; cuda/math_libs/comm_libs are provided by nixpkgs cudaPackages.
      rm -rf install_components/Linux_x86_64/${src.version}/{cuda,math_libs,comm_libs,profilers,examples,REDIST}

      # Mount nixpkgs cudaPackages before running install so makelocalrc sees cuda/${src.cudaVersion}
      mkdir -p $out/Linux_x86_64/${src.version}/cuda \
               $out/Linux_x86_64/${src.version}/math_libs \
               $out/Linux_x86_64/${src.version}/comm_libs/${src.cudaVersion}
      ln -s ${cudaRoot} $out/Linux_x86_64/${src.version}/cuda/${src.cudaVersion}
      ln -s ${mathRoot} $out/Linux_x86_64/${src.version}/math_libs/${src.cudaVersion}
      ln -s ${ncclRoot} $out/Linux_x86_64/${src.version}/comm_libs/${src.cudaVersion}/nccl

      sed -i 's|/bin/chmod|chmod|g' install_components/install
      sed -i 's|/sbin/ldconfig|ldconfig|g' install_components/install
      patchShebangs install_components/Linux_x86_64/${src.version}/compilers/bin/makelocalrc
      sed -i '/makelocalrc executed by/d' install_components/Linux_x86_64/${src.version}/compilers/bin/makelocalrc

      NVHPC_SILENT=true NVHPC_INSTALL_DIR=$out NVHPC_INSTALL_TYPE=single ./install_components/install

      rm -f $out/Linux_x86_64/${src.version}/compilers/bin/{ncu,nsys}-ui
      # Remove legacy CUDA 12.x Fortran runtime libraries
      rm -f $out/Linux_x86_64/${src.version}/compilers/lib/libcudafor_12*.{a,so} \
            $out/Linux_x86_64/${src.version}/compilers/lib/libcudaforwraptensor_12*

      # Split runtime shared libraries into $lib/lib and symlink back into $out for link-time -L lookups
      for f in $out/Linux_x86_64/${src.version}/compilers/lib/*.so*; do
        [ -e "$f" ] || [ -L "$f" ] || continue
        base=$(basename "$f")
        mv "$f" "$lib/lib/$base"
        ln -s "$lib/lib/$base" "$f"
      done

      # Split compilers/extras/qd into $qd and symlink back
      mv $out/Linux_x86_64/${src.version}/compilers/extras/qd $qd
      ln -s $qd $out/Linux_x86_64/${src.version}/compilers/extras/qd

      addAutoPatchelfSearchPath $lib/lib
      addAutoPatchelfSearchPath $qd/lib
      if [ -d "${cudaRoot}/targets/x86_64-linux/lib/stubs" ]; then
        addAutoPatchelfSearchPath ${cudaRoot}/targets/x86_64-linux/lib/stubs
      elif [ -d "${cudaRoot}/lib/stubs" ]; then
        addAutoPatchelfSearchPath ${cudaRoot}/lib/stubs
      fi

      # fix /usr/lib/crt1.o impure path used in link
      cat >> $out/Linux_x86_64/${src.version}/compilers/bin/localrc << EOF

      set DEFLIBDIR=${glibc}/lib;
      set DEFSTDOBJDIR=${glibc}/lib;
      EOF
    '';
    passthru = {
      inherit
        src
        cudaCapability
        cudaRoot
        mathRoot
        ncclRoot
        buildEnv
        runEnv
        ;
    };
  };
  compilerDir = "${nvhpc}/Linux_x86_64/${src.version}/compilers";
  cudaCapability = builtins.concatStringsSep "," (
    (builtins.map (
      cap: "cc${builtins.replaceStrings [ "." ] [ "" ] cap}"
    ) cudaPackages.flags.cudaCapabilities)
    ++ [ "cuda${src.cudaVersion}" ]
  );
  buildEnv = makeSetupHook { name = "nvhpcBuildEnv"; } (
    writeScript "nvhpcBuildEnv" ''
      addNvhpcEnv() {
        addToSearchPath PATH ${compilerDir}/bin
        addToSearchPath PATH ${gcc.cc}/bin
      }
      addEnvHooks "$hostOffset" addNvhpcEnv

      stripNvhpcCompilerRpath() {
        local prefix="$1"
        [ -d "$prefix" ] || return 0
        while IFS= read -r -d "" f; do
          isELF "$f" || continue
          local rpath
          rpath=$(${patchelf}/bin/patchelf --print-rpath "$f" 2>/dev/null || true)
          case "$rpath" in
            *"${nvhpc}"*|*"${cudaRoot}"*|*"${mathRoot}"*|*"${ncclRoot}"*)
              local new_rpath=""
              local IFS=:
              for p in $rpath; do
                case "$p" in
                  "${nvhpc}"*|"${cudaRoot}"*|"${mathRoot}"*|"${ncclRoot}"*) ;;
                  "") ;;
                  *) new_rpath="''${new_rpath:+$new_rpath:}$p" ;;
                esac
              done
              ${patchelf}/bin/patchelf --set-rpath "$new_rpath" "$f"
              ;;
          esac
        done < <(find "$prefix" -type f -print0)
      }
      fixupOutputHooks+=(stripNvhpcCompilerRpath)
    ''
  );
  runEnv = writeScript "nvhpcRunEnv" ''
    #!${bash}/bin/bash
    # NVPL need this to load libgomp.so (actually libnvomp.so) from nvhpc instead of from gcc
    # https://docs.nvidia.com/nvpl/
    export LD_LIBRARY_PATH=${nvhpc.lib}/lib:${nvhpc.qd}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    # allow access to libcuda.so
    export LD_LIBRARY_PATH=/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    # set NCCL_SOCKET_IFNAME to lo if not set
    if [ -z "$NCCL_SOCKET_IFNAME" ]; then
      export NCCL_SOCKET_IFNAME==lo
    fi
    exec "$@"
  '';
  wrapper =
    (wrapCCWith {
      cc = nvhpc;
      extraBuildCommands = ''
        echo "-L${gcc.cc.libgcc.lib}/lib" >> $out/nix-support/cc-ldflags
        ${lib.concatMapStringsSep "\n" (
          d: ''echo "-rpath ${d}" >> $out/nix-support/cc-ldflags''
        ) runtimeLibDirs}

        ${lib.optionalString (stdenv.hostPlatform.gcc.arch or null != null) ''
          echo "-tp=${stdenv.hostPlatform.gcc.arch}" >> $out/nix-support/cc-cflags-before
        ''}
        echo "-gpu=${cudaCapability}" >> $out/nix-support/cc-cflags-before

        echo "-noswitcherror" >> $out/nix-support/cc-cflags
        # print verbose output for debugging
        # echo "-v" >> $out/nix-support/cc-cflags

        # echo "" > $out/nix-support/add-hardening.sh

        # substitute -idirafter in libc-cflags
        # somehow -isystem does not work
        sed -i 's/-idirafter/-I/g' $out/nix-support/libc-cflags

        for i in nvc nvc++ nvcc nvfortran; do
          wrap $i $wrapper ${nvhpc}/Linux_x86_64/${nvhpc.version}/compilers/bin/$i
        done
      '';
    }).overrideAttrs
      (prev: {
        installPhase = prev.installPhase + ''
          export named_cc=nvc
          export named_cxx=nvc++
          export named_fc=nvfortran
        '';
      });
in
overrideInStdenv (overrideCC stdenv wrapper) [ buildEnv ]
