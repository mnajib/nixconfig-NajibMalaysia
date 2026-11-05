{ pkgs, ... }:

{
  # 1. Enable SDDM with Wayland backend
  services.displayManager.sddm = {
    enable = true;
    #enableQt5Integration = true;
    wayland.enable = true;

    # Select a modern theme
    theme = "Sugar-Candy";

    # Enable Qt Virtual Keyboard for touchscreens
    settings = {

      General = {
        InputMethod = "qtvirtualkeyboard";
      };

      #Theme = {
      #  # Force high-DPI screen scaling for touchscreen buttons
      #  EnableAvatars = true;
      #  CursorTheme = "Adwaita";
      #};

      #X11 = {
      #  # Ensure correct DPI scaling across all monitors
      #  EnableHiDPI = true;
      #};

    };
  };

  # 2. Add required theme packages to system profile
  environment.systemPackages = [

    # Ensure virtual keyboard packages are present
    pkgs.libsForQt5.qtvirtualkeyboard

    # Custom SDDM themes package derivation
    #(pkgs.sddm-sugar-candy.override {
    #  # Optional: Override background or config settings here
    #})

    #pkgs.sddm-sugar-candy-nix
    pkgs.sddm-sugar-dark
    pkgs.sddm-astronaut
    pkgs.sddm-chili-theme

  ];
}
