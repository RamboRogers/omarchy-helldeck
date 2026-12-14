# HellDeck for Omarchy

See your Elgato Stream Deck MK.2 and four Helldivers 2 loadout slots in the Omarchy bar. Click the controller to check game focus, see whether input is paused, or start and stop HellDeck.

![HellDeck popup on Omarchy with a connected MK.2 and paused input](preview.png)

## Installation

1. Use Omarchy with Quickshell, Hyprland and a systemd user session. Tested on Omarchy 4.6.1 on x86-64 Linux.
2. [Install HellDeck 0.2.0 or newer](https://github.com/RamboRogers/helldeck#setup) separately, including its desktop installer. Verify that `~/.local/bin/helldeck status --json` works. Hardware use requires the MK.2 and the device access described in HellDeck's setup instructions.
3. Add the widget to the right side of the bar.

```sh
omarchy plugin add https://github.com/RamboRogers/omarchy-helldeck --enable
```

## Use

Click **Start HellDeck** to launch the controller paused. Only the physical deck can arm input. **Wait game** means the deck is armed and waiting for the game to regain focus. **Live** indicates armed input with game focus. The bar reflects the last poll. Always check the deck before pressing a key.

**Off** means there is no responsive controller. Stop the service before running **Diagnostics**, which checks the deck and virtual keyboard permissions. If the widget offers **Retry**, check that both `helldeck` and `helldeck-launch` are installed under `~/.local/bin`.

In Omarchy's bar settings you can hide the status label or loadout and adjust polling from 1 to 60 seconds. The default is 3 seconds, or 1 second while the popup is open.

## What runs

The widget reads local status through the HellDeck CLI. On request it runs the desktop launcher, stops `helldeck.service` with user-level systemctl, or displays local doctor output. The separate controller handles USB, screen capture for manual Sync, and virtual keyboard input. The widget never changes device permissions, downloads a backend, or sends your loadout over the network.

## Removal

```sh
omarchy plugin remove io.github.ramborogers.helldeck
```

This leaves the controller installed. See [HellDeck removal](https://github.com/RamboRogers/helldeck#removal) to uninstall it too.

## License

[Apache License 2.0](LICENSE) · Matthew Rogers · [@matthewrogers](https://x.com/matthewrogers)

Independent community project. No affiliation with Arrowhead, Sony or Elgato.
