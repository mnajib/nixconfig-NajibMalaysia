# profiles/nixos/hosts/keira/fix-tp_smapi-cer.nix

#
# To check that modulesTree.drvPath evaluates cleanly and shows a new tp_smapi derivation hash:
#   nix eval --raw .#nixosConfigurations.keira.config.system.modulesTree.drvPath | xargs nix derivation show | grep tp_smapi
#

{ ... }:
let
  patchTpSmapi = pkg:
    pkg.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        find "$out" -type f -name '*.ko' -exec touch '{}.cer' \;
      '';
    });
in
{
  nixpkgs.overlays = [
    (final: prev: {
      linuxKernel = prev.linuxKernel // {
        packagesFor = kernel:
          (prev.linuxKernel.packagesFor kernel).extend (lfinal: lprev: {
            tp_smapi = patchTpSmapi lprev.tp_smapi;
          });
      };
    })
  ];
}
