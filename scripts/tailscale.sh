#!/usr/bin/env bash
# Waybar custom module: Tailscale status.
# Up = `tailscale status` BackendState == "Running". Shows the active exit
# node if one is in use. Emits Waybar JSON {text, tooltip, class}.
tailscale status --json 2>/dev/null | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print(json.dumps({"text": "\U0001F517 ts ?", "tooltip": "Tailscale: daemon not responding", "class": "disconnected"}))
    sys.exit(0)
st = d.get("BackendState", "")
me = d.get("Self", {}) or {}
ip = (me.get("TailscaleIPs") or ["?"])[0]
peers = d.get("Peer") or {}
online = sum(1 for p in peers.values() if p.get("Online"))
exit_name = None
for p in peers.values():
    if p.get("ExitNode"):
        exit_name = p.get("HostName") or (p.get("DNSName") or "").split(".")[0]
        break
if st == "Running":
    text = "\U0001F517 ts→%s" % exit_name if exit_name else "\U0001F517 ts"
    cls = "connected"
    tip = "Tailscale: Running\nThis device: %s\nOnline peers: %d" % (ip, online)
    if exit_name:
        tip += "\nExit node: %s" % exit_name
else:
    label = {"Stopped": "off", "NeedsLogin": "login", "NoState": "?"}.get(st, (st.lower() or "off"))
    text = "\U0001F517 ts %s" % label
    cls = "disconnected"
    tip = "Tailscale: %s" % (st or "stopped")
print(json.dumps({"text": text, "tooltip": tip, "class": cls}))
'
