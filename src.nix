self:
let
  inherit (self.packages.x86_64-linux) pkgs lib;
in
{
  nvhpc = {
    src = pkgs.fetchurl {
      url = "https://developer.download.nvidia.com/hpc-sdk/26.11/nvhpc_2026_2611_Linux_x86_64_cuda_13.4.tar.gz";
      sha256 = "192xl76xabiwy00ni6n9bgnwxiv9pfgzd7cyq1qjg2j17d0cxsg8";
    };
    version = "26.11";
    cudaVersion = "13.4";
  };
  iso = {
    netboot = pkgs.fetchurl {
      url = "https://boot.netboot.xyz/ipxe/netboot.xyz.iso";
      sha256 = "1826bzajlmz4nw2pp0fl8wvhd4vcgqw6jyspn8869pdzpnf90kpv";
    };
  };
  vasp = {
    vasp = pkgs.requireFile {
      name = "vasp.6.4.3.tgz";
      # nix-prefetch-url file://$(pwd)/vasp.6.4.3.tgz
      sha256 = "1x14dixils77rr4c6yqmxkvyzgfz6906badsw2shksd3y9ryfc7y";
      message = "Source file not found.";
    };
    vtst = {
      patch = pkgs.fetchzip {
        url = "http://theory.cm.utexas.edu/code/vtstcode-204.tgz";
        sha256 = "00qpqiabl568fwqjnmwqwr0jwg7s56xd9lv9lw8q4qxqy19cpg62";
      };
      script = pkgs.fetchzip {
        url = "http://theory.cm.utexas.edu/code/vtstscripts.tgz";
        sha256 = "0yd564yqbj4xnb8dlq746h91bi99cyvk00vz203isy50fdhj89m8";
      };
    };
  };
  misskey = {
    pnpmDepsHash = "sha256-gCjF2HRCIGgHAvfFTvOXuGyCXoJquIfjKCo6OchFKGo=";
  };
  lumerical = {
    lumerical = pkgs.requireFile {
      name = "lumerical.zip";
      sha256 = "03nfacykfzal29jdmygrgkl0fqsc3yqp4ig86h1h9sirci87k94c";
      hashMode = "recursive";
      message = "Source not found.";
    };
    licenseManager = {
      image = "6803f9562b941c23db81a2eae5914561f96fa748536199a010fe6f24922b2878";
      imageFile = pkgs.requireFile {
        name = "lumericalLicenseManager.tar";
        sha256 = "ftEZADv8Mgo5coNKs+gxPZPl/YTV3FMMgrF3wUIBEiQ=";
        message = "Source not found.";
      };
      license = pkgs.requireFile {
        name = "license";
        sha256 = "07rwin14py6pl1brka7krz7k2g9x41h7ks7dmp1lxdassan86484";
        message = "Source file not found.";
      };
      sifImageFile = pkgs.requireFile {
        name = "lumericalLicenseManager.sif";
        sha256 = "RZQYos2B5MfA6rkCJWsfCys1wn6dBE8mQ4P3JYmfE8M=";
        message = "Source file not found.";
      };
    };
  };
  vesta = rec {
    version = "3.5.8";
    src = pkgs.fetchurl {
      url = "https://jp-minerals.org/vesta/archives/${version}/VESTA-gtk3.tar.bz2";
      sha256 = "1y4dhqhk0jy7kbkkx2c6lsrm5lirn796mq67r5j1s7xkq8jz1gkq";
    };
    desktopFile = pkgs.fetchurl {
      url = "https://aur.archlinux.org/cgit/aur.git/plain/VESTA.desktop?h=vesta&id=4fae08afc37ee0fd88d14328cf0d6b308fea04d1";
      sha256 = "Tq4AzQgde2KIWKA1k6JlxvdphGG9JluHMZjVw0fBUeQ=";
    };
  };
  pslist = {
    version = "1.4.0";
    src = pkgs.fetchzip {
      url = "https://launchpad.net/ubuntu/+archive/primary/+sourcefiles/pslist/1.4.0-6/pslist_1.4.0.orig.tar.xz";
      sha256 = "1sp1h7ccniz658ms331npffpa9iz8llig43d9mlysll420nb3xqv";
    };
  };
  vaspkit = rec {
    version = "1.5.1";
    potcar = pkgs.requireFile {
      name = "POTCAR";
      sha256 = "01adpp9amf27dd39m8svip3n6ax822vsyhdi6jn5agj13lis0ln3";
      hashMode = "recursive";
      message = "POTCAR not found.";
    };
    vaspkit = pkgs.fetchurl {
      url = "mirror://sourceforge/vaspkit/Binaries/vaspkit.${version}.linux.x64.tar.gz";
      sha256 = "1cbj1mv7vx18icwlk9d2vfavsfd653943xg2ywzd8b7pb43xrfs1";
    };
  };
  mathematica = pkgs.mathematica.src;
  # 本地基于 ubunturesolute 构建的 0.0.17 镜像（尚未推送 registry）。
  # 若在其它机器上重建，需先用 nix-store --add-fixed 导入同名 tar，或推送镜像后同步 imageDigest。
  wechat = pkgs.dockerTools.pullImage {
    imageName = "nickrunning/wechat-selkies";
    imageDigest = "sha256:2e1ae2f132f02ee6301e4f09e5a34b5e06e9680397e65a97182886167d117c9b";
    hash = "sha256-dhR5z/i4lwxSu8GauOTdPS6H4DT2BFAzSo2UsZG8OPs=";
    finalImageName = "nickrunning/wechat-selkies";
    finalImageTag = "0.0.17";
  };
  atat = pkgs.fetchurl {
    url = "https://axelvandewalle.github.io/www-avdw/atat/atat3_52.tar.gz";
    sha256 = "05km1ksh0bpjji5aindaxgsp4yf9w3s043kqvyb01cvmhc3zndl5";
  };
  atomkit = pkgs.fetchurl {
    url = "mirror://sourceforge/atomkit/Binaries/atomkit.0.9.0.linux.x64.tar.gz";
    sha256 = "0y9z7wva7zikh83w9q431lgn3bqkh1v5w6iz90dwc75wqwk0w5jr";
  };
  # download include from /opt/ibm/lsfsuite/lsf/10.1/include into lsf/include
  # download lib from /opt/ibm/lsfsuite/lsf/10.1/linux2.6-glibc2.3-x86_64/lib into lsf/lib and only preserve .so
  lsf = pkgs.requireFile {
    name = "lsf";
    sha256 = "0rij4xx705yj1vr5jd31hb8izmb35vkrdql0850qc5cn30jnkf4l";
    hashMode = "recursive";
    message = "lsf not found.";
  };
  pyrho = pkgs.fetchFromGitHub {
    owner = "materialsproject";
    repo = "pyrho";
    tag = "v0.5.2";
    hash = "sha256-NPY6D4O0wk3PmSPTNfTZw9/ZC3c2ybAizJIGvweJXtY=";
  };
  mp-api = pkgs.fetchFromGitHub {
    owner = "materialsproject";
    repo = "api";
    tag = "v0.47.2";
    hash = "sha256-ZJNtTZ8aYK2viLjck1LLKHfrc7RL/rrbRJDEcBSX3vU=";
  };
  emmet = pkgs.fetchFromGitHub {
    owner = "materialsproject";
    repo = "emmet";
    tag = "v0.88.3";
    hash = "sha256-T4JUB6M7GUL0ps4/7569F7X4G2sjaQlYwT5JqbRad7Q=";
  };
  pymatgen-io-validation = rec {
    version = "0.1.4";
    src = pkgs.fetchPypi {
      pname = "pymatgen_io_validation";
      inherit version;
      hash = "sha256-s/Kd6awwqNEq+6jZuIgqa7uqIRdak2RK+0xVowOxc2k=";
    };
  };
  pubchempy = rec {
    version = "1.0.5";
    src = pkgs.fetchPypi {
      pname = "pubchempy";
      inherit version;
      hash = "sha256-CPCyqCpcql1h4Uk11lXaVUYC17Vob+Zhq1hMiC//9iM=";
    };
  };
  shakenbreak = rec {
    version = "3.4.4";
    src = pkgs.fetchPypi {
      pname = "shakenbreak";
      inherit version;
      hash = "sha256-Tc4TUmYM8Gfnws6N5cUMIQzoddUHXNr4gKjBKe9YPiE=";
    };
  };
  cmcrameri = rec {
    version = "1.10";
    src = pkgs.fetchPypi {
      pname = "cmcrameri";
      inherit version;
      hash = "sha256-OKd2NZBAZ0y0AoaV+vASHQzK20Du4MmDTrSUdnSWK34=";
    };
  };
  doped = rec {
    version = "3.2.1";
    src = pkgs.fetchPypi {
      pname = "doped";
      inherit version;
      hash = "sha256-3dyS1+n4bca5M2YWUnwZgcK3I0VyVlroPWhZajb8onI=";
    };
  };
  hiphive = rec {
    version = "1.5";
    src = pkgs.fetchPypi {
      pname = "hiphive";
      inherit version;
      hash = "sha256-qBYmhiZa7YjPpq0nIfOWKRAlJRAIeUhFMMt8JSaaw4Y=";
    };
  };
  trainstation = rec {
    version = "1.2";
    src = pkgs.fetchPypi {
      pname = "trainstation";
      inherit version;
      hash = "sha256-4s2hcWoJ+YkwqjRkC9sqwF5J5nWv5Ul52BZX8/rDfZs=";
    };
  };
  pymatgen-analysis-defects = rec {
    version = "2026.10.24";
    src = pkgs.fetchPypi {
      pname = "pymatgen_analysis_defects";
      inherit version;
      hash = "sha256-D78WygKokDIsNI6L0vdLCZ3m38zq71HgmUGg3bQ2daE=";
    };
  };
  phono3py = rec {
    version = "4.11.0";
    src = pkgs.fetchPypi {
      pname = "phono3py";
      inherit version;
      hash = "sha256-6ZZNvd/xfHOd8ltKuhg2dgXTr6rcxZPXv+dmwGJQTds=";
    };
  };
  dockerhub-mcp = rec {
    pname = "dockerhub-mcp";
    version = "1.0.0";
    src = pkgs.fetchFromGitHub {
      owner = "docker";
      repo = "hub-mcp";
      rev = "68f4c79223f3ac2a5b6732de58ce7ba22aa8f1a8";
      hash = "sha256-wkPuRKmJoT3tyh7ECInwpnkf0vM/9ecN1Ax6aczqyuY=";
    };
    npmDeps = pkgs.fetchNpmDeps {
      name = "${pname}-${version}-npm-deps";
      inherit src;
      hash = "sha256-di/EDkHKQrUySc5wtyK2z/nqwAT1UEymx69bVPf+oaM=";
    };
  };
  vikunja-mcp = rec {
    pname = "vikunja-mcp";
    version = "1.2.0";
    src = pkgs.fetchFromGitHub {
      owner = "0xK3vin";
      repo = "vikunja-mcp";
      rev = "d641511fd0ed9f31bd85318100f6cd3833202a8a";
      hash = "sha256-hbIEk0+NwiCyM3qOR5rbpgAZJSPk98rPmItjWrQnchA=";
    };
    npmDepsHash = "sha256-sPF+e8hgIjUE6TByuZzuE1blsDUtTqTT98HFlh1HAdI=";
  };
  android-mcp = rec {
    pname = "android-mcp";
    version = "0.3.0";
    src = pkgs.fetchFromGitHub {
      owner = "CursorTouch";
      repo = "Android-MCP";
      rev = "v${version}";
      hash = "sha256-X/DO6K+ATUdEb4YFVC3WTB0zmfK9xiERbNR8jhNL7vI=";
    };
  };
  computer-use-linux = rec {
    pname = "computer-use-linux";
    version = "0.7.67";
    src = pkgs.fetchFromGitHub {
      owner = "agent-sh";
      repo = "computer-use-linux";
      rev = "v${version}";
      hash = "sha256-ZPXx/E2QStodthHG4XH97GxaGkJ3oLwV4UB7EEYsSoQ=";
    };
    cargoHash = "sha256-stJzlP6PHqiVsNEmiqhWkM6OSA09Q1nTPLShhGvPmnQ=";
  };
  models = {
    bge-m3 = pkgs.fetchgit {
      url = "https://huggingface.co/BAAI/bge-m3";
      rev = "5617a9f61b028005a4858fdac845db406aefb181";
      fetchLFS = true;
      sparseCheckout = [
        "colbert_linear.pt"
        "config.json"
        "pytorch_model.bin"
        "sentencepiece.bpe.model"
        "sparse_linear.pt"
        "special_tokens_map.json"
        "tokenizer.json"
        "tokenizer_config.json"
      ];
      hash = "sha256-5NQXk8zd9Cf0SC5fPnAlmOQawB3O7+y7FxQfrnHDvaY=";
    };
  };
  hindsight = {
    api = pkgs.fetchgit {
      url = "https://github.com/vectorize-io/hindsight";
      rev = "0f6f5c64c610a8e04bb2248c53fc28e038eb5f15";
      sparseCheckout = [
        "pyproject.toml"
        "uv.lock"
        "hindsight-api-slim"
      ];
      hash = "sha256-eLKpPJUMhEifUVU4TvIrv7LXfDJke9jDxyPEcRybog8=";
    };
    control-plane = rec {
      version = "1.3.2";
      src = pkgs.fetchurl {
        url = "https://registry.npmjs.org/@vectorize-io/hindsight-control-plane/-/hindsight-control-plane-${version}.tgz";
        hash = "sha256-/XvEw70oXyUZpc4YgsrguQ7QkwQsv7zvYwsmErpIkDk=";
      };
    };
  };
  matlab = {
    iso = pkgs.requireFile {
      name = "Matlab2025bLin.iso";
      # nix store add-file ./Matlab2025bLin.iso
      # nix hash file --type sha256 --base32 ./Matlab2025bLin.iso
      sha256 = "0wnnxk2md0asa21rx6xv9gai4y81midki4n6qqm9009sq155dbs8";
      message = "Matlab2025bLin.iso not found.";
    };
    docIso = pkgs.requireFile {
      name = "Matlab2025bLinDocs.iso";
      # nix store add-file ./Matlab2025bLinDocs.iso
      # nix hash file --type sha256 --base32 ./Matlab2025bLinDocs.iso
      sha256 = "1crfhamgfldcg41df05193mpqhb84wglmh7cvqj64rv759mnr6z8";
      message = "Matlab2025bLinDocs.iso not found.";
    };
    crack = pkgs.requireFile {
      name = "libmwlmgrimpl.so";
      # nix store add-file ./libmwlmgrimpl.so
      # nix hash file --type sha256 --base32 ./libmwlmgrimpl.so
      sha256 = "0canavn2jy927rshm9h4nmh7cyp1b3ylq9gax64vmarl2c6zpy6l";
      message = "libmwlmgrimpl.so not found.";
    };
    license = pkgs.requireFile {
      name = "license.lic";
      # nix store add-file ./license.lic
      # nix hash file --type sha256 --base32 ./license.lic
      sha256 = "1j5csfp417hb7ns5wca7vdmj5i93d9x6qgrwvqfkj1z0x38dn1kp";
      message = "license.lic not found.";
    };
    fileInstallationKey = "63733-59078-50866-02827-32355-07987-57979-17850-05492-24096-05227-42839-55624-20610-22640-51189";
  };
  # Run nix store add-file for each snapshot in wiki-constellation-data/dist.
  aideskConstellation = {
    sqlite = pkgs.requireFile {
      name = "constellation.sqlite";
      sha256 = "sha256-obBKWX9VdWa21sPtFoFVWDsd5aJAYReTw1fxhUxQv0A=";
      message = "Run nix store add-file ./constellation.sqlite";
    };
    points = pkgs.requireFile {
      name = "points-l123.wkcp";
      sha256 = "sha256-gZz/pz02QX9HgtLmBO7bLgSIZun9r/s294sXpOrX3CI=";
      message = "Run nix store add-file ./points-l123.wkcp";
    };
  };
  grafanaDashboards = {
    node-exporter = pkgs.fetchurl {
      url = "https://grafana.com/api/dashboards/1860/revisions/46/download";
      sha256 = "18yfc6cji2yfbcc8xsbqdxxsxmg3qf5n9aadz40wkm1mqmfxr3g5";
    };
    nginx-vts = pkgs.fetchurl {
      url = "https://grafana.com/api/dashboards/20043/revisions/1/download";
      sha256 = "1r3rs5v36y80w3mmw083713y51ayvzwhvac4l2jqc787r6s0nwlg";
    };
    v2ray-exporter = pkgs.fetchurl {
      url = "https://grafana.com/api/dashboards/11545/revisions/3/download";
      sha256 = "10q9i9vyx9c0z045b626jyfijy09khmv9015msrxvqwjc5fpy1rj";
    };
  };
  centos7-kernel-source = rec {
    version = "3.10.0-1127.el7";
    src = pkgs.fetchurl {
      url = "https://vault.centos.org/7.8.2003/os/Source/SPackages/kernel-${version}.src.rpm";
      hash = "sha256-CkK+11rUTN2+vfcQBIm4+Yywr5mD/XlFFDZi/TRte+c=";
    };
  };
  blog-buildproxy = [
    {
      url = "https://cdn.jsdelivr.net/npm/flexsearch@0.8.143/dist/flexsearch.bundle.min.js";
      file = pkgs.fetchurl {
        url = "https://cdn.jsdelivr.net/npm/flexsearch@0.8.143/dist/flexsearch.bundle.min.js";
        hash = "sha256-Qz6UGopXPruZMfwW/HUmara5P1aawvtPPcZoguBBb0w=";
      };
      status_code = 200;
      headers = {
        "content-type" = "application/javascript; charset=utf-8";
        "content-length" = "15422";
      };
    }
    {
      url = "https://cdn.jsdelivr.net/npm/mermaid@latest/dist/mermaid.min.js";
      file = pkgs.fetchurl {
        url = "https://cdn.jsdelivr.net/npm/mermaid@latest/dist/mermaid.min.js";
        hash = "sha256-cBN+d7snO7LvlyuG6LBADMqL5TyyW/xFkRoYbcmGZd4=";
      };
      status_code = 200;
      headers = {
        "content-type" = "application/javascript; charset=utf-8";
        "content-length" = "914605";
      };
    }
  ];
  pybinding-buildproxy = [
    {
      url = "https://gitlab.com/libeigen/eigen/-/archive/3.3.3/eigen-3.3.3.tar.gz";
      file = pkgs.fetchurl {
        url = "https://gitlab.com/libeigen/eigen/-/archive/3.3.3/eigen-3.3.3.tar.gz";
        hash = "sha256-/XJpQ5C9joFYYgVxfSz4I+cY9YS3eaFV23R9HmhIGi4=";
      };
      status_code = 200;
      headers = {
        "content-type" = "application/octet-stream";
        "content-disposition" = "attachment; filename=eigen-3.3.3.tar.gz";
      };
    }
    {
      url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/variant.hpp";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/variant.hpp";
        hash = "sha256-TsAoFQ3nrnXwS8cxg2RLiu6U7CxZGYHmIm7mHemTgSA=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "31575";
      };
    }
    {
      url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/recursive_wrapper.hpp";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/recursive_wrapper.hpp";
        hash = "sha256-Su1xw27Ctf7TM8isDU8SGXiKg9rM9LvxEh8bUiaGnR0=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "2632";
      };
    }
    {
      url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/variant_visitor.hpp";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/mapbox/variant/v1.1.4/include/mapbox/variant_visitor.hpp";
        hash = "sha256-JiPsMvUm0V8P/cXxM3BMHrCAk+cU2JGzWAoK5T2e9DI=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "743";
      };
    }
    {
      url = "https://github.com/p12tic/libsimdpp/archive//v2.0-rc2.tar.gz";
      file = pkgs.fetchurl {
        url = "https://github.com/p12tic/libsimdpp/archive//v2.0-rc2.tar.gz";
        hash = "sha256-dLYHn29FfiMm8HGclKiB/XN4Xu71mpKGjGmTWcuXndg=";
      };
      status_code = 200;
      headers = {
        "content-disposition" = "attachment; filename=libsimdpp-2.0-rc2.tar.gz";
        "content-type" = "application/x-gzip";
        "content-length" = "287439";
      };
    }
    {
      url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/format.h";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/format.h";
        hash = "sha256-7v0pfyt2c2KDtMhot68W9nt13pN+j2OswuuKeB/ZnBs=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "119800";
      };
    }
    {
      url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/format.cc";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/format.cc";
        hash = "sha256-cwjmLJljDJ/iQbF5dD6PHnvUSGYfx1Elfq1kebFVzE0=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "28777";
      };
    }
    {
      url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/ostream.h";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/ostream.h";
        hash = "sha256-is8VgEdM7FovPR6X3MuRGoPfd+Gm7vtHT+3r6rZasII=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "2830";
      };
    }
    {
      url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/ostream.cc";
      file = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/fmtlib/fmt/3.0.2/fmt/ostream.cc";
        hash = "sha256-NKg67BJHmwd5YAIkOqjNEDjvqSspLFHN2+23W5XImSQ=";
      };
      status_code = 200;
      headers = {
        "content-type" = "text/plain; charset=utf-8";
        "content-length" = "1073";
      };
    }
  ];
  hrx-loom = rec {
    rev = "ca2bea57ff07ab64cc8ec3b6ce21e08dd39e349b";
    version = "0-unstable-2026-12-21";
    src = pkgs.fetchFromGitHub {
      owner = "ROCm";
      repo = "hrx-system";
      inherit rev;
      hash = "sha256-L/bn2NALmKVoG99tchJUQSJgDEirRBLuip2oeqWQyZE=";
    };
    deps = pkgs.stdenvNoCC.mkDerivation {
      pname = "hrx-system-deps";
      inherit version src;
      nativeBuildInputs = [
        pkgs.cacert
        pkgs.curl
        pkgs.python3
      ];
      dontConfigure = true;
      buildPhase = ''
        runHook preBuild
        python3 ${./overlay/packages/hrx-loom/hrx-deps.py} fetch . "$out"
        runHook postBuild
      '';
      dontInstall = true;
      dontFixup = true;
      outputHashMode = "recursive";
      outputHashAlgo = "sha256";
      outputHash = "sha256-GOUMx81BvlVjpqlqPQgfNC7sEsl3rNmiMJIM2V5NLUE=";
    };
    serveWebDeps = pkgs.fetchPnpmDeps {
      pname = "hrx-loom-serve-web-deps";
      inherit version;
      src = "${src}/build_tools/serve_web";
      pnpm = pkgs.pnpm_10;
      fetcherVersion = 5;
      hash = "sha256-gNxP7KLjj3aeVqgi3KnW6JmXgxJWkAH3tMn7uvOP5xg=";
    };
  };
  # 拉取模型并入库：
  #   HF_HUB_DISABLE_XET=1 uvx --python 3.12 --from 'hrx-loom[hf]' loom-fetch --no-input \
  #     "huggingface:loom-fun/Qwen4-35B-A3B-UD-Q4_K_XL-loom:vision-mtp" --output=/tmp/qwen4-loom
  #   cp -rL --reflink=auto /tmp/qwen4-loom /tmp/qwen4-loom-stage && rm -f /tmp/qwen4-loom-stage/.loom-fetch.lock && chmod -R a+rX /tmp/qwen4-loom-stage
  #   nix store add --mode nar --hash-algo sha256 --name Qwen4-35B-A3B-UD-Q4_K_XL-loom /tmp/qwen4-loom-stage
  loom.qwen4-35b-a3b-ud-q4-k-xl = pkgs.requireFile {
    name = "Qwen4-35B-A3B-UD-Q4_K_XL-loom";
    hash = "sha256-gIYBb2vAzCE5aBywf8FLjrkpiaZVTnBnTqFOg4XuVyw=";
    hashMode = "recursive";
    message = ''
      Model not found in Nix store. See comments in src.nix for loom-fetch and nix store add instructions.
    '';
  };
}
