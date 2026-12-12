#!/usr/bin/env bash
# Check the MDL snippets in plugins/mxclaude/snippets/.
#
#   scripts/check-snippets.sh                  syntax only (mxcli check --no-project)
#   scripts/check-snippets.sh path/to/App.mpr  also apply every snippet to a COPY of
#                                              that app and lint the result with the
#                                              GBS rules from this repo
#
# The app itself is never written: the script copies it to a temp folder first.
# The app must use Atlas_Core (the page snippets use its layouts) and have no
# module named Sales. Exits non-zero if any check fails, or if lint reports an
# error or warning in the Sales module the snippets create.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SNIPPETS="$ROOT/plugins/mxclaude/snippets"
# Dependency order: each snippet may use what the ones before it made.
ORDER=(entity val bco dsl dss act page-newedit page-overview)

command -v mxcli >/dev/null || { echo "mxcli is not on PATH" >&2; exit 2; }

fail=0
shopt -s nullglob
for f in "$SNIPPETS"/*.mdl; do
  name="$(basename "$f" .mdl)"
  [[ " ${ORDER[*]} " == *" $name "* ]] || { echo "FAIL $name.mdl: not listed in ORDER in $0"; fail=1; }
  head -n 40 "$f" | grep -qx 'mdl 1;' || { echo "FAIL $name.mdl: no 'mdl 1;' header"; fail=1; }
  out="$(mxcli -q check "$f" --no-project 2>&1)"
  if [[ $? -ne 0 ]] || grep -Eq '[1-9][0-9]* (errors|warnings)' <<<"$out"; then
    echo "FAIL $name.mdl (syntax)"; echo "$out" | sed 's/^/    /'; fail=1
  else
    echo "ok   $name.mdl (syntax)"
  fi
done

[[ $# -ge 1 ]] || exit $fail

APP="$(cd "$(dirname "$1")" && pwd)"; MPR="$(basename "$1")"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
echo "Copying $APP to a temp folder..."
cp -r "$APP/." "$TMP/" 2>/dev/null
rm -rf "$TMP/.git" "$TMP/.claude/lint-rules" && mkdir -p "$TMP/.claude/lint-rules"
cp "$ROOT"/plugins/mxclaude/lint-rules/*.star "$TMP/.claude/lint-rules/"

cat > "$TMP/_setup.mdl" <<'EOF'
mdl 1;
create module Sales;
create module role Sales.User;
create module role Sales.Administrator;
EOF

run() { # file label
  local out; out="$(cd "$TMP" && mxcli -q exec "$1" -p "$MPR" 2>&1)" \
    && echo "ok   $2 (exec)" \
    || { echo "FAIL $2 (exec)"; echo "$out" | sed 's/^/    /'; fail=1; }
}
run "$TMP/_setup.mdl" setup
for name in "${ORDER[@]}"; do
  [[ -f "$SNIPPETS/$name.mdl" ]] || { echo "FAIL $name.mdl: in ORDER but missing"; fail=1; continue; }
  out="$(cd "$TMP" && mxcli -q check "$SNIPPETS/$name.mdl" -p "$MPR" --references 2>&1)" \
    || { echo "FAIL $name.mdl (references)"; echo "$out" | sed 's/^/    /'; fail=1; }
  run "$SNIPPETS/$name.mdl" "$name.mdl"
done

lint="$(cd "$TMP" && mxcli -q lint -p "$MPR" -m Sales 2>&1)"
summary="$(grep -E '^[0-9]+ issues' <<<"$lint" | tail -n 1)"
if grep -Eq ' 0 errors, 0 warnings' <<<"$summary" || grep -q 'No issues found' <<<"$lint"; then
  echo "ok   lint Sales${summary:+ ($summary)}"
else
  echo "FAIL lint Sales ($summary)"; echo "$lint" | sed 's/^/    /'; fail=1
fi
exit $fail
