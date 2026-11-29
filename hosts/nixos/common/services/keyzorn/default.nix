{ config, lib, moon, ... }:
{
  imports = [ moon.keyswirl.keyzorn.nixos ];

  config.services.keyzorn = lib.mkIf config.satellite.machine.interactible {
    enable = true;

    devices.laptop = {
      path = "/dev/input/by-path/platform-i8042-serio-0-event-kbd";
      layout = ./layout.kzorn;
    };
  };
}
