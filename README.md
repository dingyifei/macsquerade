# macsquerade

**Disguise your Mac's MAC — and its IP TTL — from the command line (or the menu bar).**

`macsquerade` is a single, dependency-free bash script for macOS that spoofs your
Wi‑Fi MAC address and tweaks the IP TTL / IPv6 hop limit. It works as a plain CLI, an
interactive menu, or a [SwiftBar](https://github.com/swiftbar/SwiftBar) menu-bar plugin
with native GUI dialogs — no Terminal required.

> ⚠️ **Use responsibly.** Changing your MAC address or TTL may violate the terms of
> service of a network or carrier, or local law. Only use this on networks you own or
> are authorized to use. See [Legal / responsible use](#legal--responsible-use).

## What it does

- **Random MAC** — generates a valid, macOS-accepted MAC (unicast + locally-administered).
- **Vendor-style MAC** — random MAC using a real vendor OUI prefix (looks like a real device).
- **Custom MAC** — set a MAC you specify, with validation.
- **Restore factory MAC** — revert to the original hardware address (no reboot needed).
- **IP TTL / hop limit** — set the IPv4 TTL (`net.inet.ip.ttl`) and IPv6 hop limit
  (`net.inet6.ip6.hlim`) together; e.g. `65` to defeat carrier hotspot/tethering detection.

## Requirements

- macOS (tested on Apple Silicon, macOS 26; works on Intel too).
- `bash` and standard system tools (`networksetup`, `ifconfig`, `sysctl`, `osascript`) — all preinstalled.
- Optional: [SwiftBar](https://github.com/swiftbar/SwiftBar) for the menu-bar plugin
  (`brew install --cask swiftbar`).

## Install

```bash
git clone https://github.com/dingyifei/macsquerade.git
cd macsquerade
./install.sh              # puts `macsquerade` on your PATH
# or:
./install.sh --swiftbar   # also installs the SwiftBar menu-bar plugin
```

`install.sh` symlinks the script into `~/.local/bin` (if it's on your `$PATH`) or
`/usr/local/bin` otherwise. It's idempotent — re-run it any time. Uninstall with
`./uninstall.sh` (add `--purge` to also delete cached-MAC state).

## Using it without SwiftBar (just the CLI)

You don't need SwiftBar at all — the full CLI and interactive menu work standalone.
Running `./install.sh` with no flags simply puts `macsquerade` on your `$PATH`; then:

```bash
# Interactive menu (MAC + TTL)
macsquerade

# MAC
macsquerade mac --random               # random, most-compatible MAC
macsquerade mac --random --vendor      # random MAC with a real vendor OUI prefix
macsquerade mac --set 02:11:22:33:44:55  # a specific MAC
macsquerade mac --set                  # prompt for a MAC, then set it
macsquerade mac --stock                # restore the factory MAC
macsquerade mac --show                 # show interface + current/factory/original MACs

# TTL (IPv4 + IPv6 together)
macsquerade ttl 65                     # e.g. 65 for hotspot/tethering bypass
macsquerade ttl --show
macsquerade ttl --stock                # back to 64

# Native GUI dialogs instead of a terminal prompt (what SwiftBar uses)
macsquerade mac --random --gui
```

You'll be prompted for `sudo` once per action (changing a MAC or TTL needs root).

## SwiftBar menu-bar plugin

With `./install.sh --swiftbar`, macsquerade appears in the menu bar as an antenna icon.
A `*` next to it means your MAC is spoofed or your TTL differs from the stock `64`.

The menu shows the current interface, MAC, factory MAC, and IPv4 TTL, and offers
one-click actions — **Random MAC**, **Random MAC (vendor)**, **Set custom MAC…**,
**Restore stock MAC**, and TTL toggles. The MAC actions use native macOS dialogs (a
password prompt, a confirm/apply dialog, and a notification on success) so **nothing
opens a Terminal**. Status refreshes about once a minute.

(Install SwiftBar first: `brew install --cask swiftbar`, then reload it after installing
the plugin.)

## How it works & caveats

- **MAC timing.** macOS only accepts a new Wi‑Fi MAC in the brief window right after the
  interface powers on, before it associates to an access point. macsquerade toggles
  Wi‑Fi power off→on and runs `ifconfig … ether` immediately after, with `sudo`
  pre-authenticated so a password prompt can't inject a delay. Setting it while
  connected fails with `Can't assign requested address`.
- **Valid addresses.** macOS requires the first octet to be **unicast** (lowest bit 0)
  and **locally-administered** (second-lowest bit 1) — i.e. the second hex digit is one
  of `2, 6, a, e`. `--random` enforces this automatically; `--vendor` uses real OUIs,
  which macOS may sometimes reject (that's the trade-off for looking like a real device).
- **Not persistent.** A reboot restores the factory MAC and the stock TTL (64). Re-run
  after rebooting.
- **Private Wi‑Fi Address.** macOS's per-network "Private Wi‑Fi Address" feature can
  re-override a manual MAC when the interface re-associates. If your spoof reverts, turn
  it off for that network in **System Settings → Wi‑Fi → (network) → Details**.
- **Why TTL 65?** Carriers detect tethering partly by TTL: a phone using data directly
  sends at 64. When you tether, packets from your laptop leave at 65, the phone
  decrements them to 64, and the carrier sees the expected 64 — masking the hop.

## State & files

- Cached original MAC (so `--stock` works without a reboot):
  `${XDG_STATE_HOME:-$HOME/.local/state}/macsquerade/<iface>.original`
- SwiftBar plugin symlink:
  `~/Library/Application Support/SwiftBar/Plugins/macsquerade.1m.sh`

## Uninstall

```bash
./uninstall.sh            # remove PATH symlink + SwiftBar plugin
./uninstall.sh --purge    # also delete cached-MAC state
```

## Legal / responsible use

MAC address spoofing and TTL manipulation can violate the acceptable-use policies or
terms of service of networks and carriers, and may be restricted by law in your
jurisdiction. This tool is provided for privacy research, testing, and use on networks
you own or are explicitly authorized to use. You are responsible for how you use it. The
software is provided "as is", without warranty of any kind (see [LICENSE](LICENSE)).

## License

[MIT](LICENSE) © 2026 Yifei Ding
