{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.nixos.services.sshd = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.submodule {
        options = {
          passwordAuthentication = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          groupBanner = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          motd = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
        };
      }
    );
    default = null;
  };
  config =
    let
      inherit (config.nixos.services) sshd;
    in
    lib.mkIf (sshd != null) (
      lib.mkMerge [
        {
          services.openssh = {
            enable = true;
            settings = {
              X11Forwarding = true;
              ChallengeResponseAuthentication = false;
              PasswordAuthentication = sshd.passwordAuthentication;
              KbdInteractiveAuthentication = false;
              UsePAM = true;
              GatewayPorts = "yes";
              StreamLocalBindUnlink = "yes";
            };
          };
        }
        (lib.mkIf sshd.motd {
          nixos.user.sharedModules = [
            (home-inputs: {
              config.programs.zsh.loginExtra = "motd${lib.optionalString sshd.groupBanner " --logo"}";
            })
          ];
          environment.systemPackages = [ pkgs.localPkgs.motd ];
        })
      ]
    );
}
