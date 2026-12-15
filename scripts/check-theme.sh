#!/usr/bin/env bash
# Colour-consumer lint: no consumer writes a hex literal of its own. The
# palette-vs-Stylix assertions are the `theme` flake check, run by check.sh.
set -u

cd "$(git rev-parse --show-toplevel)" || exit 1
fail=0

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

[ "$fail" -eq 0 ] && echo "colour-consumer lint ok"
exit $fail
