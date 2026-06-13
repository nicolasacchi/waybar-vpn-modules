#!/usr/bin/env bash
# Waybar on-click picker for Proton VPN.
# Left-click this from the custom/vpn module: choose a connection type or a
# country, then (re)connect via the official `protonvpn` CLI. Menu = wofi.
set -uo pipefail
export PATH="/usr/bin:/usr/local/bin:$PATH"

menu()   { wofi --dmenu --insensitive --prompt "$1" --width 380 --height 420; }
notify() { command -v notify-send >/dev/null && notify-send -a "Proton VPN" "$@"; }

choice=$(printf '%s\n' \
  "🌍  Fastest (auto)" \
  "🗺  Choose country…" \
  "🛡  Secure Core (fastest)" \
  "↔  P2P (fastest)" \
  "🧅  Tor (fastest)" \
  "🎲  Random" \
  "⏻  Disconnect" \
  | menu "Proton VPN") || exit 0

case "$choice" in
  *Fastest*)    cmd=(protonvpn connect) ;;
  *country*)
      cc=$(protonvpn countries list 2>/dev/null \
            | awk 'NF>=2 && $NF ~ /^[A-Z]{2}$/ {code=$NF; $NF=""; sub(/[ \t]+$/,""); printf "%s (%s)\n", $0, code}' \
            | menu "Country") || exit 0
      code=${cc##*\(}; code=${code%\)}
      [ -n "$code" ] || exit 0
      feat=$(printf '%s\n' \
        "🌍  Fastest (standard)" \
        "↔  P2P" \
        | menu "$code — type") || exit 0
      case "$feat" in
        *P2P*) cmd=(protonvpn connect --country "$code" --p2p) ;;
        *)     cmd=(protonvpn connect --country "$code") ;;
      esac ;;
  *Secure*)     cmd=(protonvpn connect --securecore) ;;
  *P2P*)        cmd=(protonvpn connect --p2p) ;;
  *Tor*)        cmd=(protonvpn connect --tor) ;;
  *Random*)     cmd=(protonvpn connect --random) ;;
  *Disconnect*) cmd=(protonvpn disconnect) ;;
  *) exit 0 ;;
esac

notify "Working…" "${cmd[*]#protonvpn }"
if out=$("${cmd[@]}" 2>&1); then
  notify "Done" "$(printf '%s' "$out" | tail -n1)"
else
  notify -u critical "Failed" "$(printf '%s' "$out" | tail -n3)"
fi
