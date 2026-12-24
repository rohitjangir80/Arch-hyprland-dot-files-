<div align="center">

# jangir-Shell

**Arch Linux · Hyprland · Quickshell**

A desktop with a compact island, movable widgets and a music player with a live equalizer.

[Gallery](#gallery)　·　[Install](#install)　·　[Shortcuts](#keyboard-shortcuts)　·　[Audio](AUDIO.md)　·　[Downloads](#aria2-downloads)　·　[Restore](#restore)

![Twilight desktop with a mountain skyline, calendar, GPU meters and a rainbow audio visualizer](docs/images/twilight.webp)

</div>

## Gallery

### Inside the island

Press **Super + N** for controls. Tap the coffee cup to keep the screen awake during a presentation or a long read. Switch it off to resume idle locking and sleep.

| Quick controls | Planner |
| :---: | :---: |
| ![Lagoon toggles with brightness and volume sliders](docs/images/controls.webp) | ![Media controls and monthly calendar](docs/images/planner.webp) |
| Choose Lagoon, Rose Quartz, Graphite or Follow island in **Settings → Island → Control panel style**. | Check the calendar and manage tasks in the Planner tab. |

| Storage cleanup | Screen time |
| :---: | :---: |
| ![Rebuildable caches grouped by application and size](docs/images/cleanup.webp) | ![Daily screen time and minutes per app](docs/images/screen-time.webp) |
| Inspect cache sizes, select items and review them before clearing. | Press **Super + Alt + T** to see how your day breaks down by app. |

### Music and equalizer

Press **Super + A** to open the player. The record spins during playback and the waveform follows the music. Drag the top handle to move the panel, or double-click it to reset its position.

| Now playing | Advanced mixer |
| :---: | :---: |
| ![Vinyl artwork, playback controls and ten EQ bands](docs/images/music-player.webp) | ![Advanced EQ with preamp and custom presets](docs/images/equalizer.webp) |

Choose one of eight presets or adjust the ten bands and press **Save**. Use the tune icon or **Super + Alt + A** to switch views. See the [audio setup guide](AUDIO.md).

### Launcher and session menu

| Launch an app with **Super + D** | Lock, sleep or end your session |
| :---: | :---: |
| ![Application search with keyboard navigation](docs/images/launcher.webp) | ![Session menu with a reminder to check active downloads](docs/images/session.webp) |

### Make it yours

Press **Super + Shift + W** to browse wallpapers. Open **Settings** with **Super + I** for the dashboard, rotating CD and playback controls.

![Wallpaper picker with a curved row of landscape previews](docs/images/wallpapers.webp)

The desktop below uses the Orbit clock and a different widget layout. Both desktops were captured at 1920 × 1080. The installer starts with the [bundled wallpaper](.config/quickshell/jangir-Shell/assets/images/default_wallpaper.png). Adjust widget positions to fit your display.

![Orbit clock, calendar, GPU monitor and resource widgets](docs/images/desktop.webp)

## Install

Start with **Arch Linux on x86_64**, working graphics drivers, internet access and a regular user with sudo access. This installs a desktop on an existing OS. My setup uses Hyprland 0.57.2 with Lua configuration and a custom Quickshell build. The installer uses Arch's Quickshell package on a fresh system. A clean installation with that package has not been verified.

Save your work and run the following from a TTY or another desktop session. The installer replaces the managed configuration directories, including Hyprland and Fish. Review [the paths](install-paths.txt) first.

```bash
sudo pacman -Syu --needed git
git clone --depth 1 https://github.com/rohitjangir80/Arch-hyprland-dot-files-.git jangir-Shell
cd jangir-Shell
./install.sh --dry-run
./install.sh
```

Run the script **without sudo**. After confirmation it runs a full Arch upgrade, installs the [desktop packages](packages.txt), and uses uv for [Python dependencies](requirements.txt). Review pacman's prompts, especially if replacing an existing audio server. The package transaction needs sudo. Files in your home directory belong to you.

The script copies the desktop profile, cursor, terminal colors, Material Symbols font and audio preset. It preserves your current `monitors.lua` if present and otherwise lets Hyprland detect displays. It brings over the active shell and its companion tracker. The archive also contains other application profiles and an older shell that the installer skips.

### First session

1. Log out and select **Hyprland** in your login manager, or run `start-hyprland` from a TTY. The installer leaves your login manager, network setup and default shell under your control.
2. Move the pointer to the top center to reveal the island. Open **Time** to see usage. The tracker stores app names and durations locally in `~/.local/share/screentime/usage.ini`. Remove its startup entry in `~/.config/hypr/custom/execs.lua` to disable it on subsequent logins.
3. Run `~/.local/bin/easyeffects -l output` once to load the included audio preset. See [audio setup](AUDIO.md).
4. If you use Bluetooth or NetworkManager, make sure the appropriate service is running. The installer does not switch network managers. Optional video wallpapers need mpvpaper. GPU readings depend on hardware and drivers.

## Keyboard shortcuts
On supported ASUS laptops, install `asusctl` and `rog-control-center` and check that `asusd` is running. Hyprland starts the app in the background. Press the Armoury Crate key once to open the window and again to close it. The shortcut uses `XF86Launch3` on the TUF F15 FX507VV.

| Keys | Action |
| --- | --- |
| Armoury Crate (XF86Launch3) | Toggle the floating ROG Control Center window on ASUS laptops |
| Super + Return | Open a terminal |
| Super + I | Open or close Settings |
| Super + D | Toggle the Quickshell app launcher |
| Super + A | Open the music player and EQ |
| Super + N | Open controls |
| Super + Shift + W | Choose wallpaper |
| Super + Alt + T | Screen Time |
| Super + Alt + E | Toggle the same music panel |
| Super + Alt + A | Switch between the player and advanced EQ |

See [Hyprland shortcuts](.config/hypr/hyprland/keybinds.lua) and [custom shortcuts](.config/hypr/custom/keybinds.lua).

## Restore

Each install prints a unique backup directory under `~/.local/state/desktop-backups/`. From the checkout, pass that exact directory to the restore command. Replace the example name below.

```bash
./install.sh --restore "$HOME/.local/state/desktop-backups/desktop-EXAMPLE"
```

Restore moves the displaced configuration into the backup's `replaced/` directory and puts the old files back. Each backup can be restored once. Restart your session afterwards. Package upgrades, new packages, Python environments and usage history are outside the file rollback.

For an existing setup with all dependencies already installed, `./install.sh --config-only` copies the profile and creates a backup immediately. It expects the wallpaper Python environment at `~/.local/state/quickshell/.venv`. To update, review upstream changes with `git pull --ff-only` and rerun the installer. Local configuration edits are backed up, not merged.

## Troubleshooting

- **No shell** — Inspect `hyprctl configerrors` and `qs log -c jangir-Shell -t 80`. If no shell is running, launch `qs -c jangir-Shell` from a terminal to see startup errors.
- **No icons** — Run `fc-cache -f` and restart the session. See [cursor notes](CURSOR.md) for the bundled Rosé Pine Dawn theme.
- **Package conflicts** — Resolve the reported pacman conflict before retrying. The desktop file changes start after dependency installation.

## aria2 Downloads

The installer includes the GTK 3 panel and launcher. Install aria2, python-gobject and gtk3. The panel requires a running aria2 service with these settings in `~/.config/aria2/aria2.conf`. Generate a private value with `openssl rand -hex 32` and replace the placeholder locally.

```ini
enable-rpc=true
rpc-listen-all=false
rpc-listen-port=6800
rpc-secret=REPLACE_WITH_YOUR_PRIVATE_VALUE
```

After restarting aria2, register the handlers for your account.

```sh
update-desktop-database ~/.local/share/applications
xdg-mime default local.jangir.Downloads.desktop x-scheme-handler/magnet
xdg-mime default local.jangir.Downloads.desktop application/x-bittorrent
```

Open a magnet link or a local torrent file and click Download to queue it in `~/Downloads/Torrents`.

## Okular

The PDF reader uses Tidal Glass, a deep blue canvas and warm ivory paper. Press **F7** to open the compact sidebar. For original document colors, disable **Change colors** under **Settings → Configure Okular → Accessibility**.

## Credits

Based on [end-4's dots-hyprland](https://github.com/end-4/dots-hyprland) and [Quickshell](https://quickshell.org/). See the [shell license](.config/quickshell/jangir-Shell/LICENSE), [island license](.config/quickshell/jangir-Shell/modules/island/LICENSE) and [cursor license](.local/share/icons/BreezeX-RosePineDawn-Linux/LICENSE).
