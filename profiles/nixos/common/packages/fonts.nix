{
  pkgs,
  config,
  ...
}:
{
  # can also use 'xlsfonts' to see which fonts are available to X.
  # if some fonts appear distorted, e.g. characters are invisible, or not anti-aliases you may need to rebuild the font cache with 'fc-cache --really-force --verbose'.
  # (after rm -vRf ~/.cache/fontconfig)
  #
  # Adding personal fonts to ~/.fonts doesn't work
  # The ~/.fonts directory is being deprecated upstream. It already doesn't work in NixOS.
  # The new preferred location is in $XDG_DATA_HOME/fonts, which for most users will resolve to ~/.local/share/fonts
  # $ ln -s /run/current-system/sw/share/X11/fonts ~/.local/share/fonts
  # $ ln -s ~/.local/share/fonts ~/.fonts
  #
  # Example: Install 'SourceCodePro-Regular':
  #font=$(nix-build --no-out-link '<nixpkgs>' -A source-code-pro)/share/fonts/opentype/SourceCodePro-Regular.otf
  #cp $font ~/.local/share/fonts
  #fc-cache
  # Verify that the font has been installed
  #fc-list -v | grep -i source
  #
  # $ cd /nix/var/nix/profiles/system/sw/share/X11/fonts
  # $ fc-query DejaVuSans.ttf | grep '^\s\+family:' | cut -d'"' -f2
  #
  #
  #==================================================
  # This is working solution as tested on
  # 2022-11-07
  # 2023-04-05
  # 2025-05-04
  # NOTE:
  #   - Must not in zip file, need to extracted
  #   - Can be in subdirectories
  #--------------------------------------------------
  # fc-list -v | grep -i edward
  # ln -s ~/.fonts ~/.local/share/fonts
  #
  # rm -vRf ~/.cache/fontconfig
  # fc-cache --really-force --verbose
  # fc-list -v | grep -i edward
  #==================================================
  #
  #
  fonts = {

    fontconfig.enable = true;
    #
    # System-wide default font(s). Multiple fonts may be listed in case multiple languages must be supported.
    #fontconfig.defaultFonts.serif = [ "DejaVu Serif" ];
    #fontconfig.defaultFonts.emoji = [ "Noto Color Emoji" ];
    #fontconfig.defaultFonts.sansSerif = [ "DejaVu Sans" ];
    #fontconfig.defaultFonts.monospace = [ "DejaVu Sans Mono" ]; # "jetbrains mono"
    #

    fontconfig.defaultFonts = {
      serif = [ "UbuntuMono Nerd Font" ];
      sansSerif = [ "UbuntuMono Nerd Font" ];
      monospace = [
        #"Fira Mono for Powerline (Bold)"
        #"DejaVu Sans Mono"
        #"jetbrains mono"

        "UbuntuMono Nerd Font"
      ];
    };


    #
    #
    # NOTE: Even with system defaults set, most websites load their own web fonts via CSS (@font-face).
    #
    # To force Firefox to use UbuntuMono Nerd Font across every page;
    #
    #   1. Open Firefox and navigate to about:preferences (or press Alt + E then select Settings).
    #   2. Scroll down to Language and Appearance -> Fonts.
    #   3. Click the Advanced... button next to the font selector.
    #   4. Set Fonts for: to Latin (and repeat for Other Writing Systems if needed).
    #   5. Change Proportional, Serif, Sans-serif, and Monospace all to UbuntuMono Nerd Font.
    #   6. Uncheck the box labeled "Allow pages to choose their own fonts, instead of your selections above".
    #   7. Click OK to save.
    #
    # Or, (Optional Home Manager declarative approach): If you manage Firefox via Home Manager (programs.firefox.profiles.<name>.settings),
    # add these preferences instead of changing them in the UI:
    #
    #   # Example path: home/<username>/firefox.nix
    #   {
    #     programs.firefox.profiles.default.settings = {
    #       "browser.display.use_document_fonts" = 0;
    #       "font.default.x-western" = "monospace";
    #       "font.name.monospace.x-western" = "UbuntuMono Nerd Font";
    #       "font.name.sans-serif.x-western" = "UbuntuMono Nerd Font";
    #       "font.name.serif.x-western" = "UbuntuMono Nerd Font";
    #     };
    #   }
    #
    #


    #
    #fontconfig.defaultFonts = {
    #  # --- Prioritize bitmap/monospace fonts ---
    #  monospace = [ "Terminus" "DejaVu Sans Mono" "Liberation Mono" ];  # Fallback chain
    #  sansSerif = [ "DejaVu Sans" "Liberation Sans" ];  # Avoid anti-aliased fonts
    #  serif = [ "DejaVu Serif" "Liberation Serif" ];
    #  #emoji = [];
    #};

    #fontconfig.antialias = false; # Disable anti-aliasing globally
    #fontconfig.hinting = {
    #  enable = true; # Force hinting for sharpness
    #  style = "full"; # Maximum hinting
    #};

    fontDir.enable = true;              # Create a directiry with links to all fonts in /run/current-system/sw/share/X11/fonts

    #enableCoreFonts = true;
    enableGhostscriptFonts = true;
    #fonts = with pkgs; [
    packages = with pkgs; [
      corefonts                         # Microsoft free fonts; Microsoft's TrueType core fonts for the Web
      inconsolata                       # monospaced

      #ubuntu_font_family                # ubuntu fonts
      ubuntu-sans
      ubuntu-sans-mono
      ubuntu-classic               # ubuntu fonts

      unifont                           # some international languages
      cardo                             # Cardo is a large Unicode font specifically designed for the needs of classicists, Biblical scholars, medievalists, and linguists.
      google-fonts
      #tewi-font  # tewi-font has been removed because it was removed from upstream
      #kochi-substitude-naga10
      anonymousPro
      dejavu_fonts
      noto-fonts #font-droid
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      noto-fonts-monochrome-emoji
      noto-fonts-emoji-blob-bin
      noto-fonts-lgc-plus
      terminus_font_ttf
      source-code-pro                   # monospaced font family for user interface and coding environments
      fira-code                         # suitable for coding
      fira-code-symbols
      cascadia-code                     # Monospaced font that includes programming ligatures and is designed to enhance the modern look and feel of the Windows Terminal
      #mplus-outline-fonts
      dina-font
      proggyfonts
      freefont_ttf
      liberation_ttf                    # Liberation Fonts, replacements for Times New Roman, Arial, and Courier New
      liberation-sans-narrow            # Liberation Sans Narrow Font Family is a replacement for Arial Narrow
      powerline-fonts
      terminus_font
      ttf-bitstream-vera # <-- ttf_bitstream_vera has been rename to

      #vistafonts                        # Some TrueType fonts from Microsoft Windows Vista (Calibri, Cambria, Candara, Consolas, Constantia, Corbel)
      vista-fonts                        # Some TrueType fonts from Microsoft Windows Vista (Calibri, Cambria, Candara, Consolas, Constantia, Corbel)

      carlito                           # A sans-serif font, metric-compatible with Microsoft Calibri
      wineWow64Packages.fonts             # Microsoft replacement fonts by the Wine project

      amiri
      scheherazade-new

      national-park-typeface

      #source-han-sans-japanese
      #source-han-sans-korean
      #source-han-sans-simplified-chinese
      #source-han-sans-traditional-chinese
      source-han-sans
      #source-han-sans-vf-ttf
      #source-han-sans-vf-otf

      iosevka

      #nerdfonts
      #(nerdfonts.override { fonts = [ "FiraCode" "DroidSansMono" ] })
      nerd-fonts.hack
      nerd-fonts.fira-code
      nerd-fonts.meslo-lg
      nerd-fonts.sauce-code-pro
      nerd-fonts.terminess-ttf
      nerd-fonts.monoid
      nerd-fonts.noto
      nerd-fonts.iosevka-term
      nerd-fonts._0xproto
      nerd-fonts.jetbrains-mono
      nerd-fonts.ubuntu
      nerd-fonts.ubuntu-mono
      nerd-fonts.ubuntu-sans
      nerd-fonts.symbols-only

      emacs-all-the-icons-fonts

      jetbrains-mono # An opensource typeface made for developers. suitable for coding
      mononoki # A font for programming and code review

      libertine # Font Serif lebih mudah dibaca untuk teks yang panjang dalam buku fizikal.
    ];
  }; # End font = { ... };

}
