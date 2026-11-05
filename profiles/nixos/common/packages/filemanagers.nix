{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    xfe
    pcmanfm
    worker
    enlightenment.ephoto
    #gtkimageview # 'gtkimageview' has been removed, as it depended on GTK 2.
    gthumb
    eog
    mc
    fff
    nnn
    clifm
    sfm
    clex
    ranger
    deer
    joshuto
    lf
    vifm-full vimPlugins.vifm-vim
    trash-cli
    sxiv
    feh

    #clipgrab           # use/require qtwebengine

    koreader
    #alexandria         # marked as broken

    foliate
    #bookworm           # marked as broken
    #koodo-reader       # error: Refusing to evaluate package 'electron-41.10.7' in /nix/store/qgasap7240pgchvqsm7wy3cywn96p1zj-source/pkgs/development/tools/electron/binary/generic.nix:50 because it is marked as insecure
    hakuneko
  ];
}

