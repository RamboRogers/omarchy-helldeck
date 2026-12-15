# HellDeck for Omarchy

See your Elgato Stream Deck MK.2 and four Helldivers 2 loadout slots in the Omarchy bar. Click the controller to check game focus, see whether input is paused, or start and stop HellDeck.

![HellDeck popup on Omarchy with a connected MK.2 and paused input](preview.png)

## Installation

Use Omarchy with Quickshell, Hyprland and a systemd user session. Tested on Omarchy 4.6.1 on x86-64 Linux. The widget uses Bash and GNU coreutils.

### Build the controller first

This widget runs the separate HellDeck controller. Build [HellDeck 0.2.0 at commit `ce4b442`](https://github.com/RamboRogers/helldeck/tree/ce4b4428a142c317a2c5272825a5ec8edcb605e3) from source so you can inspect exactly what will run. Install the [host packages](https://github.com/RamboRogers/helldeck/blob/ce4b4428a142c317a2c5272825a5ec8edcb605e3/README.md#1-host-packages-arch--omarchy) including `rust`, `base-devel` and `pkgconf`. Stop an existing controller before upgrading.

Run these commands in a fresh directory. The checkout pins the controller, launcher and installer together. Cargo uses the committed lockfile and vendored dependencies offline.

```sh
git clone --no-checkout https://github.com/RamboRogers/helldeck.git helldeck &&
  cd helldeck &&
  git checkout --detach ce4b4428a142c317a2c5272825a5ec8edcb605e3 &&
  cargo build --release --frozen &&
  ./tools/install-desktop &&
  ~/.local/bin/helldeck status --json
```

Check [MK.2 and virtual keyboard permissions](https://github.com/RamboRogers/helldeck/blob/ce4b4428a142c317a2c5272825a5ec8edcb605e3/README.md#3-check-your-deck--permissions) before starting. The widget trusts your locally installed commands. If you replace them, review the new source before enabling the widget.

### Add the widget to the bar

```sh
omarchy plugin add https://github.com/RamboRogers/omarchy-helldeck --enable
```

## Use

Click **Start HellDeck** to launch the controller paused. Only the physical deck can arm input. **Wait game** means the deck is armed and waiting for the game to regain focus. **Live** indicates armed input with game focus. The bar reflects the last poll. Always check the deck before pressing a key.

**Off** means there is no responsive controller. Stop the service before running **Diagnostics**, which checks the deck and virtual keyboard permissions. If the widget offers **Retry**, check that both `helldeck` and `helldeck-launch` are installed under `~/.local/bin`.

In Omarchy's bar settings you can hide the status label or loadout and adjust polling from 1 to 60 seconds. The default is 3 seconds, or 1 second while the popup is open.

## What runs

The widget reads local status through the HellDeck CLI. Each command returns up to 8 KiB of combined output. Status checks time out after 3 seconds and user actions after 10 seconds, with a 1-second grace period before forced termination. On request it runs the desktop launcher, stops `helldeck.service` with user-level systemctl, or displays local doctor output. The separate controller handles USB, screen capture for manual Sync, and virtual keyboard input. The widget never changes device permissions, downloads a backend, or sends your loadout over the network.

## Removal

```sh
omarchy plugin remove io.github.ramborogers.helldeck
```

This leaves the controller installed. See [HellDeck removal](https://github.com/RamboRogers/helldeck#removal) to uninstall it too.

## License

[Apache License 2.0](LICENSE) · Matthew Rogers · [@matthewrogers](https://x.com/matthewrogers)

Independent community project. No affiliation with Arrowhead, Sony or Elgato.
