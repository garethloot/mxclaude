#!/usr/bin/env bash
# Link the central mxclaude skills, rules and lint rules into a project.
#   link.sh <project-dir>            link into a project
#   link.sh <project-dir> --remove   remove links that point into mxclaude
#   link.sh --global [--remove]      link skills + rules into ~/.claude
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
REMOVE=0; GLOBAL=0; PROJECT=""
for a in "$@"; do
  case "$a" in
    --remove) REMOVE=1 ;;
    --global) GLOBAL=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) PROJECT="$a" ;;
  esac
done

if [[ $GLOBAL -eq 1 ]]; then
  CLAUDE_DIR="$HOME/.claude"; ROOT="$HOME"
else
  [[ -n "$PROJECT" ]] || { echo "usage: link.sh <project-dir> [--remove] | --global" >&2; exit 1; }
  ROOT="$(cd "$PROJECT" && pwd -P)"; CLAUDE_DIR="$ROOT/.claude"
fi
[[ "$ROOT" == "$SRC" ]] && { echo "refusing to link mxclaude into itself" >&2; exit 1; }

points_here() { [[ -L "$1" ]] && [[ "$(readlink "$1")" == "$SRC"/* ]]; }

made=()
link() { # link <target> <link-path>
  local target="$1" path="$2"
  if points_here "$path"; then
    if [[ $REMOVE -eq 1 ]]; then rm "$path"; echo "removed  ${path#$ROOT/}"
    else made+=("${path#$ROOT/}"); fi
    return 0
  fi
  [[ $REMOVE -eq 1 ]] && return 0
  if [[ -e "$path" || -L "$path" ]]; then
    echo "skipped  ${path#$ROOT/} (exists and is not a link to mxclaude)" >&2; return
  fi
  mkdir -p "$(dirname "$path")"
  ln -s "$target" "$path"; echo "linked   ${path#$ROOT/}"; made+=("${path#$ROOT/}")
}

link "$SRC/rules" "$CLAUDE_DIR/rules/mxclaude"
for d in "$SRC"/skills/*/; do
  [[ -f "$d/SKILL.md" ]] || continue
  n="$(basename "$d")"; link "$SRC/skills/$n" "$CLAUDE_DIR/skills/$n"
done
if [[ $GLOBAL -eq 0 ]]; then
  for f in "$SRC"/lint-rules/*.star; do
    [[ -e "$f" ]] || continue
    link "$f" "$CLAUDE_DIR/lint-rules/$(basename "$f")"
  done
fi

# Keep the links out of the project's git status (local only, never committed).
if [[ $GLOBAL -eq 0 && $REMOVE -eq 0 && -d "$ROOT/.git" && ${NO_EXCLUDE:-0} -ne 1 ]]; then
  ex="$ROOT/.git/info/exclude"; mkdir -p "$(dirname "$ex")"; touch "$ex"
  for p in "${made[@]}"; do grep -qxF "/$p" "$ex" || echo "/$p" >> "$ex"; done
fi
if [[ $REMOVE -eq 1 ]]; then echo "done"; else echo "done: ${#made[@]} link(s) in place"; fi
