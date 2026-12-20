#!/usr/bin/env bash
# ==============================================================================
# File:        scripts/pg-collation-repair.sh
# Host target: nyxora (NixOS / PostgreSQL)
# Purpose:     Safe, auditable repair for PostgreSQL collation version mismatch
#              (glibc 2.42 -> 2.44) on databases: postgres, sekolahdb, immich.
#
# ------------------------------------------------------------------------------
# MULTI-AUDIENCE GUIDE (READ THIS FIRST)
# ------------------------------------------------------------------------------
# 1. NON-IT USER (Layperson):
#    Think of a database index like the index at the back of a printed book.
#    When the operating system updates its alphabet/sorting rules (glibc 2.42
#    to 2.44), the book's index might be slightly out of order. This script
#    first takes a safety photocopy (backup), then rebuilds the index
#    (REINDEX), and finally tells PostgreSQL "okay, this database now uses the
#    new sorting rules" (REFRESH COLLATION VERSION).
#
# 2. END-USER (App / Service Consumer):
#    Apps like Immich (photos) or sekolahdb (school records) may briefly pause
#    or run slower while indexes are rebuilt. No photos or rows are deleted by
#    REINDEX, and taking a backup first guarantees a rollback point.
#
# 3. SYSTEM ADMIN (NixOS / Infrastructure):
#    Collation metadata lives inside the PostgreSQL catalog, NOT in NixOS
#    configuration.nix. Running this script after a NixOS glibc rebuild brings
#    catalog state in sync with the active C library without touching ZFS/Nix
#    store generations. Default mode is --dry-run (read-only/no mutations).
#
# 4. DATABASE ADMIN (DBA):
#    Order matters:
#      (a) Logical backup (pg_dump custom format) per target DB.
#      (b) REINDEX DATABASE <db> while collation mismatch is still visible so
#          B-tree text indexes are rebuilt against the new glibc collator.
#      (c) ALTER DATABASE <db> REFRESH COLLATION VERSION from a maintenance
#          connection (e.g. postgres) so pg_database.datcollversion updates.
#    Note: REINDEX DATABASE takes locks; schedule during a maintenance window
#    for busy instances like immich.
#
# 5. PROGRAMMER (Code / Maintainability):
#    Pure argument parsing + explicit side-effecting steps behind --apply.
#    Uses `set -euo pipefail`, quoted expansions, and parameterized database
#    names validated against a strict allow/identifier check. No silent edits.
#
# 6. PUBLIC GIT REPO READER (Security & Audit):
#    - No network calls, no curl/wget, no credential embedding.
#    - Defaults to dry-run; mutating SQL only executes under --apply.
#    - Connects via local peer/socket auth as the `postgres` OS user (`psql` /
#      `pg_dump`), keeping blast radius explicit and reviewable in diffs.
# ==============================================================================

set -euo pipefail

# --- ANSI color helpers (disabled if stdout is not a TTY or NO_COLOR is set) ---
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_INFO=$'\033[36m'
  C_OK=$'\033[32m'
  C_WARN=$'\033[33m'
  C_ERR=$'\033[31m'
else
  C_RESET=""
  C_BOLD=""
  C_DIM=""
  C_INFO=""
  C_OK=""
  C_WARN=""
  C_ERR=""
fi

log_info()  { printf '%s[INFO]%s  %s\n' "$C_INFO" "$C_RESET" "$*"; }
log_ok()    { printf '%s[OK]%s    %s\n' "$C_OK"   "$C_RESET" "$*"; }
log_warn()  { printf '%s[WARN]%s  %s\n' "$C_WARN" "$C_RESET" "$*"; }
log_err()   { printf '%s[ERROR]%s %s\n' "$C_ERR"  "$C_RESET" "$*" >&2; }
log_step()  { printf '\n%s%s==> %s%s\n' "$C_BOLD" "$C_INFO" "$*" "$C_RESET"; }

# --- Defaults (intentionally non-destructive) ---
MODE="dry-run"
BACKUP_DIR="/var/backup/postgres-collation-$(date +%Y%m%d-%H%M%S)"
DATABASES=("postgres" "sekolahdb" "immich")
SKIP_BACKUP=0

usage() {
  cat <<EOF
${C_BOLD}Usage:${C_RESET} $(basename "$0") [OPTIONS]

Safe step-by-step repair script for PostgreSQL collation version mismatches.

Options:
  --dry-run              Print planned backup, REINDEX, and REFRESH steps (default)
  --apply                Execute backup, REINDEX DATABASE, and REFRESH COLLATION VERSION
  --backup-dir DIR       Directory for pg_dump backups (default: timestamped /var/backup/...)
  --databases LIST       Comma-separated DB names (default: postgres,sekolahdb,immich)
  --skip-backup          Skip pg_dump step (not recommended)
  -h, --help             Show this help and multi-audience guide

Examples:
  $(basename "$0") --dry-run
  sudo $(basename "$0") --apply --backup-dir /tmp/pg-backup-nyxora
EOF
}

