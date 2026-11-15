{ pkgs, ... }:
let
  # The game refuses to save if the save directory is bind mounted / a
  # symlink... We therefore sync things manually.
  syncOotss = pkgs.writeShellScript "order-of-the-sinking-star-sync" ''
    ${pkgs.unison}/bin/unison -auto -batch \
      "$STATE/prefix" \
      "$WINEPREFIX/drive_c/users/moon/Saved Games/Order of the Sinking Star"
  '';
in
{
  satellite.games.entries.braid = {
    name = "Braid";
    developers = [ "Number None" ];
    release = "2008-08-06";
    description = ''
      Control the flow of time to solve puzzles in this new version of the 
      indie classic, featuring fully repainted artwork, a new world of 
      puzzles, and seriously in-depth commentary.
    '';

    script = "umu";
    file = "steam/braid64_d3d11_final.exe";
    paths = [ "AppData/Roaming/Braid, Anniversary Edition" ];

    assets = {
      poster = ./assets/braid/grid.png;
      logo = ./assets/braid/logo.png;
      icon = ./assets/braid/icon.png;
      background = ./assets/braid/background.jpg;
    };
  };

  satellite.games.entries.order-of-the-sinking-star = {
    name = "Order of the Sinking Star";

    script = "umu";
    file = "steam/sinking_star.exe";

    exec.pre = syncOotss;
    exec.post = syncOotss;

    assets = {
      poster = ./assets/ootss/grid.jpg;
      icon = ./assets/ootss/icon.png;
      background = ./assets/ootss/background.jpg;
    };
  };
}
