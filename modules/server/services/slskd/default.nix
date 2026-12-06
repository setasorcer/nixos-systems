{ config, lib, ... }:

let
  service = "slskd";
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
      default = "${service}.${server.publicDomain}";
    };
    port.web = lib.mkOption {
      type = lib.types.int;
      default = 5030;
    };
    port.listen = lib.mkOption {
      type = lib.types.int;
      default = 50300;
    };
  }; 
  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      environmentFile = config.sops.secrets.slskd-env.path;
      domain = null;
      settings = {
        directories.incomplete = "${server.dataDir}/downloads/incomplete";
        directories.downloads = "${server.dataDir}/downloads/complete";
        shares.directories = [
          "${server.dataDir}/media/music"
          "${server.dataDir}/media/ost"
        ];
        #directories.downloads = "/mnt/zichi/media/music/picard";
        web.port = cfg.port.web;
        soulseek.listen_port = cfg.port.listen;
      };
    };
    services.nginx.virtualHosts."${cfg.url}" = {
      useACMEHost = config.server.publicDomain;
      forceSSL = true;
    
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString cfg.port.web}";
        proxyWebsockets = true;
        recommendedProxySettings = true;
      };
    };
    services.caddy.virtualHosts."${cfg.url}" = {
      extraConfig = ''
        reverse_proxy localhost:${toString cfg.port.web}
      '';
    };
    
    # Almost forgot this lmao
    networking.firewall.allowedTCPPorts = [ cfg.port.listen ];
    users.users.${service}.extraGroups = [ "kyoka" ];
  };
}
