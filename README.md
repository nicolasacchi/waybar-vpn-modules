# waybar-vpn-modules

A small set of [Waybar](https://github.com/Alexays/Waybar) custom modules for
Sway/Wayland that surface what the built-in modules can't:

| Module | Script | Shows |
| --- | --- | --- |
| **Proton VPN** | `scripts/vpn.sh` + `scripts/protonvpn-menu.sh` | Connection state + server, **clickable** server picker (type / country / P2P) |
| **Tailscale** | `scripts/tailscale.sh` | Up/down state, active exit node, online peer count |
| **Memory pressure** | `scripts/mempressure.sh` | Linux PSI `full avg10` — the direct "am I thrashing right now?" signal |

All scripts emit Waybar's `return-type: "json"` format (`{text, tooltip, class}`)
so state changes drive CSS classes for coloring.

## Why

`free`/the built-in `memory` module tell you RAM is full, but not whether the
kernel is actually *stalling* on it. The PSI module reads
`/proc/pressure/memory` and shows the percentage of the last 10s that **every**
task was blocked waiting on memory — which is what you actually feel as a
freeze. The VPN modules give an at-a-glance "is my traffic protected?" plus a
one-click way to switch Proton servers without a GUI.

## Dependencies

- `waybar`
- **Proton VPN module:** the official [`proton-vpn-cli`](https://protonvpn.com/support/linux-vpn-tool/)
  (provides the `protonvpn` command) connecting via NetworkManager, plus
  [`wofi`](https://hg.sr.ht/~scoopta/wofi) for the picker and `notify-send`
  (any notification daemon) for feedback.
- **Tailscale module:** `tailscale` + `python3`.
- **Memory-pressure module:** a kernel with PSI enabled
  (`CONFIG_PSI=y`, i.e. `/proc/pressure/memory` exists) + `awk`.

## Install

```sh
git clone https://github.com/nicolasacchi/waybar-vpn-modules.git
install -m755 waybar-vpn-modules/scripts/*.sh ~/.config/waybar/
```

Then add the module definitions from [`examples/config.jsonc`](examples/config.jsonc)
to your `~/.config/waybar/config`, list them in `modules-right` (or wherever you
like), and append the rules from [`examples/style.css`](examples/style.css) to
your `~/.config/waybar/style.css`. Reload Waybar:

```sh
killall -SIGUSR2 waybar
```

## How detection works

- **Proton VPN** — considered connected when an active NetworkManager connection
  name starts with `ProtonVPN` (these run as WireGuard on `proton0`). The server
  label (e.g. `IT#25`) is taken from that connection name.
- **Tailscale** — `tailscale status --json` → `BackendState == "Running"`. The
  active exit node, if any, is the peer with `ExitNode: true`.
- **Memory pressure** — parses the `full avg10/avg60/avg300` line of
  `/proc/pressure/memory`.

## The Proton picker

Left-click the Proton module to open a `wofi` menu:

```
🌍 Fastest   🗺 Choose country…   🛡 Secure Core   ↔ P2P   🧅 Tor   🎲 Random   ⏻ Disconnect
```

`Choose country…` lists every country Proton has servers in, then offers a
**Fastest / P2P** sub-step so you can do "fastest P2P server in Italy" in two
clicks. Right-click the module to disconnect.

## License

MIT — see [LICENSE](LICENSE).
