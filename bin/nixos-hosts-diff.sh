#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# bin/nixos-hosts-diff.sh
# Compares evaluated NixOS configuration attributes and (optionally) built
# /etc trees between two hosts in a Nix Flake.
# ==============================================================================

# ANSI color codes (no emojis, clean tabular-style headers)
readonly C_RESET='\033[0m'
readonly C_BOLD='\033[1m'
readonly C_CYAN='\033[0;36m'
readonly C_GREEN='\033[0;32m'
readonly C_RED='\033[0;31m'
readonly C_YELLOW='\033[0;33m'

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS] <host_a> <host_b>

Compare evaluated NixOS option values between two hosts in a Nix Flake.

Arguments:
  host_a              First NixOS host attribute name (e.g., nyxora)
  host_b              Second NixOS host attribute name (e.g., sumayah)

Options:
  -f, --flake <path>     Path to flake directory (default: current directory ".")
  -e, --etc              Build toplevel closures and diff their /etc directories
      --skip-broken-attrs
                         Allow individual failing/removed attributes under
                         services/programs to be skipped instead of failing the
                         section (opt-in)
  -h, --help             Show this help message and exit

Example:
  $(basename "$0") -f ~/Projects/nixconfig-NajibMalaysia --skip-broken-attrs nyxora sumayah
EOF
}

FLAKE_PATH="."
DIFF_ETC=false
SKIP_BROKEN_ATTRS=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--flake)
      if [[ -z "${2:-}" ]]; then
        printf "${C_RED}Error:${C_RESET} --flake requires a directory path.\n" >&2
        exit 1
      fi
      FLAKE_PATH="$2"
      shift 2
      ;;
    -e|--etc)
      DIFF_ETC=true
      shift
      ;;
    --skip-broken-attrs)
      SKIP_BROKEN_ATTRS=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      printf "${C_RED}Error:${C_RESET} Unknown option: %s\n" "$1" >&2
      usage >&2
      exit 1
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -ne 2 ]]; then
  printf "${C_RED}Error:${C_RESET} Exactly two host names are required.\n\n" >&2
  usage >&2
  exit 1
fi

HOST_A="$1"
HOST_B="$2"

if ! command -v nix >/dev/null 2>&1; then
  printf "${C_RED}Error:${C_RESET} 'nix' command not found in PATH.\n" >&2
  exit 1
fi

if [[ ! -f "${FLAKE_PATH}/flake.nix" ]]; then
  printf "${C_RED}Error:${C_RESET} No flake.nix found at '%s'.\n" "$FLAKE_PATH" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d -t nixos-diff.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

# ------------------------------------------------------------------------------
# Helper: Filter noisy substituter, dirty-tree, and obsolete-option lines
# ------------------------------------------------------------------------------
print_nix_errors() {
  local log_file="$1"
  grep -v -E '^(Using saved setting for |warning: Git tree .* is dirty|trace: Obsolete option )' "$log_file" >&2 || true
}

# ------------------------------------------------------------------------------
# Helper: Evaluate from a path relative to nixosConfigurations.<host>.<root_rel>
# ------------------------------------------------------------------------------
eval_attr_from_root() {
  local host="$1"
  local root_rel="$2"
  local apply_expr="$3"
  local out_file="$4"

  nix eval "${FLAKE_PATH}#nixosConfigurations.${host}.${root_rel}" \
    --json \
    --apply "$apply_expr" 2>"${TMP_DIR}/err.log" \
    | tr -d '[]"' \
    | tr ',' '\n' \
    | sed '/^[[:space:]]*$/d' \
    | sort -u > "$out_file" || {
      printf "${C_RED}Evaluation failed for %s (%s):${C_RESET}\n" "$host" "$root_rel" >&2
      print_nix_errors "${TMP_DIR}/err.log"
      return 1
    }
}

# ------------------------------------------------------------------------------
# Helper: Evaluate a Nix list/attrset expression under config.<attr_path>
# ------------------------------------------------------------------------------
eval_attr() {
  local host="$1"
  local attr_path="$2"
  local apply_expr="$3"
  local out_file="$4"

  eval_attr_from_root "$host" "config.${attr_path}" "$apply_expr" "$out_file"
}

