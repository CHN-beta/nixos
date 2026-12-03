{ lib, config, ... }:
{
  config = lib.mkIf (builtins.elem "wyh" config.nixos.user.users) {
    users.users.wyh.hashedPassword = "$y$j9T$zhMtkySO1LFe8WNbONkWX.$PHUORbar1/6btxJ89RRiy3W1nvie6rTsicGmqm18pB9";
  };
}
