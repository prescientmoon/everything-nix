# Configure for the audio stack.
{ config, lib, pkgs, ... }:
{
  config = lib.mkIf config.satellite.machine.interactible {
    environment.systemPackages = [
      pkgs.alsa-utils # alsamixer is very useful for tweaking volume levels!
      pkgs.pulseaudio # I use pact at times...
    ];

    security.rtkit.enable = config.satellite.machine.graphical;
    services.pulseaudio.enable = false;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
      systemWide = !config.satellite.machine.graphical;
    };

    # https://nixos.wiki/wiki/PipeWire
    services.pipewire.wireplumber.extraConfig.bluetoothEnhancements = {
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [
          "hsp_hs"
          "hsp_ag"
          "hfp_hf"
          "hfp_ag"
        ];
      };
    };
  };
}
