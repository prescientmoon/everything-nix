{
  config,
  pkgs,
  lib,
  ...
}:
{
  satellite.games.entries.crypt-of-the-necrodancer = {
    name = "Crypt of the NecroDancer";
    developers = [ "Brace Yourself Games" "Blitworks" ];
    release = "2015-04-23";
    description = ''
      Crypt of the NecroDancer is an award winning hardcore roguelike rhythm
      game. Move to the music and deliver beatdowns to the beat! Groove to the
      epic Danny Baranowsky soundtrack, or select songs from your own MP3
      collection! 
    '';

    file = "game/NecroDancer64/NecroDancer";
    script = "steam-run";
    paths = [ 
      "${config.xdg.dataHome}/NecroDancer"
      "${config.xdg.configHome}/NecroDancer"
    ];

    assets = {
      poster = ./assets/crypt/grid.png;
      logo = ./assets/crypt/logo.png;
      icon = ./assets/crypt/icon.png;
      background = ./assets/crypt/background.png;
    };
  };

  # This service is responsible for unpacking mods downloaded from the Steam
  # workshop into the correct location the GOG version of the game can access.
  # TODO(2026-04-11): make this able to handle downloadable dungeons
  # TODO(2026-09-15): generalize this to unpacking workshop content for other
  # games
  systemd.user.services.crypt-steam-importer = {
    Install.WantedBy = [ "default.target" ];
    Service.Restart = "on-failure";
    Service.ExecStart =
      let
        steamDir = "${config.xdg.dataHome}/Steam";
        workshopContent = "${steamDir}/steamapps/workshop/content/247080";
        gameDir = "${config.satellite.games.state}/crypt-of-the-necrodancer/game/";
        cryptSteamImporter = pkgs.writeShellScript "crypt-steam-importer" ''
          set -euo pipefail # Fail on errors and whatnot
          for file in ${workshopContent}/*/*; do 
            if [ -f "$file" ]; then 
              ${lib.getExe pkgs.unzip} -u \
                "$file" "mods/*" \
                -d "${gameDir}"
            fi
          done
        '';
      in
      pkgs.writeShellScript "crypt-steam-importer-runner" ''
        set -euo pipefail # Fail on errors and whatnot
        ${lib.getExe pkgs.watchexec} \
          --watch "${workshopContent}" \
          ${cryptSteamImporter}
      '';
  };
}
