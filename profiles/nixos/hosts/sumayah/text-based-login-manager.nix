{ config, pkgs, ... }:

let
  # Create xmonad-session.sh as a managed package derivation in the Nix store
  xmonadSession = pkgs.writeShellScriptBin "xmonad-session.sh" ''
    # Export or initialize any required paths/environment variables here if needed
    export PATH=$PATH:${pkgs.haskellPackages.xmonad}/bin

    # Execute xmonad via xinit
    exec ${pkgs.xorg.xinit}/bin/xinit ${pkgs.haskellPackages.xmonad}/bin/xmonad -- :0
  '';
in
{

  # Enable X11 and XMonad
  services.xserver = {
    enable = true;
    windowManager.xmonad = {
      enable = true;
      enableContribAndExtras = true;
    };
  };

  # Enable greetd daemon
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        #command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd startx";
        #command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd sway";
        #command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd niri";
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd ${config.services.displayManager.sessionData.desktops}/share/xsessions/xmonad.desktop";
        #command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd /path/to/xmonad-session.sh";

        user = "greeter";
      };
    };
  };

  # Optional: Clean up console boot output before tuigreet displays
  boot.kernelParams = [ "quiet" ];
}
