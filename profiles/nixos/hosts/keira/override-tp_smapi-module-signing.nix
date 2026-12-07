# profile/nixos/hosts/keira/override-tp_smapi-module-signing.nix

#
# If you specifically need both Linux 6.18 and tp_smapi (e.g., for battery
# thresholds on a T61/T410) with module signing enabled, override tp_smapi to
# disable module signing on that package or disable CONFIG_MODULE_SIG_ALL in
# your custom kernel structuredExtraConfig:
#

{ lib, ... }:
{
  boot.kernelPatches = [
    {
      name = "disable-module-sig-all";
      patch = null;
      structuredExtraConfig = with lib.kernel; {
        MODULE_SIG_ALL = lib.mkForce no;
      };
    }
  ];
}