# ------------------------------------------------------------------------------
# Helper: Evaluate enabled boolean flags on attrset children via `options`
# Checking `options.<path>.<name>.enable.isDefined` avoids triggering `abort`
# from mkRenamedOptionModule stubs or `throw` from mkRemovedOptionModule stubs
# that you have not explicitly set.
# ------------------------------------------------------------------------------
eval_enabled_set() {
  local host="$1"
  local attr_path="$2"
  local out_file="$3"

  printf "  Evaluating %s.%s...\n" "$host" "$attr_path" >&2

  local opt_expr
  if [[ "$SKIP_BROKEN_ATTRS" == false ]]; then
    opt_expr='opts:
      let
        names = builtins.attrNames opts;
        isEnabled = n:
          let
            sub = opts.${n};
          in
          builtins.isAttrs sub
          && (sub ? enable)
          && (sub.enable.isDefined or false)
          && (sub.enable.value == true);
      in
      builtins.filter isEnabled names'
    eval_attr_from_root "$host" "options.${attr_path}" "$opt_expr" "$out_file"
    return $?
  fi

  opt_expr='opts:
    let
      names = builtins.attrNames opts;
      probe = n:
        let
          subRes = builtins.tryEval opts.${n};
        in
        if !subRes.success || !(builtins.isAttrs subRes.value) || !(subRes.value ? enable) then
          { status = "ok"; enabled = false; name = n; }
        else
          let
            defRes = builtins.tryEval (subRes.value.enable.isDefined or false);
          in
          if !defRes.success then
            { status = "skipped"; enabled = false; name = n; }
          else if !defRes.value then
            { status = "ok"; enabled = false; name = n; }
          else
            let
              valRes = builtins.tryEval (subRes.value.enable.value == true);
            in
            if valRes.success then
              { status = "ok"; enabled = valRes.value; name = n; }
            else
              { status = "skipped"; enabled = false; name = n; };
      results = map probe names;
      enabledNames = map (r: r.name) (builtins.filter (r: r.status == "ok" && r.enabled) results);
      skippedNames = map (r: r.name) (builtins.filter (r: r.status == "skipped") results);
    in
    {
      enabled = enabledNames;
      skipped = skippedNames;
    }'

  local raw_json="${TMP_DIR}/try_${host}_${attr_path//./_}.json"
  nix eval "${FLAKE_PATH}#nixosConfigurations.${host}.options.${attr_path}" \
    --json \
    --apply "$opt_expr" > "$raw_json" 2>"${TMP_DIR}/err.log" || {
      printf "${C_RED}Evaluation failed for %s (options.%s):${C_RESET}\n" "$host" "$attr_path" >&2
      print_nix_errors "${TMP_DIR}/err.log"
      return 1
    }

  if command -v jq >/dev/null 2>&1; then
    jq -r '.enabled[]' "$raw_json" | sort -u > "$out_file"
    local skipped_list
    skipped_list="$(jq -r '.skipped[]' "$raw_json" | sort -u | paste -sd ', ' -)"
  else
    sed -n 's/.*"enabled":\[\([^]]*\)\].*/\1/p' "$raw_json" \
      | tr ',' '\n' | tr -d '"' | sed '/^[[:space:]]*$/d' | sort -u > "$out_file"
    skipped_list="$(sed -n 's/.*"skipped":\[\([^]]*\)\].*/\1/p' "$raw_json" \
      | tr ',' '\n' | tr -d '"' | sed '/^[[:space:]]*$/d' | sort -u | paste -sd ', ' -)"
  fi

  if [[ -n "${skipped_list:-}" ]]; then
    printf "${C_YELLOW}Skipped un-evaluable/removed options on %s (%s):${C_RESET} %s\n" \
      "$host" "$attr_path" "$skipped_list" >&2
  fi
}

# ------------------------------------------------------------------------------
# Helper: Evaluate a JSON-serializable option block cleanly
# ------------------------------------------------------------------------------
eval_json_block() {
  local host="$1"
  local attr_path="$2"
  local apply_expr="$3"
  local out_file="$4"

  nix eval "${FLAKE_PATH}#nixosConfigurations.${host}.config.${attr_path}" \
    --json \
    --apply "$apply_expr" 2>"${TMP_DIR}/err.log" \
    | {
        if command -v jq >/dev/null 2>&1; then
          jq -S .
        else
          cat
        fi
      } > "$out_file" || {
      printf "${C_RED}Evaluation failed for %s (%s):${C_RESET}\n" "$host" "$attr_path" >&2
      print_nix_errors "${TMP_DIR}/err.log"
      return 1
    }
}

