{
  lib,
  toolkit,
  stdenv,
  stdenvNoCC,
  wrapCCWith,
  overrideCC,
  config,
  gcc,
}:
let
  compilerDir = "${toolkit}/compiler/latest";

  unwrappedCC = stdenvNoCC.mkDerivation {
    pname = "intel-oneapi-cc-unwrapped";
    inherit (toolkit) version;
    dontUnpack = true;

    # Use wrapper scripts rather than symlinks so icx/icpx/ifx see their own argv[0].
    installPhase = ''
      mkdir -p $out/bin
      cat > $out/bin/icx <<EOF
      #!${stdenvNoCC.shell}
      exec ${compilerDir}/bin/icx "\$@"
      EOF
      chmod +x $out/bin/icx
      cat > $out/bin/icpx <<EOF
      #!${stdenvNoCC.shell}
      exec ${compilerDir}/bin/icpx -isystem ${gcc.cc}/include/c++/${gcc.version} -isystem ${gcc.cc}/include/c++/${gcc.version}/${stdenv.hostPlatform.config} "\$@"
      EOF
      chmod +x $out/bin/icpx
      cat > $out/bin/ifx <<EOF
      #!${stdenvNoCC.shell}
      link=1
      args=()
      for arg in "\$@"; do
        case "\$arg" in
          -c|-S|-E|-P|-fsyntax-only|-V|--version|-help|--help)
            link=0
            args+=("\$arg")
            ;;
          -Wl,*)
            # ifx rejects -Wl,foo when passed via @response-file (cc-wrapper);
            # translate to -Xlinker tokens which ifx always forwards to ld.
            IFS=',' read -ra _wl_parts <<< "\''${arg#-Wl,}"
            for _p in "\''${_wl_parts[@]}"; do
              args+=(-Xlinker "\$_p")
            done
            ;;
          *)
            args+=("\$arg")
            ;;
        esac
      done
      if [ "\$link" -eq 1 ]; then
        exec ${compilerDir}/bin/ifx -gcc-name=${gcc.cc}/bin/gcc -diag-disable=10006,10157 "\''${args[@]}" -Xlinker -dynamic-linker -Xlinker ${stdenv.cc.bintools.dynamicLinker}
      else
        exec ${compilerDir}/bin/ifx -gcc-name=${gcc.cc}/bin/gcc -diag-disable=10006,10157 "\''${args[@]}"
      fi
      EOF
      chmod +x $out/bin/ifx
      ln -s ${compilerDir}/bin/fpp $out/bin/fpp
    '';

    passthru = {
      isClang = true;
      langC = true;
      langCC = true;
      langFortran = true;
    };

    hardeningUnsupportedFlags = [
      "stackprotector"
      "stackclashprotection"
      "strictflexarrays1"
      "strictoverflow"
      "trivialautovarinit"
      "zerocallusedregs"
      "pacret"
      "shadowstack"
    ];
  };

  wrapper =
    (wrapCCWith {
      cc = unwrappedCC;
      extraPackages = [ toolkit ];
      extraBuildCommands = ''
        echo "--gcc-toolchain=${gcc.cc}" >> $out/nix-support/cc-cflags
        echo "-L${compilerDir}/lib" >> $out/nix-support/cc-ldflags
        echo "-rpath ${compilerDir}/lib" >> $out/nix-support/cc-ldflags
        echo "-L${gcc.cc.lib}/lib" >> $out/nix-support/cc-ldflags
        echo "-rpath ${gcc.cc.lib}/lib" >> $out/nix-support/cc-ldflags

        # --gcc-toolchain already provides C++ stdlib headers to icpx;
        # libcxx-cxxflags's -cxx-isystem is unknown to ifx and breaks Fortran linking.
        rm -f $out/nix-support/libcxx-cxxflags

        for bin in icx icpx ifx; do
          wrap $bin $wrapper ${unwrappedCC}/bin/$bin
        done
        ln -s ${unwrappedCC}/bin/fpp $out/bin/fpp

        cat >> $out/nix-support/setup-hook <<'EOF'
        export ONEAPI_ROOT="${toolkit}"
        # ifx ignores -Wl,... flags inside @response files (breaks libtool --whole-archive and dynamic-linker).
        export NIX_CC_USE_RESPONSE_FILE=0
        _oneapi_arch="''${NIX_ONEAPI_ARCH:-${config.oneapiArch or ""}}"
        if [ -n "$_oneapi_arch" ]; then
          export NIX_CFLAGS_COMPILE="''${NIX_CFLAGS_COMPILE-} -march=$_oneapi_arch"
        fi
        unset _oneapi_arch
        EOF
      '';
    }).overrideAttrs
      (prev: {
        installPhase = prev.installPhase + ''
          export named_cc=icx
          export named_cxx=icpx
          export named_fc=ifx
        '';
        postFixup =
          (prev.postFixup or "")
          +
            lib.optionalString
              (config.oneapiArch or null != null && stdenv.hostPlatform.gcc.arch or null != null)
              ''
                if [ -f $out/nix-support/add-local-cc-cflags-before.sh ]; then
                  substituteInPlace $out/nix-support/add-local-cc-cflags-before.sh \
                    --replace-quiet "'${"-march=${stdenv.hostPlatform.gcc.arch}"}'" "'-march=${config.oneapiArch}'" \
                    --replace-quiet "'${"-mtune=${stdenv.hostPlatform.gcc.tune or ""}"}'" ""
                fi
              '';
      });
in
overrideCC stdenv wrapper
