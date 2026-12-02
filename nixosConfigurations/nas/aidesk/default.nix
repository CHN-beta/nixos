{ config, lib, ... }:
{
  imports = lib.findModules ./.;
  options.nixos.services.aidesk.users = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    readOnly = true;
    default =
      config.nixos.system.sops.availableKeys
      |> lib.filter (user: builtins.length user == 3 && lib.lists.hasPrefix [ "authelia" "users" ] user)
      |> map (user: builtins.elemAt user 2);
  };
}
