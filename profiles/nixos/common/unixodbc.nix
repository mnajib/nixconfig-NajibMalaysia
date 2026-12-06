# profiles/nixos/common/unixodbc.nix

{ pkgs, ... }:
{
  environment.unixODBCDrivers = with pkgs.unixodbcDrivers; [
    sqlite
    psql
    mariadb
    #mysql
    msodbcsql18
    #msodbcsql17
    #redshift
  ];

  environment.systemPackages = with pkgs; [
    unixodbc
  ];
}
