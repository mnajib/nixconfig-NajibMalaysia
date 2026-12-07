# profiles/nixos/hosts/keira/pin-to-LTS-kernel.nix

{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_6_12;
}
