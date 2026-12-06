
# profiles/home-manager/users/naim/default.nix
#
# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)

{ inputs, outputs, lib, config, pkgs, ... }:
let
  username = "naim";
  name = "Muhammad Na'im";
  fullname = "Muhammad Na'im Bin Muhammad Najib";
  email = "muhammadnaimbinmohdnajib@gmail.com";
  commonDir = "../../common";
in
{
  # You can import other home-manager modules here
  imports = let
    fromCommon = name: ./. + "/${toString commonDir}/${name}";
  in [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # outputs.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    #../neovim

    (fromCommon "common-configs.nix")
    #(fromCommon "common-packages.nix")

    #../roblox.nix
    #../wesnoth.nix
    #./system-benchmark.nix
    #./minecraft.nix
    #(fromCommon "youtube.nix")
    #(fromCommon "time-management.nix")
    (fromCommon "repo-bootstrap.nix")
    (fromCommon "niri-desktop")
    (fromCommon "git.nix")
    #(fromCommon "alacritty.nix")
  ]
  #++ (builtins.attrValues outputs.homeManagerModules)
  ;

  /*nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      outputs.overlays.modifications
      outputs.overlays.additions

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
      # Workaround for https://github.com/nix-community/home-manager/issues/2942
      allowUnfreePredicate = (_: true);
    };
  };*/

  # TODO: Set your username
  home = {
    username = "${username}";
    homeDirectory = "/home/${username}";
  };

   programs.repo-bootstrap.enable = true;
   programs.repo-bootstrap.basePath = "~/src";

  # Add stuff for your user as you see fit:
  home.packages = with pkgs; [
    #posterazor
    #remmina
    #wpsoffice
    #libreoffice
    clamav
    #audacity
    #shotcut
    #calligra        # calligra marked unsecure because using qtwebkit
    #openshot-qt
    #kmymoney
    #shotwell
    #steam
    almanah
    #file-roller
    heimer
    #jrnl
    #kodi
    #python3.8-notebook
    #qtox
    #retroarch
    tig
    treesheets
    unrar
    vue
    vym
    xarchiver
    #xmind-8-update8
    xournalpp
    #evince
    gnome-clocks
    smlnj
    #waydroid
    #kmymoney
    #anbox
    #pmbootstrap
    #xwayland
    #tribler
    webtorrent_desktop
    duf
    gdmap
    ncdu
    gdu

    baobab
    dutree
    btdu
    dfc
    duc
    dua
    epr
    #xpra
    bootiso
    virt-manager

    #blender
    #gimp
    #inkscape
    #libreoffice

    #firefox
    #chromium
    #ungoogled-chromium
    #palemoon-bin
    #qutebrowser
    #netsurf.browser
    #midori
    #epiphany
    #ephemeral
    #eolie #
    #surf
    #dillo-plus #dillo
    #brave
    #opera
    #google-chrome

    ranger
    #nnn
    nano
    #neovim
    #emacs

    #zeroad
    #luanti #minetest
    #hedgewars
    #openttd

    fluxbox                             # need fbsetroot to set desktop background color
    kdePackages.ktouch
    superfile
    inputs.my-nvim.packages.${pkgs.system}.default
    inputs.my-emacs.packages.${pkgs.system}.default
    nerd-fonts.symbols-only
    nerd-fonts.jetbrains-mono
    emacs-all-the-icons-fonts
  ];

  fonts.fontconfig.enable = true;

  # Enable home-manager and git
  programs.home-manager.enable = true;

  # programs.neovim.enable = true;

  programs.git = {
    enable = true;
    #userName = "${name}";
    #userEmail = "${email}";
    settings = {
      user.name = "${name}";
      user.email = "${email}";
    };
  };

  programs.fzf.enable = true;
  programs.command-not-found.enable = false; #true;
  programs.htop.enable = true;
  programs.info.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  #home.stateVersion = "22.11";
  #home.stateVersion = "24.05";
  # I separate this to user@host specific;
  #   nixconfig-NajibMalaysia/home-manager/julia-keira.nix
  #   nixconfig-NajibMalaysia/home-manager/julia-manggis.nix
  #   nixconfig-NajibMalaysia/home-manager/julia-taufiq.nix
}
