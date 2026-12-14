#!/usr/bin/env bash
set -euo pipefail

if [[ ! -r /etc/os-release ]]; then
  echo "Error: /etc/os-release is unavailable; AlmaLinux 9 or 10 is required." >&2
  exit 1
fi
. /etc/os-release
version=${VERSION_ID:-}
major_version=${version%%.*}
if [[ "${ID:-}" != almalinux || ( "$major_version" != 9 && "$major_version" != 10 ) ]]; then
  echo "Error: this installer requires AlmaLinux 9 or 10." >&2
  exit 1
fi

forward_uid=$(id -u)
if [[ "$forward_uid" == 0 ]]; then
  echo "Error: run make as the development user, without sudo." >&2
  exit 1
fi

bin_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
forward_home="$HOME/.gnupg-forward"
forward_config="$forward_home/gpg.conf"
if [[ -L "$forward_home" || ( -e "$forward_home" && ! -d "$forward_home" ) ]]; then
  echo "Error: expected a directory at $forward_home." >&2
  exit 1
fi
if [[ -L "$forward_config" || ( -e "$forward_config" && ! -f "$forward_config" ) ]]; then
  echo "Error: expected a regular file at $forward_config." >&2
  exit 1
fi

if ! rpm -q gnupg2 >/dev/null 2>&1; then
  sudo dnf install -y gnupg2
fi

install -d -m 700 "$forward_home"
gpgconf --homedir "$forward_home" --create-socketdir
tmp_config=$(mktemp "$forward_home/gpg.conf.XXXXXX")
trap 'rm -f -- "$tmp_config"' EXIT
printf '%s\n' no-autostart > "$tmp_config"
chmod 600 "$tmp_config"
mv -fT -- "$tmp_config" "$forward_config"

"$bin_dir/link-safe.sh" "$bin_dir/gpg-forward" "$HOME/.local/bin/gpg-forward"
unit=gpg-forward-socketdir.service
"$bin_dir/link-safe.sh" "$bin_dir/../config/gpg-forward/$unit" "$HOME/.config/systemd/user/$unit"

if [[ "$(loginctl show-user "$forward_uid" --property=Linger --value)" != yes ]]; then
  sudo loginctl enable-linger "$forward_uid"
else
  echo "User lingering already enabled; skipping."
fi

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$forward_uid}"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
systemctl --user enable --now "$unit"
printf '\nRemote GnuPG agent socket:\n'
gpgconf --homedir "$forward_home" --list-dirs agent-socket
