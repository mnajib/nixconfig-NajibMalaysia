{ pkgs, ... }:

{
  # 1. Enable SDDM
  services.displayManager.sddm = {
    enable = true;

    # Wayland greeter. Set to false to fall back to the X11 greeter,
    # where the cursor almost always works (quick test for the pointer problem).
    #wayland.enable = true;
    wayland.enable = false;

    theme = "sddm-astronaut-theme";
    #theme = "chili";                # safe fallback, no multimedia needed
    #theme = "sugar-dark";           # Qt5 theme, may not load on Qt6 SDDM
    #theme = "sddm-sugar-dark";           # Qt5 theme, may not load on Qt6 SDDM
    #theme = "sugar-canvas";           # Qt5 theme, may not load on Qt6 SDDM
    #theme = "breeze";               # KDE theme, no QtMultimedia, has layout button
    #theme = "pixie-sddm";
    #theme = "sddm-slice";
    #theme = "where-is-my-sddm-theme";

    # Qt modules the GREETER can see (QML import path).
    # systemPackages alone is NOT enough for the greeter.
    extraPackages = with pkgs.kdePackages; [
      qtmultimedia
      qtsvg
      #qtvirtualkeyboard
      breeze              # cursor theme visible to the greeter too
      plasma-workspace    # provides the "breeze" SDDM theme
    ];

    settings = {

      General = {
        #InputMethod = "qtvirtualkeyboard";

        # Environment for the Wayland greeter (comma separated).
        #  XCURSOR_PATH        -> where to find cursor themes on NixOS (the key fix)
        #  XCURSOR_THEME/SIZE  -> which theme and size
        #  KWIN_FORCE_SW_CURSOR-> draw cursor in software (avoids hardware-cursor bugs)
        GreeterEnvironment = builtins.concatStringsSep "," [
          "XCURSOR_PATH=/run/current-system/sw/share/icons"
          #"XCURSOR_THEME=breeze_cursors"
          "XCURSOR_THEME=Adwaita"
          "XCURSOR_SIZE=24"
          #"KWIN_FORCE_SW_CURSOR=1"
        ];
      };

      Theme = {
        #CursorTheme = "breeze_cursors";
        CursorTheme = "Adwaita";
        CursorSize = 24;
        #EnableAvatars = true;
      };

      #X11 = {
      #  EnableHiDPI = true;
      #};

      #Users = {
      #  # Ensures layout is respected
      #  MaximumUid = 65000;
      #  MinimumUid = 1000;
      #};

    };
  };


  #--------------------------------------------------------

  # 1. Ensure standard getty runs ONLY on tty1
  # (Disabling autologin or default services on other TTYs if enabled elsewhere)
  #services.getty.helpLine = "";

  #systemd.services."ly@tty2".enable = true;
  #systemd.services."ly@tty3".enable = true;
  #systemd.services."ly@tty4".enable = true;
  # For additional SDDM instances on tty6 and tty7, you configure sddm instances via systemd:
  #systemd.services."sddm@tty5".enable = true;
  #systemd.services."sddm@tty6".enable = true;
  #systemd.services."sddm@tty7".enable = true;

  #--------------------------------------------------------


  # 2. Packages
  environment.systemPackages = [

    # Qt6 virtual keyboard (matches modern SDDM)
    #pkgs.kdePackages.qtvirtualkeyboard
    #pkgs.libsForQt5.qtvirtualkeyboard # Qt5, old

    # Provides the "breeze_cursors" theme used above
    pkgs.kdePackages.breeze

    # SDDM themes
    pkgs.sddm-astronaut
    #(pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; })
    pkgs.sddm-chili-theme
    pkgs.sddm-sugar-dark
    #pkgs.sddm-sugar-candy-nix
    pkgs.where-is-my-sddm-theme

    pkgs.xinit
    pkgs.xauth
    pkgs.xterm

  ];
}
