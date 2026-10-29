# profiles/nixos/common/registry.nix
#
# Extra registry names, so that `nix shell <name>#<pkg>` uses the
# versions pinned in flake.lock.
# NOTE: `nixpkgs` is NOT listed here. NixOS already registers it
# (from the flake's own source), so we leave that entry alone.
{ inputs, ... }:
{
  nix.registry = {
    nixpkgs-unstable.flake = inputs.nixpkgs-unstable;
    #home-manager.flake     = inputs.home-manager;
    #disko.flake            = inputs.disko;
  };
}

#
# I have not tested this snippet. Test it first with
#   'nh os test .'
# on one host, then check:
#   nix registry list | rg 'system'
#   nix shell nixpkgs-unstable#hello -c hello
#
