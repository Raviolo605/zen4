#!/usr/bin/env bash
# Copia nel repository gli script e le configurazioni di ZEN4 presenti sulla macchina.
# Non modifica gli originali. Un file con un possibile segreto non viene copiato:
# lo script ne indica le righe, senza stampare il valore, e termina con errore.
set -euo pipefail

radice="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Ogni raccolta va in una cartella nuova, così non resta nulla di quelle precedenti.
dest="$radice/files-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$dest"

copiati=0
scartati=0
mancanti=()

schema='(BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{16,}|AIza[A-Za-z0-9_-]{30,}|gsk_[A-Za-z0-9]{20,}|(password|passwd|secret|token|api_?key)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9_/+.-]{12,})'

copia() {
  local origine="$1" relativo="$2" righe
  if [[ ! -f "$origine" || ! -r "$origine" ]]; then
    mancanti+=("$origine")
    return 0
  fi
  righe="$(grep -anEi -- "$schema" "$origine" | cut -d: -f1 | paste -sd, - || true)"
  if [[ -n "$righe" ]]; then
    echo "POSSIBILE SEGRETO, non copiato: $origine (righe: $righe)"
    scartati=$((scartati + 1))
    return 0
  fi
  mkdir -p "$(dirname "$dest/$relativo")"
  cp -- "$origine" "$dest/$relativo"
  copiati=$((copiati + 1))
}

comando() {
  local percorso
  percorso="$(command -v "$1" 2>/dev/null || true)"
  if [[ -z "$percorso" && -f "$HOME/.local/bin/$1" ]]; then
    percorso="$HOME/.local/bin/$1"
  fi
  if [[ -z "$percorso" ]]; then
    mancanti+=("$1")
    return 0
  fi
  copia "$percorso" "bin/$1"
}

for nome in clipforge clipforge-ai clipforge-extract clipforge-view zen4-ram zen4-disco \
            gentoo-start-menu gentoo-power-action gentoo-calendar hypr-icon-restore-daemon thunar-dark; do
  comando "$nome"
done

for f in zen4-bluetooth-menu.py zen4-bluetooth-agent.py zen4-bluetooth-status.py zen4_bluetooth_identity.py; do
  copia "$HOME/.config/waybar/scripts/$f" "waybar/scripts/$f"
done
copia "$HOME/.config/waybar/config" "waybar/config"
copia "$HOME/.config/waybar/style.css" "waybar/style.css"
copia "$HOME/.config/hypr/hyprland.conf" "hypr/hyprland.conf"
copia "$HOME/.config/hypr/clipforge.conf" "hypr/clipforge.conf"
copia /etc/sysctl.d/99-zen4-hardening.conf "etc/sysctl.d/99-zen4-hardening.conf"
copia /usr/local/sbin/zen4-recovery "sbin/zen4-recovery"

echo "Cartella: $dest"
echo "Copiati: $copiati. Scartati per possibili segreti: $scartati."
if ((${#mancanti[@]})); then
  echo "Non trovati o non leggibili:"
  printf '  %s\n' "${mancanti[@]}"
fi
echo "Il controllo non riconosce ogni segreto: prima del commit rileggi con git diff --cached"
((scartati == 0))
