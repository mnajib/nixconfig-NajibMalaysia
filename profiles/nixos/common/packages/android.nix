{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Android tools
    android-tools
    #adbfs-rootless # error: 'adbfs-rootless' has been removed, as it depends on fuse2
    android-file-transfer
    #adb-sync # error: 'adb-sync' has been removed. Use 'better-adb-sync' instead.
    better-adb-sync

    # Boot/image tools
    abootimg imgpatchtools apktool cargo-apk
    android-backup-extractor
  ];
}

