{ config, lib, ... }:
{
  nixos.services.nginx.https = {
    "xn--s8w913fdga.chn.moe".location = {
      "/files/".return.return = "302 https://media.xn--s8w913fdga.chn.moe:8443$request_uri";
      "/proxy/".proxy = {
        upstream = "http://127.0.0.1:${toString config.nixos.services.misskey.instances.misskey.port}";
        websocket = false;
        extraConfig = ''
          # Keep ?origin=1 requests (e.g. avatar crop) same-origin on the main host.
          if ($arg_origin = "") {
            return 302 https://media.xn--s8w913fdga.chn.moe:8443$request_uri;
          }
        '';
      };
    };
    "media.xn--s8w913fdga.chn.moe" = {
      # Expose only on public :8443, not on the shared internal 443 proxy ports.
      listen = { };
      global.rewriteHttps = false;
      location = {
        "/".return.return = "404";
      }
      // lib.genAttrs [ "/files/" "/proxy/" ] (_: {
        proxy = {
          upstream = "http://127.0.0.1:${toString config.nixos.services.misskey.instances.misskey.port}";
          websocket = false;
          setHeaders.Host = "xn--s8w913fdga.chn.moe";
          extraConfig = ''
            proxy_hide_header Access-Control-Allow-Origin;
            add_header Access-Control-Allow-Origin "*" always;
            add_header Access-Control-Allow-Methods "GET, HEAD, OPTIONS" always;
            proxy_redirect https://xn--s8w913fdga.chn.moe/files/ https://media.xn--s8w913fdga.chn.moe:8443/files/;
            proxy_redirect https://xn--s8w913fdga.chn.moe/proxy/ https://media.xn--s8w913fdga.chn.moe:8443/proxy/;
            if ($request_method = OPTIONS) {
              return 204;
            }
          '';
        };
      });
    };
  };
  services.nginx.virtualHosts."https:media.xn--s8w913fdga.chn.moe" = {
    listen =
      map
        (addr: {
          inherit addr;
          port = 8443;
          ssl = true;
          extraParameters = [ "http2" ];
        })
        [
          "0.0.0.0"
          "[::]"
        ];
    quic = true;
    http3 = true;
  };
  networking.firewall = {
    allowedTCPPorts = [ 8443 ];
    allowedUDPPorts = [ 8443 ];
  };
}
