{ config, lib, ... }:

let
  service = "romm";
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
    port = lib.mkOption {
      type = lib.types.int;
      default = 8080;
    };
  };
  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      nginx.virtualHost = cfg.url;
      redis.port = 6380;
      environmentFile = config.sops.secrets.romm-env.path;
      extraEnvironment = {
        HASHEOUS_API_ENABLED = "true";
      };
    };
    fileSystems."/var/lib/romm/library" = {
      device = "${server.dataDir}/media/roms";
      fsType = "none";
      options = [ "bind" ];
    };
    services.nginx.virtualHosts."${cfg.url}" = {
      useACMEHost = config.server.publicDomain;
      forceSSL = true;
    };
  };
}
