# Rosé Pine Dawn

The 28 px theme is bundled in `.local/share/icons/BreezeX-RosePineDawn-Linux`. Copy that folder into `~/.local/share/icons/` with symlinks preserved before loading the Hyprland configuration.

To apply it to the current session, run

```sh
gsettings set org.gnome.desktop.interface cursor-theme BreezeX-RosePineDawn-Linux
gsettings set org.gnome.desktop.interface cursor-size 28
hyprctl setcursor BreezeX-RosePineDawn-Linux 28
```

Bundled from [Rosé Pine cursors v1.1.0](https://github.com/rose-pine/cursors/releases/tag/v1.1.0). The source archive is included at the repository root. The previous Oreo theme remains available as an alternative with its source in `cursor-source/`.
