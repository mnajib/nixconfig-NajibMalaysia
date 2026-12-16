#
# NOTE:
#   xdpyinfo
#
#
# Ref:
#   https://wiki.haskell.org/Xmonad/Frequently_asked_questions#Multi_head_or_xinerama_troubles
#   https://nixos.wiki/wiki/XMonad
#

{
  pkgs,
  config,
  lib,
  xmonad-contexts,
  ...
}:
{
  imports = [
    #./rofi.nix
  ];

  environment.systemPackages = with pkgs; [
    xorg.libXinerama
    xorg.libX11
    xorg.libXrandr

    scrot

    #
    # Example inside your NixOS/Home-Manager configuration
    #xmonad = xmonad-with-packages.override {
    #  packages = self: [
    #    self.xmonad-contrib
    #    self.network-hostname  # Add your new package here
    #  ];
    #};
    #
    #xmobar
    haskellPackages.xmobar

    #trayer #  'trayer' has been removed as it depended on the deprecated GTK2 engine.
    stalonetray tint2
    volumeicon
    pasystray # pulseaudio system tray

    rofi
    dmenu
    killall
    networkmanagerapplet
    alacritty alacritty-theme
    xlockmore

    #picom       # compositor manager; try to use picom for gromit-mpx (screen annotation) in xmonad (window manager).
    fluxbox     # Need this because I need to use command 'fbsetroot' to set plain black background when using xmonad
    gxmessage   # use it for display keybinding

    wmctrl

    lightdm # To use command 'dm-tool switch-to-greeter' from xmonad
  ];

  services.xserver.windowManager = {
    xmonad = {
      enable = true;
      enableContribAndExtras = true;
      extraPackages = haskellPackages: [
        haskellPackages.xmonad
        haskellPackages.xmonad-extras
        haskellPackages.xmonad-contrib
        haskellPackages.dbus
        haskellPackages.List
        haskellPackages.monad-logger
        haskellPackages.xmobar
        haskellPackages.network
        haskellPackages.network-info
        haskellPackages.hostname

        haskellPackages.GLHUI
      ];
      #config = builtins.readFile ~/.xmonad/xmonad.hs;
      ghcArgs = [
        "-hidir /tmp" # place interface files in /tmp, otherwise ghc tries to write them to the nix store
        "-odir /tmp" # place object files in /tmp, otherwise ghc tries to write them to the nix store
        "-i${xmonad-contexts}" # tell ghc to search in the respective nix store path for the module
      ];
    };
  };

}
