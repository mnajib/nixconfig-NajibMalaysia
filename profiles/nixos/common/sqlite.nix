# profiles/nixos/common/sqlite.nix

{ pkgs, config, ... }:
{

  #imports = [
  #  ./unixodbc.nix
  #];

  environment.systemPackages = with pkgs; [
    sqlite
    sqlite-utils

    sqlite-jdbc

    sqlitebrowser
    sqlitestudio
    sqlite-web

    sqlite-analyzer

    sqitchSqlite
  ];

}
