#!/usr/bin/env bash
# Fetch an age key from the 1Password "sops-nix" vault and install it.
set -euo pipefail

usage() {
    echo "usage: age-key.sh <item> <user|root> [--prefix DIR] [--dest FILE]" >&2
    exit "${1:-1}"
}

if (($# < 2)); then
    usage
fi
item=$1
kind=$2
shift 2

prefix=
dest=
while (($#)); do
    case $1 in
        --prefix) prefix=${2:?--prefix needs a value}; shift 2 ;;
        --prefix=*) prefix=${1#*=}; shift ;;
        --dest) dest=${2:?--dest needs a value}; shift 2 ;;
        --dest=*) dest=${1#*=}; shift ;;
        -h | --help) usage 0 ;;
        *) echo "unknown argument '$1'" >&2; usage ;;
    esac
done

case $kind in
    user | root) ;;
    *) echo "unknown kind '$kind'" >&2; usage ;;
esac

vault=${SOPS_VAULT:-sops-nix}
sops_yaml="$(git rev-parse --show-toplevel)/.sops.yaml"

if [[ -z $dest ]]; then
    if [[ $kind == user ]]; then
        dest=${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt
    else
        dest=/var/lib/sops-nix/key.txt
    fi
fi
dest=$prefix$dest

as_root=()
if [[ $kind == root ]]; then
    [[ $EUID -eq 0 ]] || as_root=(sudo)
fi

# op: installed CLI, else Windows op.exe via WSL interop, else a nix shell (unfree).
if command -v op >/dev/null; then
    op=(op)
elif command -v op.exe >/dev/null; then
    op=(op.exe)
else
    export NIXPKGS_ALLOW_UNFREE=1
    op=(nix shell --impure nixpkgs#_1password-cli -c op)
fi

# Document items expose the file as a field; read it via an op:// reference (no "/" in item names).
if ! key=$("${op[@]}" read "op://$vault/$item/keys.txt"); then
    echo "could not read keys.txt from item '$item' in vault '$vault'" >&2
    exit 1
fi
key=${key//[\"$'\r']/} # op may quote the value; op.exe emits CRLF
key=$(grep -m1 '^AGE-SECRET-KEY-1' <<<"$key" || true)

if [[ -z $key ]]; then
    echo "item '$item' in vault '$vault' has no AGE-SECRET-KEY-1 line in keys.txt" >&2
    exit 1
fi

pub=$(age-keygen -y <<<"$key" 2>/dev/null || nix shell nixpkgs#age -c age-keygen -y <<<"$key")
if ! grep -q "$pub" "$sops_yaml"; then
    echo "public key $pub is not a recipient in .sops.yaml; not installing" >&2
    exit 1
fi

"${as_root[@]}" install -d -m 700 "$(dirname "$dest")"
printf '%s\n' "$key" | "${as_root[@]}" install -m 600 /dev/stdin "$dest"
echo "installed $item -> $dest ($pub)"
