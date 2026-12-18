{ config, pkgs, lib, ... }:
let
  cfg = config.satellite.soulseek;
  scfg = config.services.slskd;

  confWithoutNullValues = (
    lib.filterAttrsRecursive (
      key: value: (builtins.tryEval value).success && value != null
    ) scfg.settings
  );

  settingsFormat = pkgs.formats.yaml {};
  configurationYaml = settingsFormat.generate "slskd.yml" confWithoutNullValues;
in
{
  options.satellite.soulseek = {
    enable = lib.mkEnableOption "satellite's soulseek integration";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets.soulseeker_env = {
      sopsFile = ../secrets.yaml;
      owner = scfg.user;
      group = scfg.group;
    };

    satellite.nginx.at."soul.${config.networking.hostName}".port = # .
      config.satellite.ports.soulseek-web;

    services.slskd = {
      domain = null; # We configure Nginx ourselves
      user = config.satellite.pilot.name;
      environmentFile = config.sops.secrets.soulseeker_env.path;
      settings = {
        remote_file_management = true;

        soulseek.listen_port = config.satellite.ports.soulseek;
        web.port = config.satellite.ports.soulseek-web;

        directories = {
          incomplete = "/var/lib/slskd/incomplete";
          downloads = "/var/lib/slskd/downloads";
        };

        shares.directories = [
          "/persist/data${config.users.users.pilot.home}/media/music/pebbles"
        ];
      };
    };

    systemd.services.slskd = {
      description = "A modern client-server application for the Soulseek file sharing network";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        User = scfg.user;
        Group = scfg.group;
        Environment = [ "DOTNET_USE_POLLING_FILE_WATCHER=1" ];
        EnvironmentFile = lib.mkIf (scfg.environmentFile != null) scfg.environmentFile;
        StateDirectory = "slskd"; # Creates /var/lib/slskd and manages permissions
        ExecStart = "${scfg.package}/bin/slskd --app-dir /var/lib/slskd --config ${configurationYaml}";
        Restart = "on-failure";
        ReadOnlyPaths = map (
          d: builtins.elemAt (builtins.split "[^/]*(/.+)" d) 1
        ) scfg.settings.shares.directories;
        ReadWritePaths =
          (lib.optional (scfg.settings.directories.incomplete != null) scfg.settings.directories.incomplete)
          ++ (lib.optional (scfg.settings.directories.downloads != null) scfg.settings.directories.downloads);
      };
    };

    users.groups = lib.optionalAttrs (scfg.group == "slskd") {
      slskd = { };
    };

    satellite.persistence.at.state.on."/var/lib".on.slskd = {
      permissions = { inherit (scfg) group user; };
      directories = [ "data" ];
    };

    satellite.persistence.at.cache.on."/var/lib".on.slskd = {
      permissions = { inherit (scfg) group user; };
      directories = [ "incomplete" "downloads" ];
    };
  };
}
