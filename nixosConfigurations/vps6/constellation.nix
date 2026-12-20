{ lib, pkgs, ... }:
let
  dataDir = "/var/lib/aidesk-constellation";
  socket = "/run/aidesk-constellation/server.sock";
in
{
  users = {
    groups.aidesk-constellation = { };
    users = {
      aidesk-constellation = {
        isSystemUser = true;
        group = "aidesk-constellation";
      };
      nginx.extraGroups = [ "aidesk-constellation" ];
    };
  };

  # Snapshots are uploaded out of band; only root may replace them.
  systemd.tmpfiles.rules = [ "d ${dataDir} 0750 root aidesk-constellation -" ];
  systemd.services.aidesk-constellation = {
    description = "AI Desk public read-only constellation API";
    after = [ "systemd-tmpfiles-setup.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      User = "aidesk-constellation";
      Group = "aidesk-constellation";
      RuntimeDirectory = "aidesk-constellation";
      RuntimeDirectoryMode = "0750";
      UMask = "0007";
      ExecStart = "${lib.getExe pkgs.localPkgs.aidesk.constellation-server} --socket ${socket} --db ${dataDir}/constellation.sqlite --points-file ${dataDir}/points-l123.wkcp";
      Restart = "on-failure";
      PrivateNetwork = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      NoNewPrivileges = true;
      MemoryMax = "256M";
      ReadOnlyPaths = [ "-${dataDir}" ];
    };
  };

  services.nginx.appendHttpConfig = ''
    limit_req_zone $binary_remote_addr zone=aidesk_constellation:1m rate=10r/s;
  '';
  nixos.services.nginx.https."aidesk.chn.moe".location."/constellation/api/".proxy = {
    upstream = "http://unix:${socket}";
    websocket = false;
    setHeaders = {
      Host = "aidesk.chn.moe";
      Cookie = "";
      Authorization = "";
    };
    extraConfig = ''
      limit_except GET HEAD { deny all; }
      limit_req zone=aidesk_constellation burst=20 nodelay;
      limit_req_status 429;
      proxy_pass_request_body off;
      proxy_set_header Content-Length "";
      add_header X-Content-Type-Options nosniff always;
    '';
  };
}