# ------------------------------------------------------------------------------
# Helper: Run diff and format section output
# ------------------------------------------------------------------------------
compare_section() {
  local title="$1"
  local file_a="$2"
  local file_b="$3"

  printf "\n${C_BOLD}${C_CYAN}=== %s ===${C_RESET}\n" "$title"
  if diff -u --label "$HOST_A" --label "$HOST_B" "$file_a" "$file_b" > "${TMP_DIR}/section.diff"; then
    printf "${C_GREEN}No differences found.${C_RESET}\n"
  else
    while IFS= read -r line; do
      case "$line" in
        ---*|+++*|@@*)
          printf "${C_BOLD}%s${C_RESET}\n" "$line"
          ;;
        -*)
          printf "${C_RED}%s${C_RESET}\n" "$line"
          ;;
        +*)
          printf "${C_GREEN}%s${C_RESET}\n" "$line"
          ;;
        *)
          printf "%s\n" "$line"
          ;;
      esac
    done < "${TMP_DIR}/section.diff"
  fi
}

printf "${C_BOLD}Evaluating NixOS configurations:${C_RESET} ${C_YELLOW}%s${C_RESET} vs ${C_YELLOW}%s${C_RESET}\n" "$HOST_A" "$HOST_B"
printf "Flake path: %s\n" "$(realpath "$FLAKE_PATH")"

# 1. System Packages
PKG_EXPR='pkgs: map (p: p.pname or p.name or "unknown") pkgs'
eval_attr "$HOST_A" "environment.systemPackages" "$PKG_EXPR" "${TMP_DIR}/a_pkgs.txt"
eval_attr "$HOST_B" "environment.systemPackages" "$PKG_EXPR" "${TMP_DIR}/b_pkgs.txt"
compare_section "environment.systemPackages" "${TMP_DIR}/a_pkgs.txt" "${TMP_DIR}/b_pkgs.txt"

# 2. Enabled Systemd Services
SYSTEMD_SVC_EXPR='svcs: builtins.filter (n: svcs.${n}.enable or false) (builtins.attrNames svcs)'
eval_attr "$HOST_A" "systemd.services" "$SYSTEMD_SVC_EXPR" "${TMP_DIR}/a_systemd_svcs.txt"
eval_attr "$HOST_B" "systemd.services" "$SYSTEMD_SVC_EXPR" "${TMP_DIR}/b_systemd_svcs.txt"
compare_section "Enabled systemd.services" "${TMP_DIR}/a_systemd_svcs.txt" "${TMP_DIR}/b_systemd_svcs.txt"

# 3. Enabled NixOS Services (config.services.<name>.enable via options)
eval_enabled_set "$HOST_A" "services" "${TMP_DIR}/a_nixos_svcs.txt"
eval_enabled_set "$HOST_B" "services" "${TMP_DIR}/b_nixos_svcs.txt"
compare_section "Enabled services.<name>.enable" "${TMP_DIR}/a_nixos_svcs.txt" "${TMP_DIR}/b_nixos_svcs.txt"

# 4. Enabled Programs (config.programs.<name>.enable via options)
eval_enabled_set "$HOST_A" "programs" "${TMP_DIR}/a_progs.txt"
eval_enabled_set "$HOST_B" "programs" "${TMP_DIR}/b_progs.txt"
compare_section "Enabled programs.<name>.enable" "${TMP_DIR}/a_progs.txt" "${TMP_DIR}/b_progs.txt"

# 5. Networking & Firewall (safe interface extraction via tryEval)
NET_EXPR='net:
  let
    rawIfaces = net.interfaces or {};
    ifaceNames = builtins.attrNames rawIfaces;
    safeIface = name:
      let
        res = builtins.tryEval (
          let iface = rawIfaces.${name}; in
          {
            useDHCP = iface.useDHCP or null;
            macAddress = iface.macAddress or null;
            ipv4Addresses = iface.ipv4.addresses or [];
            ipv6Addresses = iface.ipv6.addresses or [];
          }
        );
      in
      {
        name = name;
        value = if res.success then res.value else { error = "unevaluable"; };
      };
    cleanIfaces = builtins.listToAttrs (map safeIface ifaceNames);
  in
  {
    hostName = net.hostName or null;
    domain = net.domain or null;
    nameservers = net.nameservers or [];
    useDHCP = net.useDHCP or null;
    interfaces = cleanIfaces;
    firewall = {
      enable = net.firewall.enable or false;
      allowedTCPPorts = net.firewall.allowedTCPPorts or [];
      allowedUDPPorts = net.firewall.allowedUDPPorts or [];
      trustedInterfaces = net.firewall.trustedInterfaces or [];
    };
  }'
