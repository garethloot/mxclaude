#!/usr/bin/env bash
# mxbackoffice SessionStart hook. Does nothing unless the project folder holds
# a Mendix app (<App>.mpr). Then it syncs the plugin's BOF### lint rules into
# <project>/.claude/lint-rules/, where mxcli lint picks them up, and keeps them
# out of the project's git status. Same approach as the mxclaude plugin's hook,
# which handles only gbs*.star, so the two never touch each other's files.
# The rules report nothing in apps without the back-office layouts.
# Set MXCLAUDE_NO_LINT_SYNC=1 to skip it.
set -uo pipefail

PLUGIN="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PROJECT="${CLAUDE_PROJECT_DIR:-$PWD}"

shopt -s nullglob
mprs=("$PROJECT"/*.mpr)
[[ ${#mprs[@]} -gt 0 ]] || exit 0
[[ "${MXCLAUDE_NO_LINT_SYNC:-0}" != "1" ]] || exit 0

dest="$PROJECT/.claude/lint-rules"
mkdir -p "$dest"
is_ours() { head -n 1 "$1" 2>/dev/null | grep -q mxbackoffice; }
synced=()
for src in "$PLUGIN"/lint-rules/*.star; do
  name="$(basename "$src")"; dst="$dest/$name"
  if [[ -L "$dst" ]]; then
    rm -f "$dst"              # never write through a link
  elif [[ -e "$dst" ]] && ! is_ours "$dst"; then
    echo "mxbackoffice: left $name alone (exists and is not an mxbackoffice rule)" >&2
    continue
  fi
  cmp -s "$src" "$dst" 2>/dev/null || cp -f "$src" "$dst"
  synced+=(".claude/lint-rules/$name")
done
# Remove rules this plugin no longer ships.
for dst in "$dest"/bof*.star; do
  [[ -e "$PLUGIN/lint-rules/$(basename "$dst")" ]] && continue
  is_ours "$dst" && rm -f "$dst"
done
# Keep the copies out of the project's git status (local only).
if [[ -d "$PROJECT/.git" ]]; then
  ex="$PROJECT/.git/info/exclude"; mkdir -p "$(dirname "$ex")"; touch "$ex"
  for p in "${synced[@]}"; do grep -qxF "/$p" "$ex" || echo "/$p" >> "$ex"; done
fi
exit 0
