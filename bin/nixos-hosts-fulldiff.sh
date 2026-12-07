#!/usr/bin/env bash

nix build .#nixosConfigurations.nyxora.config.system.build.toplevel -o /tmp/res-nyxora
nix build .#nixosConfigurations.sumayah.config.system.build.toplevel -o /tmp/res-sumayah
diff -rq /tmp/res-nyxora/etc /tmp/res-sumayah/etc