# --- Parse CLI arguments ---
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      MODE="dry-run"
      shift
      ;;
    --apply)
      MODE="apply"
      shift
      ;;
    --backup-dir)
      [[ $# -ge 2 ]] || { log_err "--backup-dir requires a path"; exit 2; }
      BACKUP_DIR="$2"
      shift 2
      ;;
    --databases)
      [[ $# -ge 2 ]] || { log_err "--databases requires a comma-separated list"; exit 2; }
      IFS=',' read -r -a DATABASES <<< "$2"
      shift 2
      ;;
    --skip-backup)
      SKIP_BACKUP=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      log_err "Unknown option: $1"
      usage
      exit 2
      ;;
  esac
done

# --- Validate identifiers and required binaries ---
validate_db_name() {
  local name="$1"
  if [[ ! "$name" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]]; then
    log_err "Invalid database identifier: '$name'"
    exit 2
  fi
}

for db in "${DATABASES[@]}"; do
  validate_db_name "$db"
done

run_as_postgres() {
  if [[ "$(id -un)" == "postgres" ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo -u postgres "$@"
  else
    log_err "Must run as root/postgres or have sudo available."
    exit 1
  fi
}

for bin in psql pg_dump; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    log_err "Required PostgreSQL client binary not found in PATH: $bin"
    exit 1
  fi
done

log_info "Host: $(hostname -s 2>/dev/null || echo nyxora) | Mode: ${C_BOLD}${MODE}${C_RESET}"
log_info "Target databases: ${DATABASES[*]}"
log_info "Backup directory: ${BACKUP_DIR}"

# --- Step 1: Inspect current collation versions (read-only) ---
log_step "Step 1/4: Inspect database collation metadata (read-only)"
SQL_INSPECT="SELECT datname, datcollate, datctype, datcollversion FROM pg_database WHERE datname = ANY(ARRAY[$(printf "'%s'," "${DATABASES[@]}" | sed 's/,$//')]) ORDER BY datname;"
if [[ "$MODE" == "apply" ]]; then
  run_as_postgres psql -d postgres -x -c "$SQL_INSPECT" || log_warn "Could not query pg_database; verify PostgreSQL is running."
else
  printf '%s\n' "psql -d postgres -c \"$SQL_INSPECT\""
fi

# --- Step 2: Logical backups before mutating indexes ---
log_step "Step 2/4: Logical backups (pg_dump custom format)"
if [[ "$SKIP_BACKUP" -eq 1 ]]; then
  log_warn "Skipping backups (--skip-backup set)."
else
  if [[ "$MODE" == "apply" ]]; then
    mkdir -p "$BACKUP_DIR"
    chown postgres:postgres "$BACKUP_DIR" 2>/dev/null || true
    for db in "${DATABASES[@]}"; do
      dump_file="${BACKUP_DIR}/${db}.dump"
      log_info "Dumping ${db} -> ${dump_file}"
      run_as_postgres pg_dump -Fc -d "$db" -f "$dump_file"
      [[ -s "$dump_file" ]] || { log_err "Backup file empty: $dump_file"; exit 1; }
    done
    log_ok "Backups verified in ${BACKUP_DIR}"
  else
    for db in "${DATABASES[@]}"; do
      printf '%s\n' "mkdir -p \"$BACKUP_DIR\" && pg_dump -Fc -d \"$db\" -f \"${BACKUP_DIR}/${db}.dump\""
    done
  fi
fi

# --- Step 3: Rebuild indexes BEFORE refreshing collation version ---
log_step "Step 3/4: Rebuild indexes (REINDEX DATABASE)"
for db in "${DATABASES[@]}"; do
  if [[ "$MODE" == "apply" ]]; then
    log_info "Reindexing database: ${db}"
    run_as_postgres psql -v ON_ERROR_STOP=1 -d "$db" -c "REINDEX DATABASE \"${db}\";"
    log_ok "Reindexed ${db}"
  else
    printf '%s\n' "psql -v ON_ERROR_STOP=1 -d \"$db\" -c 'REINDEX DATABASE \"${db}\";'"
  fi
done

# --- Step 4: Refresh catalog collation version metadata ---
log_step "Step 4/4: Refresh collation version metadata"
for db in "${DATABASES[@]}"; do
  if [[ "$MODE" == "apply" ]]; then
    log_info "Refreshing collation version for: ${db}"
    run_as_postgres psql -v ON_ERROR_STOP=1 -d postgres -c "ALTER DATABASE \"${db}\" REFRESH COLLATION VERSION;"
    log_ok "Refreshed collation version for ${db}"
  else
    printf '%s\n' "psql -v ON_ERROR_STOP=1 -d postgres -c 'ALTER DATABASE \"${db}\" REFRESH COLLATION VERSION;'"
  fi
done

log_step "Done"
if [[ "$MODE" == "dry-run" ]]; then
  log_info "Dry-run complete. Re-run with --apply when ready to execute."
else
  log_ok "Collation repair finished. Check logs with: journalctl -t postgres -n 50"
fi
