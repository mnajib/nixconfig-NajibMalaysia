#
#
#

{
  pkgs,
  config,
  lib,
  ...
}:
#let
#  thisHost = config.networking.hostname;
#in
{

  environment.systemPackages = with pkgs; [
    #sanoid
  ];

  # Prevent SATA drives from spinning down (fixes LSI SAS3008 wake-up resets)
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="sd[a-z]", ENV{ID_BUS}=="ata", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"
  '';

  services.smartd = {
    enable = true;
    autodetect = true;

    # Configure smartd to skip sleeping drives (-n standby,q)
    #defaults.autodetected = "-n standby,q -a -o on -S on -s (S/../.././02|L/../../6/03)";
    #
    # Applied to all auto-detected drives (DEVICESCAN)
    defaults.autodetected = "-n standby,q -a -d sat -o on -S on -s (S/../.././02|L/../../6/03) -m <nomailer> -M exec /run/current-system/sw/bin/true";

    # Apply to all devices by default, but be more lenient with sda
    #defaults.autodetect = "-a -d sat -o on -S on";
    #defaults.monitored = "-a -d sat -o on -S on";
    #defaults.monitor = "-m <nomailer> -M exec /run/current-system/sw/bin/true"; # disable broadcast messages
    #defaults.monitored = "-a -d sat -o on -S on -m <nomailer> -M exec /run/current-system/sw/bin/true";
    #
    # Applied to explicitly listed devices below
    defaults.monitored = "-n standby,q -a -d sat -o on -S on -m <nomailer> -M exec /run/current-system/sw/bin/true";

    # Disable the 'wall' terminal spam
    #notifications.wall.enable = false;

    devices = [

      {
        #device = "/dev/sda";
        # Explicitly handling the "noisy" drive by ID
        device = "/dev/disk/by-id/ata-ST3500413AS_Z2ALGCNL";

        # We combine the flag into the -m directive
        # Format: -m <address> -M <directive>
        # 'noselftest' is technically a modifier for the -m flag in many versions
        #options = "-a -d sat -n standby -m none,noselftest";
        # Allow smartd to survive when this drive is unplugged/absent
        options = "-n standby,q -a -d sat -d removable -o on -S on -m <nomailer> -M exec /run/current-system/sw/bin/true";
      }

    ];
  };

}
