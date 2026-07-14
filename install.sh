#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
template_path="${script_dir}/.gitmessage"
scope_path="${script_dir}/config/commit_scopes.toml"

usage() {
  printf 'usage: %s [global|local]\n' "${0##*/}"
  printf 'Installs the commit template from this checkout.\n'
}

if [[ ${1:-} == '-h' || ${1:-} == '--help' ]]; then
  usage
  exit 0
fi

mode=${1:-global}
case $mode in
  global|local) ;;
  *)
    usage >&2
    exit 2
    ;;
esac

[[ -f $template_path ]] || { printf 'missing %s\n' "$template_path" >&2; exit 1; }
[[ -f $scope_path ]] || { printf 'missing %s\n' "$scope_path" >&2; exit 1; }

if [[ $mode == global ]]; then
  git config --global commit.template "$template_path"
else
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    printf 'not inside a git work tree\n' >&2
    exit 1
  }
  git config --local commit.template "$template_path"
fi

printf 'commit template set to %s\n' "$template_path"
printf 'scope hints: %s\n' "$scope_path"
