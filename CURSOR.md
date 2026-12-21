# Oreo Spark Blue

The 24 px theme is bundled in `.local/share/icons/oreo_spark_blue_cursors`. Copy that folder into `~/.local/share/icons/` with symlinks preserved before loading the Hyprland configuration.

To apply it to the current session, run

```sh
gsettings set org.gnome.desktop.interface cursor-theme oreo_spark_blue_cursors
gsettings set org.gnome.desktop.interface cursor-size 24
hyprctl setcursor oreo_spark_blue_cursors 24
```

The theme comes from Arch's oreo-cursors-bin 2025.10.27-1. The [upstream project](https://github.com/varlesh/oreo-cursors) artwork, build scripts, credits and license are in [cursor-source](cursor-source/).
