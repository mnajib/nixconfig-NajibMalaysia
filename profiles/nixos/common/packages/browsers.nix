{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Modern browsers
    firefox qutebrowser
    #brave                              # error: brave has been removed from nixpkgs, as there were no committers among its maintainers to unblock security issues
    #google-chrome
    #chromium
    luakit

    # Text browsers
    lynx elinks w3m
  ];
}