eval_json_block "$HOST_A" "networking" "$NET_EXPR" "${TMP_DIR}/a_net.json"
eval_json_block "$HOST_B" "networking" "$NET_EXPR" "${TMP_DIR}/b_net.json"
compare_section "networking & firewall" "${TMP_DIR}/a_net.json" "${TMP_DIR}/b_net.json"

# 6. Filesystems & Mounts
FS_EXPR='fs: builtins.mapAttrs (_: v: { inherit (v) device fsType options; }) fs'
eval_json_block "$HOST_A" "fileSystems" "$FS_EXPR" "${TMP_DIR}/a_fs.json"
eval_json_block "$HOST_B" "fileSystems" "$FS_EXPR" "${TMP_DIR}/b_fs.json"
compare_section "fileSystems" "${TMP_DIR}/a_fs.json" "${TMP_DIR}/b_fs.json"

# 7. Normal Users & Extra Groups (pure builtins, no nixpkgs.lib required)
USR_EXPR='users:
  let
    normalNames = builtins.filter (n: users.${n}.isNormalUser or false) (builtins.attrNames users);
    normalUsers = builtins.listToAttrs (map (n: { name = n; value = users.${n}; }) normalNames);
  in
  builtins.mapAttrs (_: u: {
    isNormalUser = u.isNormalUser or false;
    extraGroups = u.extraGroups or [];
    shell = u.shell.pname or u.shell.name or null;
  }) normalUsers'
eval_json_block "$HOST_A" "users.users" "$USR_EXPR" "${TMP_DIR}/a_users.json"
eval_json_block "$HOST_B" "users.users" "$USR_EXPR" "${TMP_DIR}/b_users.json"
compare_section "users.users (Normal Users)" "${TMP_DIR}/a_users.json" "${TMP_DIR}/b_users.json"

# 8. Boot & Kernel Modules
BOOT_EXPR='boot: {
  kernelPackages = boot.kernelPackages.kernel.version or "unknown";
  kernelModules = boot.kernelModules or [];
  initrdKernelModules = boot.initrd.kernelModules or [];
  supportedFilesystems = boot.supportedFilesystems or [];
}'
eval_json_block "$HOST_A" "boot" "$BOOT_EXPR" "${TMP_DIR}/a_boot.json"
eval_json_block "$HOST_B" "boot" "$BOOT_EXPR" "${TMP_DIR}/b_boot.json"
compare_section "boot & kernel" "${TMP_DIR}/a_boot.json" "${TMP_DIR}/b_boot.json"

# 9. Optional: Build toplevel closures and compare /etc trees
if [[ "$DIFF_ETC" == true ]]; then
  printf "\n${C_BOLD}${C_CYAN}=== Built /etc Directory Comparison ===${C_RESET}\n"
  printf "Building toplevel derivation for %s...\n" "$HOST_A"
  nix build "${FLAKE_PATH}#nixosConfigurations.${HOST_A}.config.system.build.toplevel" \
    --out-link "${TMP_DIR}/res-${HOST_A}" 2>"${TMP_DIR}/err.log" || {
      printf "${C_RED}Failed building toplevel for %s:${C_RESET}\n" "$HOST_A" >&2
      print_nix_errors "${TMP_DIR}/err.log"
      exit 1
    }

  printf "Building toplevel derivation for %s...\n" "$HOST_B"
  nix build "${FLAKE_PATH}#nixosConfigurations.${HOST_B}.config.system.build.toplevel" \
    --out-link "${TMP_DIR}/res-${HOST_B}" 2>"${TMP_DIR}/err.log" || {
      printf "${C_RED}Failed building toplevel for %s:${C_RESET}\n" "$HOST_B" >&2
      print_nix_errors "${TMP_DIR}/err.log"
      exit 1
    }

  if diff -rq "${TMP_DIR}/res-${HOST_A}/etc" "${TMP_DIR}/res-${HOST_B}/etc" \
    | sed "s|${TMP_DIR}/res-${HOST_A}/etc|${HOST_A}:/etc|g; s|${TMP_DIR}/res-${HOST_B}/etc|${HOST_B}:/etc|g" \
    > "${TMP_DIR}/etc.diff"; then
    printf "${C_GREEN}No differences found in /etc.${C_RESET}\n"
  else
    while IFS= read -r line; do
      printf "%s\n" "$line"
    done < "${TMP_DIR}/etc.diff"
  fi
fi
