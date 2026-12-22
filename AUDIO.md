# Desktop audio and Screen Time

Install EasyEffects and the LSP plugins on Arch with `sudo pacman -S easyeffects lsp-plugins-lv2`. Copy the launcher and output preset from the matching paths under `.local` into your home directory. Back up any existing output preset first.

The launcher prefers a local installation under `~/.local/opt/eq/usr` and otherwise starts the system package. Hyprland starts EasyEffects on login. Load the preset once with `~/.local/bin/easyeffects -l output`. Use **Super + Alt + E** to open the combined player and equalizer. Select **Save** after adjusting the bands. Press **Super + Alt + A** to switch to the advanced view for preamp and custom presets.

**Super + Alt + T** opens the island’s Screen Time tab. The separate Quickshell tracker stores usage locally in `~/.local/share/screentime/usage.ini`.
