{
  services = {
    printing = {
      listenAddresses = [ "*:631" ];
      allowFrom = [
        "localhost"
        "192.168.1.0/24"
        "192.168.2.0/24"
      ];
      browsing = true;
      defaultShared = true;
      openFirewall = true;
      startWhenNeeded = false;
      extraConf = ''
        ServerAlias *
      '';
    };
    avahi.settings = {
      publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
      };
      server.allow-interfaces = [
        "lan2"
        "nixvirt"
        "lan1.20"
      ];
      reflector.enable-reflector = true;
    };
  };
  hardware.printers = {
    ensureDefaultPrinter = "Canon_G1010";
    ensurePrinters = [
      {
        name = "Canon_G1010";
        description = "Canon PIXMA G1010";
        location = "NAS";
        deviceUri = "usb://Canon/G1010%20series?serial=700FD5";
        model = "gutenprint.5.3://bjc-G1000-series/expert";
        ppdOptions = {
          PageSize = "A4";
          printer-is-shared = "true";
        };
      }
    ];
  };
}
