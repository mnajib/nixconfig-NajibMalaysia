# profiles/nixos/hosts/laila/configuration.nix
#
# Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
#
# Untuk install:
#   sudo nixos-install \
#     --root /mnt \
#     --flake /home/najib/src/nixconfig-NajibMalaysia#parang
#
# Untuk semak boot entri/order:
#   efibootmgr
# Buang duplicate pada boot entri:
#   sudo efibootmgr --delete-bootnum --bootnum 0002
#

{
  config,
  pkgs,
  lib,
  inputs,
  outputs, # Need for home-manager ?
  ...
}:
let
  commonDir = "../../common";
  hmDir = "../../../home-manager/users";

  hostName = "parang";
  hostId = "cde25408"; # required by zfs. cksum /etc/machine-id | while read c rest; do printf "%x" $c; done
  stateVersion = "25.11";
in
{
  imports =
    let
      fromCommon = name: ./. + "/${toString commonDir}/${name}";
    in
    [
      inputs.disko.nixosModules.disko
      ./disko-config.nix

      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      #./zfs.nix
      ./btrfs.nix

      #inputs.home-manager.nixosModules.home-manager
      #./turn-off-rgb.nix
      #./grafito.nix

      (fromCommon "configuration.DESKTOP_FULL.nix")
      #(fromCommon "configuration.MIN.nix")
      #(fromCommon "locale.nix")
      #(fromCommon "session.nix")

      (fromCommon "console-keyboard-dvorak.nix")
      (fromCommon "keyboard-with-msa.nix")

      #(fromCommon "users-a-wheel.nix")
      (fromCommon "users-naqib-wheel.nix")
      (fromCommon "users-najib.nix")
      (fromCommon "users-julia.nix")
      (fromCommon "users-naim.nix")
      (fromCommon "users-nurnasuha.nix")
      #(fromCommon "users-anak2.nix")

      #(fromCommon "nfs-client-automount.nix")
      (fromCommon "nfs-client.nix")

      #(fromCommon "samba-client.nix")
      (fromCommon "zramSwap.nix")
      (fromCommon "nix-garbage-collector.nix")
      (fromCommon "flatpak.nix")
      (fromCommon "opengl.nix")
      (fromCommon "xdg.nix")
      (fromCommon "window-managers.nix")
      #(fromCommon "desktops-xorg.nix")
      (fromCommon "desktops.nix")
      #(fromCommon "3D.nix")
      (fromCommon "whatsapp.nix")
      (fromCommon "desktops/niri")
      (fromCommon "waktusolat.nix")

      #./winboat.nix # commented because currently wiboat using unsecure electron version package
      ./tox.nix
      ./tailscale.nix
    ];

  # Test if the module is available
  #assertions = [
  #  {
  #    assertion = self ? nixosModules.grafito;
  #    message = "grafito module not found in flake outputs";
  #  }
  #];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";

  # Ini PERLU — disko tidak handle initrd <-- ??? Disko memang handle boot.initrd.luks.devices secara automatik melalui inputs.disko.nixosModules.disko. Jadi, ini tidak perlu.
  #
  #boot.initrd.luks.devices."crypted".device = "/dev/nvme0n1p3";
  #boot.initrd.luks.devices."crypted".device = "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005-part3";
  #boot.initrd.luks.devices."disk-main-luks".device = "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005-part3";
  #
  #boot.initrd.luks.devices."luks-nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005" = {
  #  device = "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005";
  #  allowDiscards = true;
  #};
  #
  boot.initrd.luks.devices."crypted" = {
    # by-id adalah lebih baik daripada by-uuid untuk initrd.
    #device = "/dev/disk/by-uuid/d4149e86-ec60-45d7-8cf9-30de0e3d391e";
    #device = "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005-part3";
    device = lib.mkForce "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA20251120250G076005-part3";
    allowDiscards = true;
  };

  #boot.kernelPackages = pkgs.linuxPackages_latest; # need disable this because marked broken with zfs. # Commented in 2026-08-02 T1140.
  boot.supportedFilesystems = [
    "ext4"
    "btrfs"
    "xfs"
    "vfat"
    "ntfs"
  ];

  # Fix Windows/Linux clock drift
  time.hardwareClockInLocalTime = true;

  networking.hostId = "${hostId}"; # required by zfs
  networking.hostName = "${hostName}"; # Define your hostname.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  programs.nm-applet.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kuala_Lumpur";

  services.zfs.autoSnapshot.enable = lib.mkForce false;
  services.zfs.autoScrub.enable = lib.mkForce false;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = lib.mkForce "ms_MY.UTF-8";
    LC_IDENTIFICATION = lib.mkForce "ms_MY.UTF-8";
    LC_MEASUREMENT = lib.mkForce "ms_MY.UTF-8";
    LC_MONETARY = lib.mkForce "ms_MY.UTF-8";
    LC_NAME = lib.mkForce "ms_MY.UTF-8";
    LC_NUMERIC = lib.mkForce "ms_MY.UTF-8";
    LC_PAPER = lib.mkForce "ms_MY.UTF-8";
    LC_TELEPHONE = lib.mkForce "ms_MY.UTF-8";
    LC_TIME = lib.mkForce "ms_MY.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.xserver.displayManager.lightdm.enable = lib.mkForce false;
  services.xserver.displayManager.sddm.enable = lib.mkForce true;

  services.displayManager.defaultSession = "none+xmonad";

  services.xserver.desktopManager.plasma6.enable = lib.mkForce true;

  #services.flatpak.enable = true;

  # Configure keymap in X11
  #services.xserver.xkb = {
  #  layout = "us";
  #  variant = "dvorak";
  #};

  # Configure console keymap
  console.keyMap = "dvorak";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.xserver.libinput.enable = true;

  #services.hardware.openrgb.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  #users.users.a = {
  #  isNormalUser = true;
  #  description = "a";
  #  extraGroups = [ "networkmanager" "wheel" "kvm" "adbusers" ];
  #  packages = with pkgs; [
  #  #  thunderbird
  #  ];
  #};

  #users.users.najib = {
  #  isNormalUser = true;
  #  description = "najib";
  #  extraGroups = [ "networkmanager" "wheel" "kvm" "adbusers" ];
  #  packages = with pkgs; [
  #  #  thunderbird
  #  ];
  #};

  home-manager =
    let
      userImport = user: import (./. + "/${hmDir}/${user}/${hostName}");
    in
    {
      #extraSpecialArgs = { inherit inputs outputs; };
      users = {
        #root = userImport "root";
        najib = userImport "najib";
        naqib = userImport "naqib";
      };
    };

  nix.settings.trusted-users = [
    "root"
    "najib"
    "naqib"
  ];
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  #nixpkgs.config.allowUnfree = lib.mkForce true;
  #nixpkgs.config.android_sdk.accept_license = lib.mkForce true;
  hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;

  services.fstrim.enable = true;
  services.smartd.enable = true;

  #programs.adb.enable = true;

  # Install firefox.
  #programs.firefox.enable = true;

  programs.steam.enable = true;

  programs.thunar = {
    enable = true;
    plugins = with pkgs.xfce; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    tmux
    neovim
    mosh
    pulseaudioFull
    pulsemixer
    mission-center
    ranger
    gnomeExtensions.vitals
    unzip
    #blender-hip
    unrar
    p7zip
    tldr
    pigz
    #android-studio # android-studio-full
    #kmonad
    discord
    htop
    #flatpak
    gimp
    #freecad
    #steam

    qbittorrent
    #bottles  # Maybe better run bottles from flatpak ???
    #zeroad-unwrapped
    luanti # minetest
    firefox
    brave
    varia
    git

    #input-leap
    #barrier

    #libreoffice
    #popcorntime

    telegram-desktop
    #kchat # kde app
    #hexchat # IRC client # error: 'hexchat' has been removed due to being archived upstream and relying on gtk2.
    #fluffychat # matrix client. Marked as insecure package.
    #deltachat-desktop # email-base IM
    simplex-chat-desktop
    #keet # (unfree) P2P chat
    #mumble

    #openrgb-with-all-plugins

    #inputs.home-manager.packages.${pkgs.system}.default # To install home-manager packages

    #radeontop
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 16216 ];
  networking.firewall.allowedUDPPorts = [ 16216 ];
  # Or disable the firewall altogether.
  #networking.firewall.enable = lib.mkForce false;

  #-----------------------------------------------
  powerManagement.enable = true;
  services.auto-cpufreq.enable = true;
  systemd.services."auto-cpufreq" = {
    after = [
      "display-manager.service"
    ];
  };
  powerManagement.cpuFreqGovernor = "powersave";
  #powerManagement.cpufreq.min =  800000;
  powerManagement.cpufreq.max = 1500000;

  services.power-profiles-daemon.enable = false;

  services.tlp = {
    enable = true;
    settings = {
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;

      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "off";
      DEVICES_TO_DISABLE_ON_STARTUP = "bluetooth wwan";
      DEVICES_TO_ENABLE_ON_STARTUP = "wifi";
    };
  };
  #-----------------------------------------------

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  #system.stateVersion = "24.11"; # Did you read the comment?
  system.stateVersion = "${stateVersion}";

}
