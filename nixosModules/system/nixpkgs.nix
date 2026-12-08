inputs: {
  options.nixos.system.nixpkgs =
    let
      inherit (inputs.lib) mkOption types;
    in
    {
      march = mkOption {
        type = types.nullOr types.nonEmptyStr;
        default = null;
      };
      hpcMarch = mkOption {
        type = types.nullOr types.nonEmptyStr;
        default = null;
      };
      cuda = mkOption {
        type = types.nullOr (
          types.submodule {
            options = {
              enableForAllPackages = mkOption {
                type = types.bool;
                default = true;
              };
            };
          }
        );
        default = null;
      };
      rocm = mkOption {
        type = types.nullOr (
          types.submodule {
            options = {
              enableForAllPackages = mkOption {
                type = types.bool;
                default = true;
              };
            };
          }
        );
        default = null;
      };
    };
  config =
    let
      inherit (inputs.config.nixos.system) nixpkgs;
    in
    {
      nixpkgs = inputs.self.lib.buildNixpkgsConfig (
        nixpkgs
        // {
          nixos = true;
          inherit (inputs.config.nixos.model) arch;
        }
      );
    };
}
