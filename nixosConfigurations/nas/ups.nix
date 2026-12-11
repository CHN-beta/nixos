{ pkgs, ... }:
let
  upsmonPasswordFile = pkgs.writeText "nut-upsmon-password" "upsmon-password-local";
  upsschedCmd = pkgs.writeShellScript "upssched-cmd" ''
    case "$1" in
      onbatt-shutdown)
        echo "UPS on battery for 5 minutes, initiating shutdown" >&2
        exec ${pkgs.nut}/sbin/upsmon -c fsd
        ;;
      *)
        echo "upssched: unrecognized command: $1" >&2
        ;;
    esac
  '';
in
{
  environment.systemPackages = [ pkgs.nut ];
  systemd.tmpfiles.rules = [
    "d /run/nut/upssched 0700 nutmon nutmon -"
  ];
  power.ups = {
    enable = true;
    mode = "standalone";
    schedulerRules = toString (
      pkgs.writeText "upssched.conf" ''
        CMDSCRIPT ${upsschedCmd}
        PIPEFN /run/nut/upssched/upssched.pipe
        LOCKFN /run/nut/upssched/upssched.lock

        AT ONBATT * START-TIMER onbatt-shutdown 300
        AT ONLINE * CANCEL-TIMER onbatt-shutdown
      ''
    );
    ups."nas-ups" = {
      driver = "nutdrv_qx";
      port = "auto";
      directives = [
        "vendorid = 0665"
        "productid = 5161"
        "subdriver = cypress"
        "override.battery.runtime.low = 300"
        "default.ups.realpower.nominal = 360"
        "default.ups.power.nominal = 650"
      ];
    };
    users."upsmon" = {
      passwordFile = "${upsmonPasswordFile}";
      upsmon = "primary";
    };
    upsmon = {
      monitor."nas-ups" = {
        user = "upsmon";
        passwordFile = "${upsmonPasswordFile}";
        type = "primary";
      };
      settings = {
        NOTIFYFLAG = [
          [
            "ONLINE"
            "SYSLOG+WALL+EXEC"
          ]
          [
            "ONBATT"
            "SYSLOG+WALL+EXEC"
          ]
        ];
      };
    };
  };
}
