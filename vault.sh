#!/usr/bin/env bash
set -euo pipefail
umask 077

# ---------------------------------------------------------------------------
# Multi-layer passphrase-only file encryption:
#   tar.xz -> OpenSSL (AES-256-CBC) -> age (ChaCha20-Poly1305)
#
# Save a copy of this script safely alongside your recovery info: OpenSSL
# does not store its cipher/KDF flags inside the encrypted file header.
# ---------------------------------------------------------------------------

# OpenSSL parameters (must match exactly for decryption)
OSSL_FLAGS=(-aes-256-cbc -pbkdf2 -md sha512 -iter 1000000 -saltlen 16)

tmp=''
out_file=''
created_out=0

cleanup() {
  local rc=$?
  if [[ -n "$tmp" && -d "$tmp" ]]; then
    rm -rf -- "$tmp"
  fi
  if [[ "$created_out" -eq 1 && -n "$out_file" && -e "$out_file" ]]; then
    rm -f -- "$out_file"
  fi
  exit "$rc"
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

usage() {
  cat >&2 <<EOF
Usage:
  $(basename -- "$0") encrypt <input-path> [output.age]
  $(basename -- "$0") decrypt <input.age>  [output-dir]

Examples:
  $(basename -- "$0") encrypt myfile.txt
  $(basename -- "$0") encrypt "/path/to/my folder" backup.age
  $(basename -- "$0") decrypt backup.age
  $(basename -- "$0") decrypt backup.age ./restored
EOF
  exit 1
}

check_deps() {
  local cmd
  for cmd in tar xz openssl age; do
    command -v "$cmd" >/dev/null 2>&1 || die "Required tool not found: $cmd"
  done

  # Guard against non-zero exit status from `openssl enc -help` under set -e
  local ossl_help
  ossl_help="$(openssl enc -help 2>&1 || true)"
  [[ "$ossl_help" == *"-saltlen"* ]] || die "OpenSSL 3.2+ is required (missing -saltlen support)."
}

make_tmpdir() {
  if [[ -d /dev/shm && -w /dev/shm ]]; then
    tmp="$(mktemp -d /dev/shm/vault.XXXXXX)"
  else
    printf 'Warning: /dev/shm unavailable; using temporary directory on disk.\n' >&2
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/vault.XXXXXX")"
  fi
}

print_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -- "$1"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -- "$1"
  else
    printf '(unavailable)\n'
  fi
}

[[ $# -ge 1 ]] || usage
case "$1" in
  -h|--help) usage ;;
esac

mode="$1"
shift

args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      ;;
    --)
      shift
      args+=("$@")
      break
      ;;
    -*)
      die "Unknown option: $1"
      ;;
    *)
      args+=("$1")
      shift
      ;;
  esac
done

[[ "$mode" == "encrypt" || "$mode" == "decrypt" ]] || usage
[[ ${#args[@]} -ge 1 && ${#args[@]} -le 2 ]] || usage
check_deps

case "$mode" in
  encrypt)
    input="${args[0]}"
    [[ -e "$input" ]] || die "Input path does not exist: $input"

    # Strip all trailing slashes unless path is root "/"
    input_clean="$input"
    while [[ "$input_clean" == */ && "$input_clean" != "/" ]]; do
      input_clean="${input_clean%/}"
    done
    [[ "$input_clean" != "/" ]] || die "Refusing to archive root directory '/'."

    input_dir="$(dirname -- "$input_clean")"
    input_name="$(basename -- "$input_clean")"

    # Generic default filename hides the original name
    out_file="${args[1]:-backup-$(date +%Y%m%d-%H%M%S).age}"
    [[ ! -e "$out_file" && ! -L "$out_file" ]] || die "Output file already exists: $out_file"

    make_tmpdir

    printf '\n[1/3] Compressing "%s" ...\n' "$input_name"
    tar -C "$input_dir" -cJf "$tmp/data.tar.xz" -- "$input_name"

    printf '[2/3] Encrypting with OpenSSL AES-256-CBC (Passphrase #1) ...\n'
    openssl enc "${OSSL_FLAGS[@]}" -in "$tmp/data.tar.xz" -out "$tmp/data.enc"
    rm -f -- "$tmp/data.tar.xz"

    printf '[3/3] Encrypting with age ChaCha20-Poly1305 (Passphrase #2) ...\n'
    created_out=1
    age -p -o "$out_file" -- "$tmp/data.enc"
    created_out=0
    rm -f -- "$tmp/data.enc"

    printf '\nDone! Encrypted file: %s\n' "$out_file"
    printf 'SHA-256: '
    print_sha256 "$out_file"
    ;;

  decrypt)
    in_file="${args[0]}"
    [[ -f "$in_file" ]] || die "Encrypted file not found: $in_file"

    out_dir="${args[1]:-restored-$(date +%Y%m%d-%H%M%S)}"
    [[ ! -e "$out_dir" && ! -L "$out_dir" ]] || die "Output directory already exists: $out_dir"

    make_tmpdir

    printf '\n[1/3] Decrypting age ChaCha20-Poly1305 (Passphrase #2) ...\n'
    age -d -o "$tmp/data.enc" -- "$in_file"

    printf '[2/3] Decrypting OpenSSL AES-256-CBC (Passphrase #1) ...\n'
    openssl enc -d "${OSSL_FLAGS[@]}" -in "$tmp/data.enc" -out "$tmp/data.tar.xz"
    rm -f -- "$tmp/data.enc"

    printf '[3/3] Extracting to "%s" ...\n' "$out_dir"
    mkdir -p -- "$out_dir"
    tar -xJf "$tmp/data.tar.xz" -C "$out_dir"
    rm -f -- "$tmp/data.tar.xz"

    printf '\nDone! Restored into: %s\n' "$out_dir"
    ;;
esac
