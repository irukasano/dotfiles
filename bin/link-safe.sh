#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 [--sudo] SOURCE DESTINATION" >&2
  exit 2
}

use_sudo=0
if [[ "${1:-}" == --sudo ]]; then
  use_sudo=1
  shift
fi
[[ $# == 2 ]] || usage

source_path=$(realpath -m -- "$1")
destination=$2
if [[ ! -e "$source_path" ]]; then
  echo "Error: symlink source does not exist: $source_path" >&2
  exit 1
fi
if [[ -L "$destination" ]]; then
  destination_target=$(readlink -f -- "$destination" || true)
  if [[ "$destination_target" == "$source_path" ]]; then
    exit 0
  fi
  echo "Warning: refusing to replace different symlink: $destination -> $(readlink -- "$destination")" >&2
  exit 1
elif [[ -e "$destination" ]]; then
  echo "Warning: refusing to replace existing path: $destination" >&2
  exit 1
fi

if (( use_sudo )); then
  sudo install -d "$(dirname -- "$destination")"
  sudo ln -s -- "$source_path" "$destination"
else
  mkdir -p -- "$(dirname -- "$destination")"
  ln -s -- "$source_path" "$destination"
fi
