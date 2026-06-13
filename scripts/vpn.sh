#!/usr/bin/env bash
# Waybar custom module: Proton VPN status via NetworkManager.
# Connected = an active NM connection whose name starts with "ProtonVPN"
# (these run as WireGuard on device proton0). Emits Waybar JSON.
line=$(nmcli -t -f NAME,TYPE,DEVICE connection show --active 2>/dev/null \
        | grep -E '^ProtonVPN' | head -n1)

if [ -n "$line" ]; then
    name=${line%%:*}              # e.g. "ProtonVPN IT#25"
    server=${name#ProtonVPN }     # e.g. "IT#25"
    printf '{"text":"🔒 %s","tooltip":"Proton VPN connected — %s","class":"connected"}\n' "$server" "$name"
else
    printf '{"text":"🔓 no VPN","tooltip":"Proton VPN not connected — traffic is NOT routed through Proton","class":"disconnected"}\n'
fi
