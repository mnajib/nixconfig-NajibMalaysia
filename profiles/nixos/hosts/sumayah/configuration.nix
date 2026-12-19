# profiles/nixos/hosts/sumayah/configuration.nix
#
# Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config, pkgs,
  lib,
  inputs, outputs, # Need for home-manager ?
  ...
}:
let
  commonDir = "../../common";
  hmDir = "../../../home-manager/users";
  hostName = "sumayah";
  stateVersion = "24.11";
in
{
  imports = let
    fromCommon = name: ./. + "/${toString commonDir}/${name}";
  in [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./zfs.nix

    ./mariadb-service.nix

    #inputs.home-manager.nixosModules.home-manager # This in now handled by mkNixos in flake.nix

    #./Minecraft/minecraft.nix
    #inputs.mc-project.nixosModules.minecraft-server # Inject the server configuration directly

    ./turn-off-rgb.nix
    #./grafito.nix

    #./keyboard-QMK-VIA.nix
    (fromCommon "keyboard-QMK-VIA.nix")

    (fromCommon "configuration.DESKTOP_FULL.nix")
    #(fromCommon "configuration.MIN.nix")
    #(fromCommon "locale.nix")
    #(fromCommon "session.nix")
    (fromCommon "audio-pipewire.nix")

    #./text-based-login-manager.nix
    #./greetd-regreet-login-manager.nix
    #./sddm-login-manager.nix
    #./startx.nix

    (fromCommon "console-keyboard-dvorak.nix")
    (fromCommon "keyboard-with-msa.nix")

    #(fromCommon "users-a-wheel.nix")
    (fromCommon "users-naqib-wheel.nix")
    (fromCommon "users-najib.nix")
    (fromCommon "users-julia.nix")
    (fromCommon "users-naim.nix")
    (fromCommon "users-nurnasuha.nix")
    #(fromCommon "users-anak2.nix")

    (fromCommon "nfs-client-automount.nix")
    #(fromCommon "samba-client.nix")
    (fromCommon "zramSwap.nix")
    (fromCommon "nix-garbage-collector.nix")
    (fromCommon "flatpak.nix")
    (fromCommon "opengl.nix")
    (fromCommon "xdg.nix")
    (fromCommon "window-managers.nix")
    (fromCommon "desktops-xorg.nix")
    #(fromCommon "desktops/niri")
    (fromCommon "waktusolat.nix")
    (fromCommon "deskflow.nix")
    (fromCommon "3D.nix")
    (fromCommon "whatsapp.nix")
    (fromCommon "kodi.nix")
  ];

  # Test if the module is available
  #assertions = [
  #  {
  #    assertion = self ? nixosModules.grafito;
  #    message = "grafito module not found in flake outputs";
  #  }
  #];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  #boot.kernelPackages = pkgs.linuxPackages_latest; # disable this because marked broken with zfs
  boot.supportedFilesystems =        [ "ext4" "btrfs" "xfs" "vfat" "ntfs" ];

  networking.hostId = "f6c93a24"; # required by zfs
  #networking.hostName = "sumayah"; #"nixos"; # Define your hostname.
  networking.hostName = "${hostName}"; #"nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  programs.nm-applet.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kuala_Lumpur";

  services.zfs.autoSnapshot.enable = lib.mkForce false;
  services.zfs.autoScrub.enable = lib.mkForce false;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings =  {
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

  services.displayManager.defaultSession = "none+xmonad";

  # ly is an ncurses-like lightweight TUI display manager with a classic matrix/analog appearance and built-in desktop environment selector.
  #services.displayManager.ly = {
  #  enable = true;
  #  settings = {
  #    animation = "doom"; # optional visual flare: "doom", "fire", or "matrix"
  #    clear_password = true;
  #  };
  #};

  #services.xserver.displayManager.gdm.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  #services.xserver.desktopManager.gnome.enable = true;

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
  # services.xserver.libinput.enable = true;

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

  #home-manager = let
  #  userImport = user: import ( ./. + "/${hmDir}/${user}/${hostName}" );
  #in
  #{
  #  #extraSpecialArgs = { inherit inputs outputs; };
  #  users = {
  #    #root = import (./. + "/${hmDir}/root/${hostName}");
  #    #najib = import (./. + "/${hmDir}/najib/${hostName}");
  #    #root = userImport "root";
  #    najib = userImport "najib";
  #    naqib = userImport "naqib";
  #  };
  #};

  nix.settings.trusted-users = [ "root" "najib" "naqib" ];
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  #nixpkgs.config.allowUnfree = lib.mkForce true;
  #nixpkgs.config.android_sdk.accept_license = lib.mkForce true;
  hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;

  services.fstrim.enable = true;
  services.smartd.enable = true;

  #programs.adb.enable = true; # Commented on 2026-07-24 as its no longer has any effect. Just install pkgs.android-tools.

  # Install firefox.
  #programs.firefox.enable = true;

  #programs.steam.enable = true;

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
    #vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    tmux
    #neovim
    mosh
    pulseaudioFull
    pulsemixer
    easyeffects
    mission-center
    ranger
    gnomeExtensions.vitals
    unzip

    #blender-hip # error: blender-hip has been removed in favor of setting `config.rocmSupport = true` or using `pkgsRocm.blender`
    blender

    unrar
    p7zip
    tldr
    pigz
    android-studio # android-studio-full
    kmonad
    discord
    htop
    #flatpak
    gimp
    freecad
    steam

    #(prismlauncher.override {
    #  jdks = [ jdk25 jdk21 jdk17 jdk8 ]; # Include jdk25 and other versions you need
    #})

    qbittorrent
    bottles
    #zeroad-unwrapped
    pkgs.unstable.luanti # luanti #minetest

    firefox
    #brave                              # error: brave has been removed from nixpkgs, as there were no committers among its maintainers to unblock security issues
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
    mumble

    #openrgb-with-all-plugins

    #inputs.home-manager.packages.${pkgs.system}.default # To install home-manager packages. # This is now handled by mkNixos in flake.nix

    #inputs.my-nvim.packages.${pkgs.system}.default # Lets have it handle by home-manager

    radeontop
    amdgpu_top
  ];

  #services.minecraft-server.enable = true;
  #services.minecraft-server.eula = true;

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

  networking.firewall = {
    enable = lib.mkForce true; #false;
    allowedTCPPorts = [
      16216
      27015 27036
    ];
    allowedUDPPorts = [
      27015
      27103
    ];
    allowedUDPPortRanges = [
      { from = 8766; to = 8767; }
      { from = 16261; to = 16262; }
      { from = 27032; to = 27036; }
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  #system.stateVersion = "24.11"; # Did you read the comment?
  system.stateVersion = "${stateVersion}";

}
