#!/usr/bin/env bash
# mxclaude SessionStart hook. Does nothing unless the project folder holds a
# Mendix app (<App>.mpr). Then it:
#   1. syncs the plugin's GBS### lint rules into <project>/.claude/lint-rules/,
#      where mxcli lint picks them up (mxcli never overwrites files it does not
#      ship), and keeps them out of the project's git status;
#   2. prints the plugin's rules/*.md, which Claude Code adds to the session
#      context (plugins cannot ship .claude/rules/ files themselves), with
#      {{PLUGIN_ROOT}} replaced by the plugin's path.
# Set MXCLAUDE_NO_LINT_SYNC=1 to skip step 1.
set -uo pipefail

PLUGIN="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PROJECT="${CLAUDE_PROJECT_DIR:-$PWD}"

shopt -s nullglob
mprs=("$PROJECT"/*.mpr)
[[ ${#mprs[@]} -gt 0 ]] || exit 0

# --- 1. lint rules --------------------------------------------------------
if [[ "${MXCLAUDE_NO_LINT_SYNC:-0}" != "1" ]]; then
  dest="$PROJECT/.claude/lint-rules"
  mkdir -p "$dest"
  is_ours() { head -n 1 "$1" 2>/dev/null | grep -q mxclaude; }
  synced=()
  for src in "$PLUGIN"/lint-rules/*.star; do
    name="$(basename "$src")"; dst="$dest/$name"
    if [[ -L "$dst" ]]; then
      rm -f "$dst"            # old link from scripts/link.*: never write through it
    elif [[ -e "$dst" ]] && ! is_ours "$dst"; then
      echo "mxclaude: left $name alone (exists and is not an mxclaude rule)" >&2
      continue
    fi
    cmp -s "$src" "$dst" 2>/dev/null || cp -f "$src" "$dst"
    synced+=(".claude/lint-rules/$name")
  done
  # Remove central rules the plugin no longer ships.
  for dst in "$dest"/gbs*.star; do
    [[ -e "$PLUGIN/lint-rules/$(basename "$dst")" ]] && continue
    if [[ -L "$dst" ]] || is_ours "$dst"; then rm -f "$dst"; fi
  done
  # Keep the copies out of the project's git status (local only).
  if [[ -d "$PROJECT/.git" ]]; then
    ex="$PROJECT/.git/info/exclude"; mkdir -p "$(dirname "$ex")"; touch "$ex"
    for p in "${synced[@]}"; do grep -qxF "/$p" "$ex" || echo "/$p" >> "$ex"; done
  fi
fi

# --- 2. rules into context -----------------------------------------------
# {{PLUGIN_ROOT}} in a rule becomes the plugin's path, so rules can point at
# files such as snippets/*.mdl that Claude then reads on demand.
root="${PLUGIN//\\//}"
for f in "$PLUGIN"/rules/*.md; do
  printf '\n<!-- mxclaude rule: %s -->\n' "$(basename "$f")"
  text="$(cat "$f")"
  printf '%s\n' "${text//'{{PLUGIN_ROOT}}'/"$root"}"
done
exit 0
