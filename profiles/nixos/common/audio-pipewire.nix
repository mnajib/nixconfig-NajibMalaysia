{ pkgs, config, ... }:
{

  #
  # NOTE:
  #
  # sudo nixos-rebuild switch --flake .#sumayah
  # id | tr ',' '\n' | grep -E 'audio|pipewire'
  # pactl info | head -5
  # sudo systemctl restart pipewire-pulse
  # journalctl -u pipewire-pulse -b --no-pager | tail -n 5
  #

  # Remove sound.enable or turn it off if you had it set previously, it seems to cause conflicts with pipewire
  #sound.enable = false;
  #sound.enable = true;a# no longer has any effect, please remove it

  #hardware.pulseaudio.enable = false;
  services.pulseaudio.enable = false;

  # rtkit is optional but recommended
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;

    systemWide = true;

    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Give the service a writable runtime dir and tell pipewire-pulse to use it
  systemd.services.pipewire-pulse = {
    environment.PULSE_RUNTIME_PATH = "/run/pulse";
    serviceConfig.RuntimeDirectory = "pulse";
  };

  # Tell every libpulse client (Firefox included) where the server is.
  # Works for apps launched from xmonad/Niri, unlike environment.variables
  environment.etc."pulse/client.conf".text = ''
    default-server = unix:/run/pulse/native
  '';

  environment.systemPackages = with pkgs; [
    pulseaudioFull
    pulsemixer
    easyeffects
    pamixer

    alsa-utils
    alsa-ucm-conf
  ];

  networking.firewall = {
    allowedTCPPorts = [ 4656 ];
  };

  # Ensure concurrent users belong to the audio group for hardware device access (/dev/snd/*)
  users.users.najib.extraGroups = [
    "audio" "pipewire"
  ];
  users.users.julia.extraGroups = [
    "audio" "pipewire"
  ];
  users.users.naqib.extraGroups = [
    "audio" "pipewire"
  ];
  users.users.nurnasuha.extraGroups = [
    "audio" "pipewire"
  ];
  users.users.naim.extraGroups = [
    "audio" "pipewire"
  ];

}
