# nixpkgsConfig = { march, cuda, nixos, arch, rocm, isKernel310 };
lib: self: nixpkgsConfig:
let
  platformConfig =
    if nixpkgsConfig.march == null then
      { system = "${nixpkgsConfig.arch or "x86_64"}-linux"; }
    else
      {
        ${if nixpkgsConfig.nixos then "hostPlatform" else "localSystem"} = {
          system = "${nixpkgsConfig.arch or "x86_64"}-linux";
          gcc = {
            arch = nixpkgsConfig.march;
            tune = if lib.hasPrefix "x86-64-v" nixpkgsConfig.march then "generic" else nixpkgsConfig.march;
          };
        };
      };
  cudaConfig = lib.optionalAttrs (nixpkgsConfig.cuda or null != null) (
    (lib.optionalAttrs (nixpkgsConfig.cuda.enableForAllPackages or true) { cudaSupport = true; })
    // (lib.optionalAttrs (nixpkgsConfig.cuda.capabilities != null) {
      cudaCapabilities = nixpkgsConfig.cuda.capabilities;
    })
    // (lib.optionalAttrs (nixpkgsConfig.cuda.forwardCompat != null) {
      cudaForwardCompat = nixpkgsConfig.cuda.forwardCompat;
    })
  );
  cudaOverlay =
    final: prev:
    lib.optionalAttrs (nixpkgsConfig.cuda.capabilities or null != null) {
      # used by cp2k
      cudaTarget =
        nixpkgsConfig.cuda.capabilities |> lib.map (lib.replaceString "." "") |> lib.concatStringsSep ";";
    };
  rocmConfig = lib.optionalAttrs (nixpkgsConfig.rocm or null != null) {
    "${if nixpkgsConfig.rocm.enableForAllPackages or true then "rocmSupport" else null}" = true;
    problems.handlers = lib.genAttrs' (nixpkgsConfig.rocm.targets or [ ]) (
      target: lib.nameValuePair "composable_kernel-${target}" { broken = "ignore"; }
    );
  };
  rocmOverlay =
    final: prev:
    lib.optionalAttrs (nixpkgsConfig.rocm.targets or null != null) {
      rocmPackages = prev.rocmPackages.overrideScope (
        final: prev: { clr = prev.clr.override { localGpuTargets = nixpkgsConfig.rocm.targets; }; }
      );
      # magma does not support gfx115x yet; disable MAGMA in torch under ROCm
      pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
        (pyFinal: pyPrev: {
          torch = (pyPrev.torch.override { effectiveMagma = null; }).overridePythonAttrs (old: {
            env = (old.env or { }) // {
              USE_MAGMA = "0";
            };
          });
        })
      ];
      spfft = prev.spfft.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.rocmPackages.clr ];
      });
      sirius = prev.sirius.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.rocmPackages.clr ];
      });
      cp2k = prev.cp2k.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.rocmPackages.clr ];
      });
      # used by cp2k
      "${if nixpkgsConfig.rocm.targets or null != null then "hipTarget" else null}" =
        nixpkgsConfig.rocm.targets |> lib.concatStringsSep ";";
    };
  allowInsecurePredicate =
    p:
    if
      builtins.elem (lib.getName p) [
        "olm"
        "firefox-esr-140-bin-unwrapped"
        "pypdf2"
      ]
    then
      true
    else
      lib.warn "Allowing insecure package ${p.name or "${p.pname}-${p.version}"}" true;
  genericConfig = {
    inherit allowInsecurePredicate;
    allowUnfree = true;
    android_sdk.accept_license = true;
    # allowBroken = true;
    nvidia.acceptLicense = true;
    microsoftVisualStudioLicenseAccepted = true;
    # allowUnsupportedSystem = true;
  };
  genericOverlay = flake: final: prev: {
    genericPkgs = import flake {
      inherit (final.stdenv.hostPlatform) system;
      config = genericConfig;
    };
  };
  config =
    cudaConfig
    // rocmConfig
    // genericConfig
    // (lib.optionalAttrs (nixpkgsConfig.march != null) {
      oneapiArch =
        let
          match.znver5 = "znver4";
        in
        match.${nixpkgsConfig.march} or nixpkgsConfig.march;
      nvhpcArch = nixpkgsConfig.march;
    });
  overlays = {
    addon = [
      # nur-xddxdd use prev unconditionally
      # for newly added packages, we need to use final
      # for packages aimed to be replace ones in nixpkgs, we need to use prev
      (final: prev: {
        nur-xddxdd = (self.inputs.nur-xddxdd.overlays.inSubTree null final).nur-xddxdd;
        nur-xddxdd-prev = (self.inputs.nur-xddxdd.overlays.inSubTree null prev).nur-xddxdd;
      })
      # manually import buildProxy
      (final: prev: {
        mkBuildproxy =
          proxy-content:
          final.callPackage "${self.inputs.buildproxy}/nix-buildproxy/buildproxy.nix" {
            self = self.inputs.buildproxy;
            content = final.mkBuildproxyContent proxy-content;
          };
        mkBuildproxyContent =
          proxy-content:
          final.callPackage "${self.inputs.buildproxy}/nix-buildproxy/build-content.nix" {
            proxy_content = if builtins.isList proxy-content then _: proxy-content else import proxy-content;
          };
      })
      self.inputs.nix4vscode.overlays.default
      self.inputs.chinese-fonts.overlays.default
      self.inputs.bun2nix.overlays.default
      self.inputs.omp.overlays.default
      (final: prev: {
        firefox-addons = (import "${self.inputs.rycee}" { inherit (prev) pkgs; }).firefox-addons;
        dwproton = final.callPackage self.inputs.dwproton { };
        inherit lib;
      })
      self.overlays.default
      rocmOverlay
      cudaOverlay
      (genericOverlay self.inputs.nixpkgs)
      (
        final: prev:
        let
          marchFilter =
            version:
            # old version of nixpkgs does not recognize znver5, use znver4 instead
            lib.optionalAttrs (lib.versionOlder version "25.05") { znver5 = "znver4"; };
          source = {
            pkgs2311 = "nixpkgs-2311";
            pkgs2411 = {
              source = "nixpkgs-2411";
              overlays = [
                (
                  final: prev:
                  lib.optionalAttrs (nixpkgsConfig.march != null) {
                    pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
                      (final: prev: {
                        sphinx = prev.sphinx.overridePythonAttrs (prev: {
                          disabledTests = prev.disabledTests or [ ] ++ [ "test_xml_warnings" ];
                        });
                        # somehow run out of memory
                        cryptography = prev.cryptography.overridePythonAttrs (prev: {
                          disabledTestPaths = prev.disabledTestPaths or [ ] ++ [ "tests/hazmat/primitives/test_argon2.py" ];
                        });
                      })
                    ];
                  }
                )
              ];
            };
            pkgs2605 = "nixpkgs-2605";
            pkgsUnstable = {
              source = "nixpkgs-unstable";
              overlays = [
                (final: prev: {
                  pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
                    (pyFinal: pyPrev: {
                      filelock = pyPrev.filelock.overridePythonAttrs (old: {
                        disabledTests = old.disabledTests or [ ] ++ [
                          "test_strict_soft_doorway_preserves_every_claim_cleanup_error"
                        ];
                      });
                    })
                  ];
                })
              ]
              ++ overlays.marchFix;
            };
          };
          packages =
            name:
            let
              flakeSource = self.inputs.${source.${name}.source or source.${name}};
            in
            import flakeSource {
              localSystem =
                if nixpkgsConfig.march == null then
                  { system = "${nixpkgsConfig.arch or "x86_64"}-linux"; }
                else
                  let
                    march = (marchFilter flakeSource.lib.version).${nixpkgsConfig.march} or nixpkgsConfig.march;
                  in
                  {
                    system = "${nixpkgsConfig.arch or "x86_64"}-linux";
                    gcc = {
                      arch = march;
                      tune = march;
                    };
                  };
              inherit config;
              overlays = (source.${name}.overlays or [ ]) ++ [
                cudaOverlay
                rocmOverlay
                (genericOverlay flakeSource)
              ];
            };
        in
        builtins.listToAttrs (
          builtins.map (name: {
            inherit name;
            value = packages name;
          }) (builtins.attrNames source)
        )
      )
    ];
    patch = [
      (final: prev: {
        telegram-desktop = prev.telegram-desktop.override {
          unwrapped = prev.telegram-desktop.unwrapped.overrideAttrs (prev: {
            patches = prev.patches or [ ] ++ [ ./telegram.patch ];
          });
        };
        libvirt = (prev.libvirt.override { iptables = final.nftables; }).overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [ ./libvirt.patch ];
        });
        tailscale = prev.tailscale.override { iptables = final.nftables; };
        root = prev.root.overrideAttrs (prev: {
          cmakeFlags = prev.cmakeFlags ++ [ "-DCMAKE_CXX_STANDARD=23" ];
        });
        chromium = prev.chromium.override (prev: {
          commandLineArgs = prev.commandLineArgs or "" + " --disable-features=GlobalShortcutsPortal";
        });
        google-chrome = prev.google-chrome.override (prev: {
          commandLineArgs = prev.commandLineArgs or "" + " --disable-features=GlobalShortcutsPortal";
        });
        xray = prev.xray.overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [ ./xray.patch ];
        });
        headscale = prev.headscale.overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [ ./headscale.patch ];
        });
        cliproxyapi = prev.cliproxyapi.overrideAttrs (prevAttrs: {
          version = "8.1.10";
          src = self.inputs.cliproxyapi;
          vendorHash = "sha256-WUbMD30d1CU1KWFey8dIG0K/lO4TCObiuDJowITRwk8=";
          passthru =
            builtins.removeAttrs (prevAttrs.passthru or { }) [
              "management"
              "managementVersion"
            ]
            // {
              management = final.localPkgs.cliproxyapi-management;
            };
        });
        btop = prev.btop.overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [ ./btop.patch ];
        });
        # virtualbox = prev.virtualbox.overrideAttrs (prev: {
        #   patches = prev.patches or [ ] ++ [ ./virtualbox.patch ];
        # });
        prrte = prev.prrte.overrideAttrs (prev: {
          configureFlags = prev.configureFlags or [ ] ++ [ "--with-lsf" ];
          buildInputs = prev.buildInputs or [ ] ++ [
            final.localPkgs.lsf
            final.libnsl
          ];
        });
        # cpptrace = prev.cpptrace.overrideAttrs (prev: {
        #   doCheck = !final.stdenv.hostPlatform.isStatic;
        # });
        # range-v3 = prev.range-v3.overrideAttrs (prev: {
        #   doCheck = final.stdenv.hostPlatform.isLinux && !final.stdenv.hostPlatform.isAarch64;
        #   cmakeFlags =
        #     prev.cmakeFlags or [ ]
        #     ++ final.lib.optionals (!final.stdenv.hostPlatform.isLinux) [ "-DRANGE_V3_TESTS=OFF" ];
        # });
        # magic-enum = prev.magic-enum.overrideAttrs (prev: {
        #   cmakeFlags =
        #     prev.cmakeFlags or [ ]
        #     ++ final.lib.optionals (!final.stdenv.hostPlatform.isLinux) [ "-DMAGIC_ENUM_OPT_BUILD_TESTS=OFF" ];
        # });
        # httplib = prev.httplib.overrideAttrs (prev: {
        #   patches = prev.patches or [ ] ++ [ ./httplib.patch ];
        # });
        # libmaddy-markdown = prev.libmaddy-markdown.overrideAttrs (prev: {
        #   patches = prev.patches or [ ] ++ [ ./maddy.patch ];
        # });
        pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
          (final: prev: {
            # # test failed after update monty
            # sumo = prev.sumo.overridePythonAttrs (prev: {
            #   disabledTestPaths = prev.disabledTestPaths or [ ] ++ [
            #     "tests/tests_io/test_questaal.py"
            #     "tests/tests_io/test_castep.py"
            #   ];
            # });
            # make buildProxy works
            mitmproxy = prev.mitmproxy.overridePythonAttrs (prev: {
              dependencies = prev.dependencies or [ ] ++ [ final.httpx ];
            });
            filelock = prev.filelock.overridePythonAttrs (prev: {
              disabledTests = prev.disabledTests or [ ] ++ [
                "test_strict_soft_doorway_preserves_every_claim_cleanup_error"
              ];
            });
            nglview = prev.nglview.overridePythonAttrs (old: {
              disabledTests = old.disabledTests or [ ] ++ [
                "test_make_sure_versions_matched"
              ];
            });
            pymatgen-core = prev.pymatgen-core.overridePythonAttrs (old: {
              disabledTests = old.disabledTests or [ ] ++ [
                "test_grid_size_from_struct"
                "test_visualization_directionality_criterion"
                "test_compute_directionality_quality_criterion"
              ];
            });
          })
        ];
        # TODO: wating for pr to be rebased https://github.com/niri-wm/niri/pull/1856
        # niri = prev.niri.overrideAttrs (prev: { patches = prev.patches or [] ++ [ ./niri.patch ]; });
        niri = prev.niri.overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [
            ./niri/support-shm-sharing.patch
            ./niri/obs-regression-fix.patch
          ];
        });
        # # allow tbb to be built on static platforms
        # onetbb =
        #   if !final.stdenv.hostPlatform.isStatic then
        #     prev.onetbb
        #   else
        #     prev.onetbb.overrideAttrs {
        #       doCheck = false;
        #       cmakeFlags = prev.cmakeFlags or [ ] ++ [
        #         "-DTBB_TEST=OFF"
        #         "-DTBBMALLOC_BUILD=OFF"
        #         "-DBUILD_SHARED_LIBS=OFF"
        #       ];
        #     }
        #     |> lib.addMetaAttrs { badPlatforms = [ ]; };
        # cp2k = prev.cp2k.overrideAttrs (prev: {
        #   patches = prev.patches or [ ] ++ [ ./cp2k.patch ];
        # });
        bees = prev.bees.overrideAttrs (prev: {
          patches = prev.patches or [ ] ++ [ ./bees.patch ];
        });
        # # prevent rebuild on aarch64
        # # TODO: remove in next release
        # cryptsetup =
        #   if final.stdenv.hostPlatform.isAarch64 then
        #     prev.cryptsetup.override { systemdTokensSupport = false; }
        #   else
        #     prev.cryptsetup;
      })
    ];
    marchFix = [
      (
        final: prev:
        lib.optionalAttrs (nixpkgsConfig.march != null) {
          gsl = prev.gsl.overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -ffp-contract=off";
            };
          });
          libjpeg_turbo = prev.libjpeg_turbo.overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -ffp-contract=off";
            };
          });
          c-blosc = prev.c-blosc.overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -mno-avx512f";
            };
          });
          c-blosc2 = prev.c-blosc2.overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -mno-avx512f";
            };
          });
          ada = prev.ada.overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -mno-avx512f";
            };
          });
          zopfli = prev.zopfli.override { stdenv = final.genericPkgs.stdenv; };
          simde = prev.simde.override { stdenv = final.genericPkgs.stdenv; };
          embree = prev.embree.override { stdenv = final.genericPkgs.stdenv; };
          deno = final.genericPkgs.deno;
          bazel_9 = prev.bazel_9.overrideAttrs (old: {
            installPhase = (old.installPhase or "") + ''
              grep -oE "$NIX_STORE/[^\"]*-system\.bazelrc" src/main/cpp/option_processor.cc >> $out/nix-support/depends
            '';
          });
          gdal = prev.gdal.overrideAttrs (old: {
            disabledTests = old.disabledTests or [ ] ++ [ "test_transformer_tps_precision" ];
          });
          rapidjson = prev.rapidjson.overrideAttrs { doCheck = false; };
          xen = prev.xen.overrideAttrs (old: {
            patches = old.patches or [ ] ++ [ ./xen.patch ];
          });
          lib2geom = prev.lib2geom.overrideAttrs { doCheck = false; };
          pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
            (pyFinal: pyPrev: {
              numcodecs = pyPrev.numcodecs.overridePythonAttrs (old: {
                env = (old.env or { }) // {
                  NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -mno-avx512f";
                };
              });
              picosvg = pyPrev.picosvg.overridePythonAttrs { doCheck = false; };
              scipy = pyPrev.scipy.overridePythonAttrs (old: {
                env = (old.env or { }) // {
                  NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -ffp-contract=off";
                };
              });
              afdko = pyPrev.afdko.overridePythonAttrs (old: {
                disabledTests = old.disabledTests or [ ] ++ [ "test_overlap_removal" ];
              });
              dscribe = pyPrev.dscribe.overridePythonAttrs (old: {
                disabledTests = old.disabledTests or [ ] ++ [ "test_cell_list" ];
              });
              torchaudio = pyPrev.torchaudio.overridePythonAttrs (old: {
                disabledTests = old.disabledTests or [ ] ++ [ "test_batch_pitch_shift" ];
              });
            })
          ];
        }
      )
      # # TODO: report to upstream
      # (
      #   final: prev:
      #   lib.optionalAttrs (prev.stdenv.hostPlatform.avx512Support) {
      #     gsl = prev.gsl.overrideAttrs { doCheck = false; };
      #   }
      # )
      # (
      #   final: prev:
      #   lib.optionalAttrs (prev.stdenv.hostPlatform.sse4_1Support) { frei0r = final.genericPkgs.frei0r; }
      # )
      # (
      #   final: prev:
      #   lib.optionalAttrs (nixpkgsConfig.march != null) {
      #     # https://github.com/NixOS/nixpkgs/pull/522648
      #     openldap = prev.openldap.overrideAttrs (prev: {
      #       preCheck = prev.preCheck + ''
      #         rm -f tests/scripts/test*-sync*
      #       '';
      #     });
      #     # TODO: patch upstream
      #     assimp = prev.assimp.overrideAttrs { doCheck = false; };
      #     # not sure why but test SEGFAULT
      #     c-blosc = prev.c-blosc.overrideAttrs { doCheck = false; };
      #     c-blosc2 = prev.c-blosc2.overrideAttrs { doCheck = false; };
      #     libtpms = prev.libtpms.overrideAttrs { env.NIX_CFLAGS_COMPILE = "-Wno-error=stringop-overflow"; };
      #     # do not install doc
      #     eigen_5 = prev.eigen_5.overrideAttrs {
      #       postInstall = "";
      #       outputs = [ "out" ];
      #     };
      #     xen = prev.xen.overrideAttrs (prev: {
      #       patches = prev.patches or [ ] ++ [ ./xen.patch ];
      #     });
      #     lib2geom = prev.lib2geom.overrideAttrs (prev: {
      #       doCheck = false;
      #     });
      #     #   opencolorio = prev.opencolorio.overrideAttrs (prev: { doCheck = false; });
      #     rapidjson = prev.rapidjson.overrideAttrs { doCheck = false; };
      #     embree = prev.embree.override { stdenv = final.genericPkgs.stdenv; };
      #     simde = prev.simde.override { stdenv = final.genericPkgs.stdenv; };
      #     pythonPackagesExtensions = prev.pythonPackagesExtensions or [ ] ++ [
      #       (final: prev: {
      #         picosvg = prev.picosvg.overridePythonAttrs { doCheck = false; };
      #         scipy = prev.scipy.overridePythonAttrs { doCheck = false; };
      #         # somehow run out of memory
      #         cryptography = prev.cryptography.overridePythonAttrs (prev: {
      #           disabledTestPaths = prev.disabledTestPaths or [ ] ++ [ "tests/hazmat/primitives/test_argon2.py" ];
      #         });
      #         numcodecs = prev.numcodecs.overridePythonAttrs (prev: {
      #           disabledTests = prev.disabledTests or [ ] ++ [
      #             "test_encode_decode"
      #             "test_partial_decode"
      #             "test_blosc"
      #           ];
      #         });
      #         torchcodec = prev.torchcodec.overridePythonAttrs (prev: {
      #           disabledTests = prev.disabledTests or [ ] ++ [ "test_against_cli" ];
      #         });
      #         dscribe = prev.dscribe.overridePythonAttrs (prev: {
      #           disabledTests = prev.disabledTests or [ ] ++ [ "test_cell_list" ];
      #         });
      #         torchaudio = prev.torchaudio.overridePythonAttrs (prev: {
      #           disabledTests = prev.disabledTests or [ ] ++ [
      #             "test_batch_pitch_shift"
      #             "test_batch_spectrogram"
      #           ];
      #         });
      #         paho-mqtt = prev.paho-mqtt.overridePythonAttrs (prev: {
      #           disabledTests = prev.disabledTests or [ ] ++ [
      #             "test_08_ssl_connect_alpn"
      #             "test_08_ssl_connect_crt_auth_pw"
      #             "test_08_ssl_connect_crt_auth"
      #             "test_08_ssl_connect_no_auth"
      #           ];
      #         });
      #         cfn-lint = prev.cfn-lint.overridePythonAttrs (prev: {
      #           doCheck = false;
      #         });
      #       })
      #     ];
      #     libffi_3_3 = prev.libffi_3_3.overrideAttrs (prev: {
      #       doCheck = false;
      #     });
      #     perlPackages = prev.perlPackages.overrideScope (
      #       final: prev: {
      #         Test2Harness = prev.Test2Harness.overrideAttrs { doCheck = false; };
      #       }
      #     );
      #     gdal = prev.gdal.overrideAttrs (prev: {
      #       disabledTests = prev.disabledTests or [ ] ++ [ "test_transformer_tps_precision" ];
      #     });
      #     arrow-cpp = prev.arrow-cpp.override { enableAzure = false; };
      #     # time-consuming and flaky test
      #     redis = prev.redis.overrideAttrs (prev: {
      #       doCheck = false;
      #     });
      #     valkey = prev.valkey.overrideAttrs (prev: {
      #       doCheck = false;
      #     });
      #     mcp-nixos = prev.mcp-nixos.overridePythonAttrs (prev: {
      #       disabledTests = prev.disabledTests or [ ] ++ [ "test_read_text_file" ];
      #     });
      #   }
      # )
    ];
    kernel310Fix = [
      (
        final: prev:
        lib.optionalAttrs (nixpkgsConfig.isKernel310 or false) {
          isKernel310 = true;
          linuxHeaders = prev.linuxHeaders.overrideAttrs (prev: {
            version = final.localPkgs.centos7-kernel-source.version;
            src = final.localPkgs.centos7-kernel-source;
            buildPhase = ''
              make defconfig $makeFlags
              make headers_install $makeFlags
            '';
          });
          libnl = prev.libnl.overrideAttrs (prev: {
            patches = prev.patches or [ ] ++ [ ./libnl-ila.patch ];
          });
          util-linux = prev.util-linux.overrideAttrs (prev: {
            patches = prev.patches or [ ] ++ [ ./util-linux-siocgskns.patch ];
          });
          # ktls not working
          enableKTLS = false;
          gnutls = prev.gnutls.overrideAttrs (prev: {
            configureFlags = lib.remove "--enable-ktls" (prev.configureFlags or [ ]);
          });
          systemd =
            (prev.systemd.override {
              withLibBPF = false;
              withTpm2Tss = false;
              withLibseccomp = false;
              withNetworkd = false;
            }).overrideAttrs
              (old: {
                patches = old.patches or [ ] ++ [ ./systemd-kernel310.patch ];
              });
          audit = prev.audit.overrideAttrs (old: {
            patches = old.patches or [ ] ++ [ ./audit-calipso.patch ];
            configureFlags = lib.filter (
              flag:
              !(lib.elem flag [
                "--with-arm"
                "--with-aarch64"
                "--with-riscv"
                "--with-io_uring"
                "--with-libcap-ng=yes"
              ])
            ) (old.configureFlags or [ ]);
          });
          gnupg = prev.gnupg.override { enableMinimal = true; };
          elfutils = prev.elfutils.overrideAttrs (prev: {
            env = prev.env or { } // {
              NIX_CFLAGS_COMPILE = "-Wno-error=unused-but-set-variable";
            };
            doCheck = false;
            doInstallCheck = false;
          });
          libfabric = (prev.libfabric.override { enableOpx = false; }).overrideAttrs (old: {
            patches = old.patches or [ ] ++ [ ./libfabric-zerocopy.patch ];
          });
          bluezSupport = false;
          libgudev = prev.libgudev.overrideAttrs { doCheck = false; };
          pipewireSupport = false;
          valgrind = prev.valgrind.overrideAttrs { doCheck = false; };
          valgrind-light = prev.valgrind-light.overrideAttrs { doCheck = false; };
          # for ffmpeg
          withV4l2 = false;
          gtk4 = prev.gtk4.overrideAttrs (prev: {
            mesonFlags = prev.mesonFlags or [ ] ++ [ "-Dbuild-testsuite=false" ];
          });
        }
      )
    ];
  };
in
platformConfig
// {
  inherit config;
  overlays = builtins.concatLists (builtins.attrValues overlays);
}
