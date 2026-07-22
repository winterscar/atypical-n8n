{ lib, pkgs, ... }:
{
  # n8n is under the Sustainable Use License, marked unfree in nixpkgs
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [ "n8n" ];

  services.n8n = {
    enable = true;
    # tsc exceeds Node's default ~2G V8 heap cap when building n8n's cli
    # package on this droplet
    package = pkgs.n8n.overrideAttrs (old: {
      NODE_OPTIONS = "--max-old-space-size=4096";
    });
    environment = {
      N8N_LISTEN_ADDRESS = "127.0.0.1";
      N8N_PORT = 5678;
      N8N_HOST = "n8n.atypicalcompany.com";
      N8N_PROTOCOL = "https";
      # nginx terminates TLS in front of n8n
      N8N_PROXY_HOPS = 1;
      WEBHOOK_URL = "https://n8n.atypicalcompany.com/";
    };
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;

    virtualHosts."n8n.atypicalcompany.com" = {
      enableACME = true;
      forceSSL = true;

      locations."/" = {
        proxyPass = "http://127.0.0.1:5678";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_set_header Connection "";
          chunked_transfer_encoding off;
          proxy_buffering off;
          proxy_cache off;
        '';
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "acme@atypicalcompany.com";
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  # n8n is unfree so it isn't in the binary cache; the droplet builds it
  # from source, which OOMs without swap (2 vCPU / 4G RAM)
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];
}
