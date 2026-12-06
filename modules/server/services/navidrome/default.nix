{ config, lib, ... }:

let
  service = "navidrome";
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
      default = 4533;
    };
  };
  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      settings = {
        MusicFolder = "${server.dataDir}/media/music";
        Port = cfg.port;
        Address = "0.0.0.0";
        Plugins.Enabled = true;
        EnableInsightsCollector = false;
        LyricsPriority = ".ttml,.yaml,.yml,.elrc,.srt,nd-lyrics,embedded,.lrc,.txt";

        EnableStarRating = false;
        Jellyfin.Enabled = true;
      };

      withPlugins = p: [ p.lyrics-plugin ];
    };
    systemd.services.navidrome.serviceConfig = {
      # The module appends ${settings.MusicFolder} to BindReadOnlyPaths.
      # Re-declare the list without it (keep the entries the module relies on).
      BindReadOnlyPaths = lib.mkForce (
        [
          "${config.security.pki.caBundle}:/etc/ssl/certs/ca-certificates.crt"
          builtins.storeDir
          "/etc"
          "${server.dataDir}/media/ost"
        ]
        ++ lib.optionals config.services.resolved.enable [
          "/run/systemd/resolve/stub-resolv.conf"
          "/run/systemd/resolve/resolv.conf"
        ]
      );

      # ...and mount the library read-write instead.
      BindPaths = [ "${server.dataDir}/media/music" ];
    };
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
