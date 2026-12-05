{
  config,
  pkgs,
  lib,
  ...
}:

#
# Check the service status
#   sudo systemctl list-units "immich*"
#
# Test if the immich service running
#   curl -I http://127.0.0.1:2283
#
# Open from web browser
#   http://immich.localdomain
#
# Watch logs in real-time
#   journalctl -u immich-server -f
#
# To update/chang ownership to the immich user
#   sudo chown -R immich:immich /MyTank/services/immich-external/monitor
#

let
  # 1. Path Definitions from your sketch
  #
  # High-speed ZFS for Database/Cache
  baseStateDir = "/MyTank/services/immich";
  #
  # The managed library for new uploads
  uploadDir    = "/MyTank/services/immich/photos/upload";
  #
  # The legacy archive (External Library)
  #monitorDir   = "/mnt/data/nfs/share/DATA/11 Else/MediaArchive";
  #
  # External storage path (OUTSIDE the baseStateDir)
  externalRoot = "/MyTank/services/immich-external";
  monitorPath  = "${externalRoot}/monitor";
  #
  # NFS source
  nfsSource    = "/mnt/data/nfs/share/DATA/11 Else/MediaArchive";

  immichUser = "immich";
  immichGroup = "immich";
  #immichUid = 999;
  #immichGid = 999;

  # Database
  #
  # Because your Immich service is running as the Linux user
  # immich, it can log into the PostgreSQL database named
  # immich without needing a password because the names match.
  #   sudo -u immich psql -d immich
  #
  #dbHost = "";
  #dbPort = "";
  #dbName = "";
  #dbUser = "";
  #dbPass = "";

  # immich service host/domain name
  domain = "immich.localdomain";
  # immich web interface URL
  externalUrl = "http://${domain}";

  immichPort = 2283;

in {
  # 2. Filesystem Persistence
  # Ensure the bind mount for the legacy archive is defined
  #fileSystems."/MyTank/services/immich/photos/monitor" = {
  #fileSystems."${baseStateDir}/photos/monitor" = {
  fileSystems."${monitorPath}" = {
    device = nfsSource; #monitorDir;
    fsType = "none";
    options = [
      "bind"
      "rw" #"ro" # 'ro' for safety as an external library
    ];
  };

  # 3. Directory Initialization
  # Creates the directory skeleton before the service starts
  # Ensures ZFS paths exist with corroct ownership
  systemd.tmpfiles.rules = [
    "d ${baseStateDir} 0750 ${immichUser} ${immichGroup} -"
    "d ${uploadDir} 0750 ${immichUser} ${immichGroup} -"
    #"d ${baseStateDir}/photos/monitor 0750 ${immichUser} ${immichGroup} -"
    "d ${externalRoot} 0750 ${immichUser} ${immichGroup} -"
    "d ${monitorPath} 0750 ${immichUser} ${immichGroup} -"
  ];

  # Grant the systemd service write access to your ZFS paths
  systemd.services.immich-server.serviceConfig.ReadWritePaths = [
    baseStateDir
    externalRoot #"/MyTank/services/immich-external"
  ];

  systemd.services.immich-microservices.serviceConfig.ReadWritePaths = [
    baseStateDir
    externalRoot
  ];

  systemd.services.immich-machine-learning.serviceConfig = {
    # Directs the ML library to a writable cache location
    #Environment = "MPLCONFIGDIR=/var/cache/immich-ml";
    Environment = "MPLCONFIGDIR=/var/cache/immich/matplotlib";
    # Ensures the directory is created automatically
    #CacheDirectory = "immich-ml";
  };

  # 4. Immich Service Configuration
  services.immich = {
    enable = true;

    #package = pkgs.immich;
    package = pkgs.unstable.immich;

    #host = "0.0.0.0"; # Accessibility for family devices
    host = "127.0.0.1"; # Listen locally since Nginx is the public face
    #port = 2283;
    port = immichPort;
    openFirewall = true;

    # Core data location mapped to your ZFS state dataset
    mediaLocation = baseStateDir;

    # Built-in DB management
    database.enable = true;

    # AI/Machine Learning components
    machine-learning = {
      enable = true;
      environment = {
        OCL_ICD_VENDORS = "/var/empty";
      };
    };

    settings = {
      server = {
        #externalDomain = "http://immich.localdomain";
        externalDomain = externalUrl;
      };
    };

  };

  services.nginx.virtualHosts."immich.localdomain" = {
  #services.nginx.virtualHosts."${domain}" = {
    addSSL = false; # Set to true if set up Let's Encrypt later
    locations."/" = {
      #proxyPass = "http://127.0.0.1:2283";
      proxyPass = "http://127.0.0.1:${toString immichPort}";
      proxyWebsockets = true; # Critical for real-time updates

      #proxyPass = "http://unix:/run/immich/immich.sock";

      # Recommended for large photo uploads
      extraConfig = ''
        client_max_body_size 50000M;
        proxy_read_timeout 600s;
        proxy_send_timeout 600s;
        send_timeout 600s;
      '';
    };
  };

  # 5. Infrastructure Integration
  networking.firewall.allowedTCPPorts = [
    #2283 # Not needed because immich now serve behind nginx
    80  # HTTP (Nginx handles the redirect)
    443 # HTTPS (Nginx handles the secure interface)
  ];

  environment.systemPackages = [ pkgs.immich-cli ];

  # Grant service access to your user-owned files on NFS
  users.users.immich.extraGroups = [
    "users"
  ];
  users.users.najib.extraGroups = [
    "immich"
  ];

}
