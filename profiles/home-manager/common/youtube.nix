{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    #--------------------------------------------------------------------------
    # GUI Player (or with ability to launch player; browser and player and mybe downloader)
    #--------------------------------------------------------------------------
    #smtube # insecure because using unmaintained qtwebkit
    #minitube # watch youtube with tv-like experience
    #unstable.freetube #freetube # the private youtube client
    headset
    invidious
    #gtk-pipe-viewer
    #ytmdesktop # desktop player for youtube music
    #tartube # the easy way to watch and download videos from youtube, twitch, odysee, etc. # disabled because tartube use youtube-dl that is insecure

    #--------------------------------------------------------------------------
    # CLI / TUI Player (or with ability to launch player)
    #--------------------------------------------------------------------------
    youtube-tui
    #pipe-viewer # conflic with gtk-pipe-viewer
    #ytfzf # fuzzy search find and watch youtube videos from terminal # used rusty, but rusty build failed

    #--------------------------------------------------------------------------
    # GUI Downloader (without ability to launch player)
    #--------------------------------------------------------------------------
    ytarchive
    # clipgrab # use unsecure outdated qtwebengine
    #media-downloader
    #youtube-music   # depend on old electron?

    #--------------------------------------------------------------------------
    # TUI Downloader (without ability to launch player)
    #--------------------------------------------------------------------------
    #tartube-yt-dlp # conflic with tartube
    #youtube-dl # insecure packages
    #youtude-dl-light
    #yt-dlp # depend on 'rusty', but rusty package build failed
    ytmdl

    #--------------------------------------------------------------------------
    # Else
    #--------------------------------------------------------------------------
    #ytcast
    #video2midi
    #mpv # media player needed by youtube-tui
    smplayer # media player needed by smtube

    #ueberzug # alternative for w3mimgdisplay; optional for ytfzf
    ueberzugpp # drop in replacement for ueberzug
    #imv # a command line image viewer
  ];
}
