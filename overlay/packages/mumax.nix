{
  lib,
  buildGoModule,
  cudaPackages,
  src,
  cudaCapabilities ? cudaPackages.flags.cudaCapabilities,
  autoAddDriverRunpath,
}:
buildGoModule {
  name = "mumax";
  inherit src;
  postPatch = lib.optionalString (lib.versionAtLeast cudaPackages.cudaMajorVersion "13") ''
    substituteInPlace cuda/cu/context.go \
      --replace-fail 'C.cuCtxCreate(&ctx, C.uint(flags), C.CUdevice(dev))' 'C.cuCtxCreate(&ctx, nil, C.uint(flags), C.CUdevice(dev))'
  '';
  vendorHash = null;
  buildInputs = with cudaPackages; [
    libcufft
    libcurand
    cuda_cudart
    cuda_nvcc
  ];
  nativeBuildInputs = [
    cudaPackages.cuda_nvcc
    autoAddDriverRunpath
  ];
  env = {
    CUDA_CC = builtins.concatStringsSep " " cudaCapabilities;
    NIX_LDFLAGS = "-L${cudaPackages.cuda_cudart}/lib/stubs";
  };
  doCheck = false;
  postInstall = ''
    rm $out/bin/{doc,test}
  '';
}
