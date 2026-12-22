#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
if [[ ${1:-} == --dry-run ]]; then
    cat packages.txt
    cat install-paths.txt
    exit 0
fi
if [[ $EUID == 0 ]]; then
    echo "Run as your desktop user. Pacman will request sudo." >&2
    exit 1
fi
case "${1:-}" in
    --restore) exec python3 setup.py --restore "${2:?Supply the backup directory}" ;;
    --config-only) exec python3 setup.py ;;
    "") ;;
    *) echo "Usage: ./install.sh [--dry-run | --config-only | --restore BACKUP]" >&2; exit 2 ;;
esac
[[ -f /etc/arch-release ]] || { echo "Requires Arch Linux"; exit 1; }
[[ -d .local/share/icons/BreezeX-RosePineDawn-Linux ]] || { echo "Use a full clone of the repository"; exit 1; }
read -r -p "Upgrade Arch packages and install desktop configs with backups? [y/N] " answer
[[ $answer == [Yy] ]] || exit 0
mapfile -t packages < <(tr ' ' '\n' < packages.txt | sed '/^$/d')
if pacman -Qq illogical-impulse-quickshell-git &>/dev/null; then
    mapfile -t packages < <(printf "%s\n" "${packages[@]}" | grep -vx quickshell)
fi
sudo pacman -Syu --needed "${packages[@]}"
exec python3 setup.py --deps
