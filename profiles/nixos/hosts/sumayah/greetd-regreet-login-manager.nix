{ config, pkgs, ... }:

let
  # Wrapper script to spawn virtual keyboard alongside ReGreet
  touchGreeter = pkgs.writeShellScriptBin "touch-greeter" ''
    # Launch wvkbd in background on Wayland layer shell
    ${pkgs.wvkbd}/bin/wvkbd-mobintl -L 200 --hidden &
    exec ${pkgs.greetd.regreet}/bin/regreet
  '';
in
{
  # 1. Configure System Keyboard Layouts (US and US Dvorak)
  #services.xserver.xkb = {
  #  layout = "us,us";
  #  variant = ",dvorak";
  #  options = "grp:alt_shift_toggle"; # Press Alt+Shift to toggle layout
  #};

  # 2. Enable Window Managers & Wayland Compositors
  services.xserver = {
    enable = true;
    #windowManager.xmonad = {
    #  enable = true;
    #  enableContribAndExtras = true;
    #};
  };

  programs.sway.enable = true; # Example Wayland compositor

  # 3. Configure greetd with ReGreet (GTK Greeter)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        #command = "${pkgs.greetd.regreet}/bin/regreet";

        # Run inside cage (minimal Wayland compositor)
        command = "${pkgs.cage}/bin/cage -s -- ${touchGreeter}/bin/touch-greeter";

        user = "greeter";
      };
    };
  };

  # 4. Customize ReGreet Appearance & Behavior
  programs.regreet = {
    enable = true;
    settings = {
      background = {
        path = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
        fit = "Contain";
      };
      GTK = {
        application_prefer_dark_theme = true;
      };
    };
  };

  # Ensure session files are discovered by ReGreet
  services.displayManager.sessionData.desktops = [
    "${config.services.displayManager.sessionPackages}"
  ];
}
