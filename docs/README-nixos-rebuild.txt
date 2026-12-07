sudo nixos-rebuild boot --flake . --builders "ssh-ng://najib@sumayah" --max-jobs 0
sudo nixos-rebuild boot --flake . --build-host najib@nyxora --sudo --ask-sudo-password

sudo nixos-rebuild switch --flake .#bawang --target-host najib@bawang --sudo --ask-sudo-password
nh os switch . -H bawang --target-host najib@bawang
nh os boot . -H khawlah --target-host najib@khawlah
nh os test . -H khawlah --target-host najib@khawlah

#
# NOTE:
#
#  Flake from non-flake, need to do
#
#  #ssh a@192.168.0.195
#  #echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf
#
#  a@192.168.0.195> nvim /etc/nixos/configuration.nix
#     nix = {
#       extraOptions = ''
#         experimental-features = nix-command flakes
#       '';
#     };
#  a@192.168.0.195> sudo nixos-rebuild switch
#
nh os build . -H sakinah --target-host a@192.168.0.195 -- --override-input my-nvim path:/home/najib/src/nvim-config-test --show-trace


[2026-07-18 21:52:51] [najib@nyxora:~/src/nixconfig-NajibMalaysia]$ nh os boot . -H parang --target-host naqib@parang


# To build VM script:
  nix build .#nixosConfigurations.parang.config.system.build.vm
# To run the VM:
  ./result/bin/run-parang-vm
# If you need to SSH into the VM from your nyxora host, you can forward a port by setting an environment variable before running the script:
  QEMU_NET_OPTS="hostfwd=tcp::2222-:22" ./result/bin/run-parang-vm


#
# nix-instantiate:
#
# nix-instantiate is a low-level Nix command-line utility. It
# evaluates high-level Nix expressions (.nix files or flake references) and
# compiles them down into low-level evaluation graphs (called .drv or derivation
# files) without actually building or downloading any software. Think of it as
# a tool that stops right after parsing and evaluating your code, leaving you
# with the raw blueprint of what Nix plans to build.
#
#
# Usage example;
#
#   to trace the exact origin of electron-41.10.7 inside your
#   repository (.), run the following command in your flake root:
#
#     #nix-instantiate .#nixosConfigurations.sumayah.config.system.build.toplevel --show-trace 2>&1 | less
#     nix build .#nixosConfigurations.sumayah.config.system.build.toplevel --no-link --show-trace
#
#   Look for the lines immediately preceding the Refusing to evaluate package 'electron-41.10.7' error. It will show paths pointing to specific .nix files in your configuration (e.g., inside your home-manager profiles or system modules) where the referencing application is declared.
#


To find What Sets 'services.anbox' on 'nyxora' host
  rg -n "anbox"
  rg -n '\.anbox\b' --type nix
  nix eval .#nixosConfigurations.nyxora.config.services.anbox --show-trace
  nix eval .#nixosConfigurations.nyxora.config.services.anbox --show-trace 2>&1 | grep -E '(\.nix:|error:|while evaluating|while calling)'


