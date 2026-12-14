{
  config = {
    nixos = {
      system = {
        fileSystems = {
          mount = {
            vfat."/dev/disk/by-partlabel/vps10-boot" = "/boot";
            btrfs."/dev/mapper/root" = {
              "/nix" = "/nix";
              "/nix/rootfs/current" = "/";
            };
          };
          swap = [ "/nix/swap/swap" ];
          luks.devices."/dev/disk/by-partlabel/vps10-root" = {
            mapper = "root";
            ssd = true;
          };
        };
        initrd.sshd = { };
        network.settings.dhcp = [ "ens18" ];
      };
      services = {
        sshd = { };
        fail2ban = { };
      };
    };
  };
}
