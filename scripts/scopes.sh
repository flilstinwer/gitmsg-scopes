#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
config="$root/config/commit_scopes.toml"

usage() {
  printf 'usage: %s list\n' "${0##*/}"
  printf 'usage: %s show <scope>\n' "${0##*/}"
  printf 'usage: %s types\n' "${0##*/}"
}

list_scopes() {
  awk '
    $0 == "[scopes]" { in_scopes = 1; next }
    substr($0, 1, 1) == "[" { in_scopes = 0 }
    in_scopes && index($0, "=") > 0 { print }
  ' "$config"
}

show_scope() {
  local scope=$1
  awk -v target="$scope" '
    $0 == "[scopes]" { in_scopes = 1; next }
    substr($0, 1, 1) == "[" { in_scopes = 0 }
    in_scopes && index($0, target " =") == 1 { print; found = 1 }
    END { if (!found) exit 1 }
  ' "$config"
}

list_types() {
  awk '
    $0 == "[types]" { in_types = 1; next }
    substr($0, 1, 1) == "[" { in_types = 0 }
    in_types && index($0, "names") == 1 { print }
  ' "$config"
}

case ${1:-} in
  list)
    list_scopes
    ;;
  show)
    [[ ${2:-} ]] || {
      usage >&2
      exit 2
    }
    show_scope "$2" || {
      printf 'unknown scope: %s\n' "$2" >&2
      exit 1
    }
    ;;
  types)
    list_types
    ;;
  -h|--help)
    usage
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
