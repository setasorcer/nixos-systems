{ config, pkgs, ... }:

{
  sops.secrets = {
    "jellyfin-tui-password" = {};
  };
  home.packages = [ pkgs.jellyfin-tui ];
  home.file.".config/jellyfin-tui/config.yaml".text = ''
    servers:
      - name: Home Server
        password_file: ${config.sops.secrets.jellyfin-tui-password.path}
        url: https://jellyfin.sakujipalace.fyi
        username: sakuji
    mpv:
        replaygain: "album"
    keymap:
      e: QueueAppend
    discord: 1535215557463253052
    discord_art: "musicbrainz"
    discord_status: "state"

  '';
}
