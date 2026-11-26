{
  pkgs,
  src,
  uv2nix,
  pyproject-nix,
  pyproject-build-systems,
}:
{
  api = pkgs.callPackage ./api.nix {
    src = src.api;
    inherit
      uv2nix
      pyproject-nix
      pyproject-build-systems
      ;
    python = pkgs.python313;
  };
  control-plane = pkgs.callPackage ./control-plane.nix {
    src = src.control-plane;
  };
}
