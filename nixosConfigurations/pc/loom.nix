{ self, pkgs, ... }:
{
  config = {
    environment.systemPackages = [ pkgs.localPkgs.hrx-loom ];

    systemd.services.loom = {
      description = "AMD Loom LLM Inference Server";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      environment = {
        HF_HUB_DISABLE_XET = "1";
      };
      serviceConfig = {
        Type = "simple";
        DynamicUser = true;
        StateDirectory = "loom";
        CacheDirectory = "loom";
        WorkingDirectory = "/var/lib/loom";
        SupplementaryGroups = [
          "render"
          "video"
        ];
        ExecStart = "${pkgs.localPkgs.hrx-loom}/bin/loom-serve --device=amdgpu --model=${self.src.loom.qwen4-35b-a3b-ud-q4-k-xl} --workspace_idle_ms=60000 --parameter_idle_ms=300000 --listen=127.0.0.1:11435";
        Restart = "on-failure";
        RestartSec = "5s";
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    nixos.services.nginx.https."loom.chn.moe".location."/".proxy.upstream = "http://127.0.0.1:11435";
  };
}
