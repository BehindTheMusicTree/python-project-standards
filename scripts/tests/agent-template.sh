#!/usr/bin/env bash
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/source"
cp "$root/copier.yml" "$tmp/source/"
cp -R "$root/template" "$tmp/source/"
copier copy --defaults --trust --data package_name=demo "$tmp/source" "$tmp/default" >/dev/null
[[ ! -e "$tmp/default/AGENTS.md" ]]
[[ -x "$tmp/default/scripts/check.sh" ]]
[[ -f "$tmp/default/src/demo/__init__.py" && -f "$tmp/default/tests/test_import.py" ]]
grep -qx 'uv sync --frozen' "$tmp/default/scripts/check.sh"
actionlint "$tmp/default/.github/workflows/ci.yml"
# A stub uv records the calls; it fails the pre-commit import only when asked to.
mkdir "$tmp/bin"
cat > "$tmp/bin/uv" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$UV_LOG"
[[ -z "${NO_PRE_COMMIT-}" || "$*" != *'import pre_commit'* ]]
STUB
printf '#!/usr/bin/env bash\nexit 0\n' > "$tmp/bin/pre-commit"
chmod +x "$tmp/bin/uv" "$tmp/bin/pre-commit"
touch "$tmp/default/uv.lock"
check() { : > "$tmp/uv.log"; UV_LOG="$tmp/uv.log" PATH="$tmp/bin:$PATH" bash "$tmp/default/scripts/check.sh" "$@" >/dev/null 2>&1; }
check
grep -q 'pre_commit run --all-files' "$tmp/uv.log"
grep -q -- 'python -P -m pytest' "$tmp/uv.log"
check lint
grep -q 'pre_commit run --all-files' "$tmp/uv.log"
if grep -q pytest "$tmp/uv.log"; then exit 1; fi
check test
grep -q -- 'python -P -m pytest' "$tmp/uv.log"
if grep -q pre_commit "$tmp/uv.log"; then exit 1; fi
for args in other '' 'lint test'; do
  rc=0
  if [[ -z "$args" ]]; then check '' || rc=$?; else
    # shellcheck disable=SC2086
    check $args || rc=$?
  fi
  [[ "$rc" == 2 && ! -s "$tmp/uv.log" ]]
done
# A global pre-commit binary must not stand in for the missing venv module.
if NO_PRE_COMMIT=1 check lint; then exit 1; fi
copier copy --defaults --trust --data package_name=demo --data 'uv_sync_args=--extra processing' "$tmp/source" "$tmp/extra" >/dev/null
[[ -x "$tmp/extra/scripts/check.sh" ]]
actionlint "$tmp/extra/.github/workflows/ci.yml"
[[ "$(grep -c 'uv-sync-args: "--extra processing"' "$tmp/extra/.github/workflows/ci.yml")" == 2 ]]
grep -qx 'uv sync --frozen --extra processing' "$tmp/extra/scripts/check.sh"
copier copy --defaults --trust --data package_name=demo --data agent_guidance=true "$tmp/source" "$tmp/enabled" >/dev/null
[[ -f "$tmp/enabled/AGENTS.md" && -f "$tmp/enabled/CLAUDE.md" ]]
python3 "$1" "$tmp/enabled"
actionlint "$tmp/enabled/.github/workflows/agent-drift.yml"
mkdir -p "$tmp/existing/.github/workflows"
printf 'existing agents\n' > "$tmp/existing/AGENTS.md"
printf 'existing claude\n' > "$tmp/existing/CLAUDE.md"
printf 'existing workflow\n' > "$tmp/existing/.github/workflows/agent-drift.yml"
copier copy --defaults --trust --overwrite --data package_name=demo --data agent_guidance=true "$tmp/source" "$tmp/existing" >/dev/null
[[ "$(cat "$tmp/existing/AGENTS.md")" == 'existing agents' ]]
[[ "$(cat "$tmp/existing/CLAUDE.md")" == 'existing claude' ]]
[[ "$(cat "$tmp/existing/.github/workflows/agent-drift.yml")" == 'existing workflow' ]]
