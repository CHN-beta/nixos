{ self, pkgs }:
rec {
  vesta = pkgs.callPackage ./vesta.nix { src = self.src.vesta; };
  misskey = pkgs.callPackage ./misskey {
    inherit (self.src.misskey) pnpmDepsHash;
    src = self.inputs.misskey;
  };
  vaspkit = pkgs.callPackage ./vaspkit.nix { src = self.src.vaspkit; };
  v-sim = pkgs.callPackage ./v-sim.nix { src = self.inputs.v-sim; };
  concurrencpp = pkgs.callPackage ./concurrencpp.nix { src = self.inputs.concurrencpp; };
  matplotplusplus = pkgs.callPackage ./matplotplusplus.nix { src = self.inputs.matplotplusplus; };
  zpp-bits = pkgs.callPackage ./zpp-bits.nix { src = self.inputs.zpp-bits; };
  nameof = pkgs.callPackage ./nameof.nix { src = self.inputs.nameof; };
  pslist = pkgs.callPackage ./pslist.nix { src = self.src.pslist; };
  tgbot-cpp = pkgs.callPackage ./tgbot-cpp.nix { src = self.inputs.tgbot-cpp; };
  date = pkgs.callPackage ./date.nix { src = self.inputs.date; };
  vasp = {
    nvidia = pkgs.callPackage ./vasp/nvidia {
      inherit (nvhpcPackages) stdenv hdf5 mpi;
      src = self.src.vasp;
      wannier90 = pkgs.wannier90_3;
    };
    intel = pkgs.callPackage ./vasp/intel {
      src = self.src.vasp;
      wannier90 = pkgs.wannier90_3;
      inherit (oneapiPackages)
        stdenv
        mpi
        hdf5
        mkl
        ;
    };
    vtst = pkgs.callPackage ./vasp/vtst.nix { src = self.src.vasp.vtst.script; };
  };
  mumax = pkgs.callPackage ./mumax.nix { src = self.inputs.mumax; };
  biu = pkgs.callPackage ./biu {
    inherit
      nameof
      zpp-bits
      tgbot-cpp
      concurrencpp
      pocketfft
      ;
    fmt = pkgs.fmt_11.overrideAttrs (prev: {
      patches = prev.patches or [ ] ++ [ ./biu/fmt.patch ];
    });
  };
  hpcstat = pkgs.callPackage ./hpcstat {
    inherit
      sqlite-orm
      date
      biu
      openxlsx
      ;
  };
  openxlsx = pkgs.callPackage ./openxlsx { src = self.inputs.openxlsx; };
  sqlite-orm = pkgs.callPackage ./sqlite-orm.nix { src = self.inputs.sqlite-orm; };
  mkPnpmPackage = pkgs.callPackage ./mkPnpmPackage.nix { };
  sbatch-tui = pkgs.callPackage ./sbatch-tui { inherit biu; };
  buildUfo = src: pkgs.callPackage src { inherit biu matplotplusplus; };
  ufo = buildUfo self.inputs.ufo;
  chn-bsub = pkgs.callPackage ./chn-bsub { inherit biu; };
  pocketfft = pkgs.callPackage ./pocketfft.nix { src = self.inputs.pocketfft; };
  vaspberry = pkgs.callPackage ./vaspberry.nix { src = self.inputs.vaspberry; };
  nvhpcPackages = pkgs.lib.makeScope pkgs.newScope (final: {
    stdenv = pkgs.callPackage ./nvhpc/stdenv.nix { src = self.src.nvhpc; };
    hdf5 =
      (pkgs.hdf5-fortran.override {
        inherit (final) stdenv;
        cppSupport = false;
      }).overrideAttrs
        (prev: {
          patches = prev.patches or [ ] ++ [ ./nvhpc/hdf5.patch ];
          cmakeFlags = prev.cmakeFlags ++ [ "-DHDF5_ENABLE_NONSTANDARD_FEATURE_FLOAT16=OFF" ];
        });
    mpi = pkgs.callPackage ./nvhpc/mpi.nix {
      inherit (final) stdenv;
    };
  });
  oneapiPackages = pkgs.lib.makeScope pkgs.newScope (final: {
    toolkit = pkgs.intel-oneapi-toolkit.override {
      components = [
        "intel.oneapi.lin.dpcpp-cpp-compiler"
        "intel.oneapi.lin.ifort-compiler"
        "intel.oneapi.lin.mkl.devel"
      ];
    };
    stdenv = pkgs.callPackage ./oneapi/stdenv.nix {
      inherit (final) toolkit;
    };
    mkl = pkgs.runCommand "intel-oneapi-mkl-${final.toolkit.version}" { } ''
      ln -s ${final.toolkit}/mkl/latest $out
    '';
    mpi = pkgs.openmpi.override {
      inherit (final) stdenv;
      gfortran = null;
      enableSubstitute = false;
    };
    hdf5 = pkgs.hdf5.override {
      inherit (final) stdenv;
      cppSupport = false;
      fortranSupport = true;
    };
  });
  stickerpicker = pkgs.python3Packages.callPackage ./stickerpicker.nix {
    src = self.inputs.stickerpicker;
  };
  info = pkgs.callPackage ./info { inherit biu; };
  blog =
    (pkgs.callPackage self.inputs.blog {
      inherit (self.inputs) hextra;
      buildProxy = pkgs.mkBuildproxy self.src.blog-buildproxy;
    }).overrideAttrs
      (old: {
        env = (old.env or { }) // {
          HUGO_SECURITY_HTTP_PROXYFROMENVIRONMENT = "true";
        };
      });
  vm = pkgs.callPackage ./vm { inherit biu; };
  lumerical = {
    lumerical = pkgs.callPackage ./lumerical/lumerical.nix { src = self.src.lumerical.lumerical; };
    license = pkgs.callPackage ./lumerical/license.nix {
      src = self.src.lumerical.licenseManager.license;
    };
  };
  atat = pkgs.callPackage ./atat.nix { src = self.src.atat; };
  atomkit = pkgs.callPackage ./atomkit.nix { src = self.src.atomkit; };
  pybinding = pkgs.pkgs2411.python310Packages.callPackage ./pybinding {
    src = self.inputs.pybinding;
    buildProxy = pkgs.mkBuildproxy self.src.pybinding-buildproxy;
  };
  missgram = pkgs.callPackage ./missgram { };
  lsf = pkgs.callPackage ./lsf.nix { src = self.src.lsf; };
  asmroner = pkgs.callPackage ./asmroner.nix { src = self.inputs.asmroner; };
  pythonOverlay = python3Packages: {
    flagembedding = python3Packages.callPackage ./flagembedding.nix { };
    mineru-mcp = python3Packages.callPackage ./mineru-mcp.nix { };
    pyalex = python3Packages.callPackage ./pyalex.nix { };
    py4vasp = python3Packages.callPackage ./py4vasp.nix { src = self.inputs.py4vasp; };
    phono3py = python3Packages.callPackage ./phono3py { src = self.src.phono3py; };
    brokenaxes = python3Packages.callPackage ./brokenaxes.nix { src = self.inputs.brokenaxes; };
    pyrho = python3Packages.callPackage ./pyrho.nix { src = self.src.pyrho; };
    pymatgen-analysis-defects = python3Packages.callPackage ./pymatgen-analysis-defects.nix {
      src = self.src.pymatgen-analysis-defects;
    };
    pydefect = python3Packages.callPackage ./pydefect.nix { src = self.inputs.pydefect; };
    matplotlib-label-lines = python3Packages.callPackage ./matplotlib-label-lines.nix {
      src = self.inputs.matplotlib-label-lines;
    };
    vise = python3Packages.callPackage ./vise.nix { src = self.inputs.vise; };
    mp-api = python3Packages.callPackage ./mp-api.nix { src = self.src.mp-api; };
    emmet-core = python3Packages.callPackage ./emmet-core.nix { src = self.src.emmet; };
    pymatgen-io-validation = python3Packages.callPackage ./pymatgen-io-validation.nix {
      src = self.src.pymatgen-io-validation;
    };
    pubchempy = python3Packages.callPackage ./pubchempy.nix { src = self.src.pubchempy; };
    shakenbreak = python3Packages.callPackage ./shakenbreak { src = self.src.shakenbreak; };
    cmcrameri = python3Packages.callPackage ./cmcrameri.nix { src = self.src.cmcrameri; };
    doped = python3Packages.callPackage ./doped.nix { src = self.src.doped; };
    hiphive = python3Packages.callPackage ./hiphive.nix { src = self.src.hiphive; };
    trainstation = python3Packages.callPackage ./trainstation.nix { src = self.src.trainstation; };
  };
  minibox = pkgs.callPackage ./minibox { };
  centos7-kernel-source = pkgs.callPackage ./centos7-kernel-source.nix {
    src = self.src.centos7-kernel-source;
    cpio = pkgs.pkgs2411.cpio;
    rpm = pkgs.pkgs2411.rpm;
  };
  cliproxyapi-management = pkgs.callPackage ./cliproxyapi-management.nix {
    src = self.inputs.cliproxyapi-management;
  };
  dockerhub-mcp = pkgs.callPackage ./dockerhub-mcp.nix { src = self.src.dockerhub-mcp; };
  vikunja-mcp = pkgs.callPackage ./vikunja-mcp.nix { src = self.src.vikunja-mcp; };
  translate-mcp = pkgs.callPackage ./translate-mcp.nix { };
  matrix-mcp = pkgs.pkgsUnstable.callPackage ./matrix-mcp.nix { };
  alex-mcp = pkgs.callPackage ./alex-mcp.nix { };
  aidesk = {
    frontend = pkgs.callPackage "${self.inputs.aidesk}/frontend" { };
    model-catalog = pkgs.callPackage "${self}/nixosModules/packages/omp/model-catalog.nix" { };
    backend = pkgs.callPackage "${self.inputs.aidesk}/backend" { };
    constellation-server = pkgs.callPackage "${self.inputs.aidesk}/constellation-server" { };
    mount-wizard = pkgs.callPackage "${self.inputs.aidesk}/mount-wizard" {
      pkgs = pkgs // {
        fetchurl =
          args:
          pkgs.fetchurl (
            if (args.name or "") == "rust-std-1.99.1-i686-pc-windows-gnu.tar.xz" then
              args // { hash = "sha256-v5ZocAFU/M5V7KAteF2lgO6lYcG29w5yP9L4pClv2T8="; }
            else
              args
          );
      };
    };
  };
  mirism = (pkgs.callPackage self.inputs.mirism { }).overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [ pkgs.pkg-config ];
    buildInputs = old.buildInputs or [ ] ++ [ pkgs.zstd ];
  });
  bge-m3-server = pkgs.callPackage ./bge-m3-server { };
  mcp-server-qdrant = pkgs.callPackage ./mcp-server-qdrant.nix {
    python = pkgs.python313;
    src = self.inputs.mcp-server-qdrant;
    inherit (self.inputs)
      uv2nix
      pyproject-nix
      pyproject-build-systems
      ;
  };
  android-mcp = pkgs.callPackage ./android-mcp.nix {
    python = pkgs.python313;
    src = self.src.android-mcp;
    inherit (self.inputs)
      uv2nix
      pyproject-nix
      pyproject-build-systems
      ;
  };
  computer-use-linux = pkgs.callPackage ./computer-use-linux.nix {
    src = self.src.computer-use-linux;
  };
  hindsight = pkgs.callPackage ./hindsight {
    src = self.src.hindsight;
    inherit (self.inputs)
      uv2nix
      pyproject-nix
      pyproject-build-systems
      ;
  };
  matlab = pkgs.callPackage ./matlab.nix { src = self.src.matlab; };
  ddml = pkgs.callPackage self.inputs.ddml {
    inherit self;
    inherit (pkgs.pkgsUnstable) typst;
  };
  ruicon-bf6 = pkgs.callPackage self.inputs.ruicon-bf6 {
    ruiconRev = self.inputs.ruicon-bf6.shortRev;
    nixosRev = self.shortRev or "dirty";
  };
  nix-build-plus = pkgs.callPackage ./nix-build-plus.nix { src = self.inputs.nix-build-plus; };
  motd = pkgs.callPackage ./motd { };
  hrx-loom = pkgs.callPackage ./hrx-loom {
    inherit (self.src.hrx-loom)
      rev
      version
      src
      deps
      serveWebDeps
      ;
  };

  fromYaml =
    content:
    builtins.fromJSON (
      builtins.readFile (
        pkgs.runCommand "toJSON" { } "${pkgs.yj}/bin/yj < ${builtins.toFile "content.yaml" content} > $out"
      )
    );
  inherit (self.packages.x86_64-linux.dns-push.meta.config."chn.moe") getAddress;
}
