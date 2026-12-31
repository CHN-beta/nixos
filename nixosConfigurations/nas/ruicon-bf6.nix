{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  nixos.system.sops = {
    secrets = lib.mkMerge [
      (
        [
          "jwt_secret"
          "vision_token"
          "admin_username"
          "admin_initial_password"
        ]
        |> map (field: "ruicon-bf6/${field}")
        |> lib.flip lib.genAttrs (_: { })
      )
      { "ruicon-bf6/database_password".key = "postgresql/ruicon_bf6"; }
    ];
    templates."ruicon-bf6/secrets.yaml" = {
      owner = "ruicon-bf6";
      group = "ruicon-bf6";
      content =
        [
          "jwt_secret"
          "vision_token"
          "admin_username"
          "admin_initial_password"
          "database_password"
        ]
        |> lib.flip lib.genAttrs' (
          n: lib.nameValuePair n config.nixos.system.sops.placeholder."ruicon-bf6/${n}"
        )
        |> lib.toJSON;
    };
  };
  users = {
    groups.ruicon-bf6.gid = config.nixos.user.gid.ruicon-bf6;
    users.ruicon-bf6 = {
      isSystemUser = true;
      uid = config.nixos.user.uid.ruicon-bf6;
      group = "ruicon-bf6";
      extraGroups = [ "render" ];
    };
  };
  nixos.services = {
    postgresql.instances.ruicon_bf6 = { };
    nginx.https."ruicon-bf6.chn.moe".location = {
      "/".static = {
        root = "${pkgs.localPkgs.ruicon-bf6.frontend}";
        tryFiles = [
          "$uri"
          "$uri/"
          "/index.html"
        ];
      };
      "/api/".proxy.upstream = "http://127.0.0.1:8066";
    };
  };
  systemd.services = {
    ruicon-bf6 = rec {
      wantedBy = [ "multi-user.target" ];
      requires = [
        "postgresql.service"
        "postgresql-setup.service"
      ];
      after = requires;
      environment = {
        XDG_RUNTIME_DIR = "/run/ruicon-bf6";
        XDG_CACHE_HOME = "/run/ruicon-bf6";
      };
      serviceConfig = {
        User = "ruicon-bf6";
        RuntimeDirectory = "ruicon-bf6";
        ExecStart =
          let
            yaml = pkgs.writeText "ruicon-bf6.yaml" (
              builtins.toJSON (
                pkgs.localPkgs.fromYaml (builtins.readFile "${self.inputs.ruicon-bf6}/config/default.yaml")
                // {
                  listen = "127.0.0.1:8066";
                  database_url = "postgresql://ruicon_bf6@127.0.0.1:5432/ruicon_bf6";
                  public_origin = "https://ruicon-bf6.chn.moe";
                  simulation_enabled = true;
                  history_partition_mode = "monthly";
                }
              )
            );
          in
          "${lib.getExe pkgs.localPkgs.ruicon-bf6.backend} --config ${yaml} --secrets-file ${
            config.nixos.system.sops.templates."ruicon-bf6/secrets.yaml".path
          }";
        Restart = "on-failure";
        RestartSec = 2;
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ProtectKernelTunables = true;
        ProtectControlGroups = true;
        CapabilityBoundingSet = "";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
          "AF_NETLINK"
        ];
      };
    };
  };
}
