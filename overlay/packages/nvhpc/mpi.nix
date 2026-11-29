{
  stdenv,
  lib,
  openmpi,
}:
(openmpi.override {
  inherit stdenv;
  gfortran = null;
  cudaSupport = false;
  enablePrefix = true;
  enableSubstitute = false;
}).overrideAttrs
  (prev: {
    configureFlags =
      (builtins.filter (
        f:
        !(lib.hasPrefix "--without-cuda" f)
        && f != "--disable-mca-dso"
        && f != "--disable-dlopen"
      ) prev.configureFlags)
      ++ [
        "--enable-mca-dso"
        "--enable-dlopen"
        "--with-cuda=${stdenv.cc.cc}/Linux_x86_64/${stdenv.cc.cc.version}/cuda/${stdenv.cc.cc.passthru.src.cudaVersion}"
        "--with-slurm"
      ];
    passthru = prev.passthru // {
      cudaSupport = true;
    };
  })
