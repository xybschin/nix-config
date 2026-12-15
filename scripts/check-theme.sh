#!/usr/bin/env bash
# Theme checks: the Koda palette module and the Stylix scheme agree, and no
# colour consumer writes a hex literal of its own.
set -u

cd "$(git rev-parse --show-toplevel)" || exit 1
fail=0

errors=$(nix eval --impure --json --file scripts/theme-check.nix 2>&1) || {
  echo "theme: FAIL could not evaluate scripts/theme-check.nix"
  printf '%s\n' "$errors" | tail -n 5
  exit 1
}
if [ "$errors" != "[]" ]; then
  echo "theme: FAIL $errors"
  fail=1
fi

# Colour consumers take colours from config/_lib/koda.nix by name.
consumers=(
  config/home/tmux.nix
  config/home/rex-rune.nix
  config/home/_coding-agents/claude-code.nix
  config/home/_coding-agents/scripts/statusline-koda.sh
  config/shared/desktop.nix
  config/shared/_desktop/wm/hyprland/hyprlock/lock.conf.in
  config/shared/_desktop/wm/hyprland/hyprlock/background.conf.in
  config/shared/_desktop/quickshell/config/shell.qml
)
if literals=$(grep -nE '#[0-9a-fA-F]{6}\b|rgba?\([0-9a-fA-F]{6}' "${consumers[@]}" \
  | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(#|//|/\*)'); then
  echo "theme: FAIL hex literals in colour consumers (use config/_lib/koda.nix):"
  printf '%s\n' "$literals"
  fail=1
fi

[ "$fail" -eq 0 ] && echo "theme ok"
exit $fail
