{ config, ... }:
let
  inherit (config.nixos.services.aidesk) users;
in
{
  nixos.services.authelia = {
    inherit users;
    clients = [
      {
        clientId = "gitea";
        clientName = "Gitea";
        redirectUris = [ "https://gitea.chn.moe/user/oauth2/authelia/callback" ];
      }
    ];
  };
  services.authelia.instances.main.settings.access_control.rules = [
    {
      domain = [
        "api.aidesk.chn.moe"
        "api2.aidesk.chn.moe"
      ];
      policy = "one_factor";
      subject = builtins.map (user: "user:${user}") users;
    }
  ];
}
