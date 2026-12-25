#!/usr/bin/env bash
# Copy selected ZEN4 scripts and configuration files from the live machine.
#
# The originals are never modified. A file that may contain a credential is not
# copied: the script reports its line numbers without printing the values, then
# exits with status 1.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Each run uses a new directory, so nothing is left over from earlier runs.
target="$repo_root/files-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$target"

copied=0
rejected=0
missing=()

secret_pattern='(BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{16,}|AIza[A-Za-z0-9_-]{30,}|gsk_[A-Za-z0-9]{20,}|(password|passwd|secret|token|api_?key)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9_/+.-]{12,})'

copy_file() {
  local source="$1" relative="$2" lines
  if [[ ! -f "$source" || ! -r "$source" ]]; then
    missing+=("$source")
    return 0
  fi
  lines="$(grep -anEi -- "$secret_pattern" "$source" | cut -d: -f1 | paste -sd, - || true)"
  if [[ -n "$lines" ]]; then
    echo "POSSIBLE SECRET, not copied: $source (lines: $lines)"
    rejected=$((rejected + 1))
    return 0
  fi
  mkdir -p "$(dirname "$target/$relative")"
  cp -- "$source" "$target/$relative"
  copied=$((copied + 1))
}

copy_command() {
  local path
  path="$(command -v "$1" 2>/dev/null || true)"
  if [[ -z "$path" && -f "$HOME/.local/bin/$1" ]]; then
    path="$HOME/.local/bin/$1"
  fi
  if [[ -z "$path" ]]; then
    missing+=("$1")
    return 0
  fi
  copy_file "$path" "bin/$1"
}

for name in clipforge clipforge-ai clipforge-extract clipforge-view zen4-ram zen4-disco \
            gentoo-start-menu gentoo-power-action gentoo-calendar hypr-icon-restore-daemon thunar-dark; do
  copy_command "$name"
done

for name in zen4-bluetooth-menu.py zen4-bluetooth-agent.py zen4-bluetooth-status.py zen4_bluetooth_identity.py; do
  copy_file "$HOME/.config/waybar/scripts/$name" "waybar/scripts/$name"
done
copy_file "$HOME/.config/waybar/config" "waybar/config"
copy_file "$HOME/.config/waybar/style.css" "waybar/style.css"
copy_file "$HOME/.config/hypr/hyprland.conf" "hypr/hyprland.conf"
copy_file "$HOME/.config/hypr/clipforge.conf" "hypr/clipforge.conf"
copy_file /etc/sysctl.d/99-zen4-hardening.conf "etc/sysctl.d/99-zen4-hardening.conf"
copy_file /usr/local/sbin/zen4-recovery "sbin/zen4-recovery"

echo "Target directory: $target"
echo "Copied: $copied. Rejected as possible secrets: $rejected."
if ((${#missing[@]})); then
  echo "Missing or unreadable:"
  printf '  %s\n' "${missing[@]}"
fi
echo "Pattern matching cannot detect every secret. Review with: git diff --cached"
((rejected == 0))
