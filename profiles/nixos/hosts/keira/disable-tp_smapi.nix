# profile/nixos/hosts/keira/disable-tp_smapi.nix)

#
# NOTE:
#
#   'keira' is your ThinkPad T61 or T410, tp_smapi is still needed for battery charge thresholds—use Option 2 or 3 instead.
#

{ ... }:
{
  # Remove tp_smapi if explicitly added:
  # boot.extraModulePackages = with config.boot.kernelPackages; [ tp_smapi ];

  # Or explicitly ensure it is disabled if pulled in by a shared ThinkPad profile:
  hardware.trackpoint.enable = true; # uses in-tree psmouse/thinkpad_acpi
}
