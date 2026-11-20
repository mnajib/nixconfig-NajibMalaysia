{ pkgs, lib, ... }:

{
  # 1. Enable the X11 windowing system core
  services.xserver.enable = true;
  services.xserver.displayManager.startx.enable = true;

  # 2. Ensure no default display manager (like sddm or lightdm)
  # automatically claims a TTY if you want pure manual startx control,
  # OR rely on your multi-instance sddm/ly setup on tty2-tty7.
  #services.displayManager.enable = lib.mkForce false;

  # 3. Add XQuartz/xinit and essential client utilities if not already present
  environment.systemPackages = with pkgs; [
    xinit
    xauth
    xterm # recommended so startx has a fallback terminal to spawn
  ];
}
