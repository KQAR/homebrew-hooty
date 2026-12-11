# homebrew-hooty

Homebrew tap for **Hooty** — drive the coding agents on your Mac from your phone.

```sh
brew install --cask KQAR/hooty/hooty
```

That is the whole install: `Hooty.app` lives in the menu bar and is the daemon. Open it, then
**Pairing code…** from its menu, and scan the code with Hooty on your phone.

The cask is named through the tap rather than tapped first. `brew install` taps on demand for
a fully-qualified name, and Homebrew 7 refuses to load a cask from a tap it was not told to
trust — naming it in full is that permission, and `brew trust KQAR/hooty` once is the only
other way.

The disk image is also on the [releases page](https://github.com/KQAR/homebrew-hooty/releases/latest)
for a Mac without Homebrew.

## Upgrading and removing

The app updates itself (Sparkle), so `brew upgrade` leaves it alone unless asked:
`brew upgrade --cask --greedy hooty` replaces it; quit it from its menu first, which the
cask's `uninstall quit:` does for you.

Uninstalling leaves `~/.hooty` — the host key, the phones' enrolments, the tunnel key — in
place, because throwing it away means pairing every phone again. `brew uninstall --zap
--cask hooty` is the deliberate way to take it with you.

## What it does

The daemon attaches to the [Herdr](https://herdr.dev), Orca and Rex sessions already running
on your machine and offers them to the phone over a pinned QUIC link on `udp/51820`. It never
starts a session of its own, and there is no cloud hop: the phone talks to your machine, over
your LAN, over Tailscale, or through Hooty's own tunnel when you turn it on. Pairing is a QR —
a single-use 60-second token plus the host key fingerprint — and a phone is taken back with
**Revoke** in the app's menu.

## Requirements

- macOS 26 or newer, Apple silicon. An Intel Mac is refused out loud.
- Herdr, Orca or Rex, if you want panes — a machine with none still pairs and still answers.

## Notes

Hooty is closed source, so this tap ships a prebuilt, Developer ID-signed and notarised app
rather than a source build.

Until 0.0.47 this tap also carried `hooty-server`, the daemon as a CLI, with an `install.sh`
for Macs without Homebrew, and the `coda` / `coda-server` names from before the rename. They
are gone: the app is the one way Hooty ships.
