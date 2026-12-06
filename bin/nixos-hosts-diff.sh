#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# nixos-hosts-diff.sh
# Compares evaluated NixOS configuration attributes between two flake hosts.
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
  -f, --flake <path>  Path to flake directory (default: current directory ".")
  -h, --help          Show this help message and exit

Example:
  $(basename "$0") -f ~/nixconfig-NajibMalaysia nyxora sumayah
EOF
}

FLAKE_PATH="."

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
# Helper: Evaluate a Nix expression against a host's config and sort output
# ------------------------------------------------------------------------------
eval_attr() {
  local host="$1"
  local attr_path="$2"
  local apply_expr="$3"
  local out_file="$4"

  nix eval "${FLAKE_PATH}#nixosConfigurations.${host}.config.${attr_path}" \
    --json \
    --apply "$apply_expr" 2>"${TMP_DIR}/err.log" \
    | tr -d '[]"' \
    | tr ',' '\n' \
    | sed '/^[[:space:]]*$/d' \
    | sort -u > "$out_file" || {
      printf "${C_RED}Evaluation failed for %s (%s):${C_RESET}\n" "$host" "$attr_path" >&2
      cat "${TMP_DIR}/err.log" >&2
      return 1
    }
}

# ------------------------------------------------------------------------------
# Helper: Evaluate a raw JSON-serializable option block cleanly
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
      cat "${TMP_DIR}/err.log" >&2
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

# 1. System Packages (extracts pname/name safely without forcing full derivations)
PKG_EXPR='pkgs: map (p: p.pname or p.name or "unknown") pkgs'
eval_attr "$HOST_A" "environment.systemPackages" "$PKG_EXPR" "${TMP_DIR}/a_pkgs.txt"
eval_attr "$HOST_B" "environment.systemPackages" "$PKG_EXPR" "${TMP_DIR}/b_pkgs.txt"
compare_section "environment.systemPackages" "${TMP_DIR}/a_pkgs.txt" "${TMP_DIR}/b_pkgs.txt"

# 2. Enabled Systemd Services
SVC_EXPR='svcs: builtins.filter (n: svcs.${n}.enable or false) (builtins.attrNames svcs)'
eval_attr "$HOST_A" "systemd.services" "$SVC_EXPR" "${TMP_DIR}/a_svcs.txt"
eval_attr "$HOST_B" "systemd.services" "$SVC_EXPR" "${TMP_DIR}/b_svcs.txt"
compare_section "Enabled systemd.services" "${TMP_DIR}/a_svcs.txt" "${TMP_DIR}/b_svcs.txt"

# 3. Firewall Ports (TCP & UDP)
FW_EXPR='fw: {
  enable = fw.enable;
  allowedTCPPorts = fw.allowedTCPPorts;
  allowedUDPPorts = fw.allowedUDPPorts;
  trustedInterfaces = fw.trustedInterfaces;
}'
eval_json_block "$HOST_A" "networking.firewall" "$FW_EXPR" "${TMP_DIR}/a_fw.json"
eval_json_block "$HOST_B" "networking.firewall" "$FW_EXPR" "${TMP_DIR}/b_fw.json"
compare_section "networking.firewall" "${TMP_DIR}/a_fw.json" "${TMP_DIR}/b_fw.json"

# 4. Filesystems & Mounts
FS_EXPR='fs: builtins.mapAttrs (_: v: { inherit (v) device fsType options; }) fs'
eval_json_block "$HOST_A" "fileSystems" "$FS_EXPR" "${TMP_DIR}/a_fs.json"
eval_json_block "$HOST_B" "fileSystems" "$FS_EXPR" "${TMP_DIR}/b_fs.json"
compare_section "fileSystems" "${TMP_DIR}/a_fs.json" "${TMP_DIR}/b_fs.json"

# 5. Normal Users & Extra Groups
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

# 6. Boot & Kernel Modules
BOOT_EXPR='boot: {
  kernelPackages = boot.kernelPackages.kernel.version or "unknown";
  kernelModules = boot.kernelModules;
  initrdKernelModules = boot.initrd.kernelModules;
  supportedFilesystems = boot.supportedFilesystems;
}'
eval_json_block "$HOST_A" "boot" "$BOOT_EXPR" "${TMP_DIR}/a_boot.json"
eval_json_block "$HOST_B" "boot" "$BOOT_EXPR" "${TMP_DIR}/b_boot.json"
compare_section "boot & kernel" "${TMP_DIR}/a_boot.json" "${TMP_DIR}/b_boot.json"
