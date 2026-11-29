{ pkgs, config, ... }:
{
  imports = [
    ./steam.nix
    ./proton-GE.nix
  ];

  environment.systemPackages = with pkgs; [

    heroic # games launcher, maybe similar to lutris? steam?

    # Maybe better run bottles from flatpak ???
    #bottles # easily run Windows software on Linux.

  ];
}
