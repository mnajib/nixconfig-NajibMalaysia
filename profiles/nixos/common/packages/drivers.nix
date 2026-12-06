# profiles/nixos/common/packages/drivers.nix

{ pkgs, ... }:
{

  #imports = [
  #  ../unixodbc.nix
  #];

  environment.systemPackages = with pkgs; [
    firmware-updater
    firmware-manager
    fwts
    gnome-firmware
    linux-firmware
    fwup
    fwupd
    fwupd-efi

    mesa-demos #glxinfo
  ];
}

