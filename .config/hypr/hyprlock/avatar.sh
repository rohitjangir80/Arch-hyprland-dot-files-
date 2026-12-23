#!/usr/bin/env bash
# Keep personal images outside the dotfiles repository.
photo=$1
photo=${photo#file://}
[[ -f $photo ]] || photo=$HOME/.face
[[ -f $photo ]] || photo=/var/lib/AccountsService/icons/$USER
target=$HOME/.cache/jangir-lock-avatar.png
[[ -f $photo ]] || exit 0
umask 077
mkdir -p "$HOME/.cache"
tmp=$(mktemp "$target.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT
magick "$photo" -auto-orient -thumbnail '220x220^' -gravity center -extent 220x220 "png:$tmp" && mv "$tmp" "$target"
