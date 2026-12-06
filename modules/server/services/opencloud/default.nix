{ config, lib, pkgs, ... }:

let
  service = "opencloud";
  cfg = config.server.services.${service};
  server = config.server;
in
{
  options.server.services.${service} = {
    enable = lib.mkEnableOption {
      description = "Enable ${service}";
    };
    url = lib.mkOption {
      type = lib.types.str;
      default = "cloud.${server.publicDomain}";
    };
    port = lib.mkOption {
      type = lib.types.int;
      default = 9200;
    };
  };
  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      package = pkgs.opencloud;

      address = "0.0.0.0";
      stateDir = "${server.dataDir}/files/cloud";
      port = cfg.port;
      url = "https://${cfg.url}";
      environment = {
        PROXY_TLS = "false";
        OC_URL = "https://${cfg.url}";
      };
    };
    networking.firewall.allowedTCPPorts = [ cfg.port ];
    services.nginx.virtualHosts."${cfg.url}" = {
      useACMEHost = config.server.publicDomain;
      forceSSL = true;
    
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString cfg.port}";
        proxyWebsockets = true;
        recommendedProxySettings = true;
      };
    };
    services.caddy.virtualHosts."${cfg.url}" = {
      extraConfig = ''
        reverse_proxy localhost:${toString cfg.port}
      '';
    };

  };
}
