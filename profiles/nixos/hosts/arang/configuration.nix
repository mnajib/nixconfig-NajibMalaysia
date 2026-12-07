# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

#
#
# nix.settings.trusted-users = [ "root" "a" ];
# sudo nixos-rebuild boot --flake .#arang --target-host a@192.168.0.116 --sudo --ask-sudo-password
#

{
  config, pkgs,
  lib,
  inputs, outputs, # for home-manager
  ...
}:
let
  commonDir = "../../common";
  hmDir = "../../../home-manager/users";
  stateVersion = "26.05";
in
{

  nix = {
    settings = {
      trusted-users = [
        "root" "najib"
        "a"
      ];
    };
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };

  imports = let
    fromCommon = name: ./. + "/${toString commonDir}/${name}";
  in [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    #inputs.home-manager.nixosModules.home-manager
    #(fromCommon "deskflow.nix")

    #./tablet-gnome.nix
    #./tablet-plasma.nix
    (fromCommon "tablet-gnome.nix")
    (fromCommon "nfs-client.nix")

    ./syncthing.nix
    ./waydroid.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Disable TPM
  boot.initrd.systemd.tpm2.enable = false;
  systemd.tpm2.enable = false;

  networking.hostName = "arang"; #bawang"; #"nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kuala_Lumpur";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ms_MY.UTF-8";
    LC_IDENTIFICATION = "ms_MY.UTF-8";
    LC_MEASUREMENT = "ms_MY.UTF-8";
    LC_MONETARY = "ms_MY.UTF-8";
    LC_NAME = "ms_MY.UTF-8";
    LC_NUMERIC = "ms_MY.UTF-8";
    LC_PAPER = "ms_MY.UTF-8";
    LC_TELEPHONE = "ms_MY.UTF-8";
    LC_TIME = "ms_MY.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  services.displayManager = {
    enable = true;

    gdm = {
      enable = true;
      #wayland = true;
    };
    #sddm.enable = true;
  };

  services.desktopManager = {
    gnome.enable = true;
    #plasma6.enable = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "dvorak"; #"";
  };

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

  users.extraGroups = {
    najib.gid = 1002; #1001;
    julia.gid = 1003;
    naqib.gid = 1004;
    nurnasuha.gid = 1005;
    naim.gid = 1006;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.a = {
    isNormalUser = true;
    description = "a";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  users.users.najib = {
    isNormalUser = true;
    description = "Muhammad Najib Bin Ibrahim";
    uid = 1001;
    home = "/home/najib";
    createHome = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "cdrom"
      "adbusers"
      "vboxusers"
      "scanner"
      "lp"
      "systemd-journal"
      "najib" "julia" "naqib" "nurnasuha" "naim"
      "input"
      "bluetooth"
      "dialout"
      "kvm"
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  #nixpkgs.config.allowUnfree = true;
  #
  #   error:
  # Failed assertions:
  #  - Your system configures nixpkgs with an externally created instance.
  #  `nixpkgs.config` options should be passed when creating the instance instead.
  #
  #  Current value:
  #    {
  #      allowUnfree = true;
  #    }
  #

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #  wget
    git
    tmux
    ripgrep-all
    dig

    arandr
    ksnip

    zigfetch
    fastfetch
    honeyfetch

    neovim
    vim
    nano
    emacs
    gedit
    kdePackages.kate
    geany

    devenv
    direnv
    htop

    md2pdf

    mcomix
    mangayomi
    mangareader
    #hakuneko # error: Refusing to evaluate package 'hakuneko-6.1.7'  because it is marked as insecure, it uses Electron 6.1.7 which was EOL.
    komikku
    #ahoviewer # 'ahoviewer' has been removed as it was unmaintained upstream and the packaged version depended on the deprecated gtk2 via gtkmm2
    qcomicbook

    hygg
    evince
    kdePackages.okular
    sioyek
    #bookworm
    mupdf
    calibre
    xournalpp
    telegram-desktop
    joplin-desktop
    #joplin-cli
    #thunderbird

    nnn ranger

    nh
    #nina

    # Try to fix mouse cursor icon problem on Gnome desktop
    adwaita-icon-theme
    xcursor-themes
  ];

  programs.thunderbird.enable = true;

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
  programs.mosh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    24800 # for deskflow
  ];
  networking.firewall.allowedUDPPorts = [
    24800 # for deskflow
  ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "${stateVersion}"; #"25.11"; # Did you read the comment?

}
