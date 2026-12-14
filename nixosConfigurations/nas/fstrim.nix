{
  lib,
  pkgs,
  ...
}:
{
  config = {
    fileSystems."/nix".options = [ "nodiscard" ];
    services.fstrim = {
      enable = true;
      interval = "*-*-* 03:00:00";
    };
    systemd = {
      services.fstrim.serviceConfig.ExecStart = [
        ""
        "${lib.getExe' pkgs.util-linux "fstrim"} --minimum 1M --verbose /nix"
      ];
      timers.fstrim.timerConfig.RandomizedDelaySec = 0;
    };
  };
}
