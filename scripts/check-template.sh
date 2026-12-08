#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
template="$root/.gitmessage"
scopes="$root/config/commit_scopes.toml"

fail() {
  printf 'check failed: %s\n' "$1" >&2
  exit 1
}

[[ -f $template ]] || fail 'missing .gitmessage'
[[ -f $scopes ]] || fail 'missing commit_scopes.toml'

header=$(head -n 1 "$template")
[[ $header == '# <type>(<scope>): <summary>' ]] || fail 'unexpected template header'

grep -q '^# Types:' "$template" || fail 'missing type hint'
grep -q '^# Scopes:' "$template" || fail 'missing scope hint'
grep -q '^# Subject:' "$template" || fail 'missing subject hint'
grep -q '^# Body:' "$template" || fail 'missing body hint'
grep -q '^# Footer:' "$template" || fail 'missing footer hint'

grep -qxF '[template]' "$scopes" || fail 'missing template table'
grep -qxF '[types]' "$scopes" || fail 'missing types table'
grep -qxF '[scopes]' "$scopes" || fail 'missing scopes table'
grep -qxF '[validation]' "$scopes" || fail 'missing validation table'
grep -qxF '[examples]' "$scopes" || fail 'missing examples table'
grep -q '^max_subject_length = 72$' "$scopes" || fail 'subject width changed'

if command -v python3 >/dev/null 2>&1; then
  python3 - "$scopes" <<'PY'
import sys
from pathlib import Path

try:
    import tomllib
except ModuleNotFoundError:
    sys.exit(0)

path = Path(sys.argv[1])
data = tomllib.loads(path.read_text(encoding='utf-8'))
required = ('template', 'types', 'scopes', 'validation', 'examples')
missing = [key for key in required if key not in data]
if missing:
    raise SystemExit('missing tables: ' + ', '.join(missing))
if not data['template'].get('path'):
    raise SystemExit('template path is empty')
if not data['scopes']:
    raise SystemExit('scope table is empty')
PY
fi

printf 'template checks passed\n'
