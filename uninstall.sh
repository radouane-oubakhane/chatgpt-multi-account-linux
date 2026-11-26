#!/usr/bin/env bash
set -euo pipefail

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != --yes ) ]]; then
    printf 'Usage: %s [--yes]\n' "$0" >&2; exit 2
fi
printf 'This removes only the ChatGPT 2 launcher, desktop entry and custom icon.\n'
printf 'The secondary profile and original installation are retained.\n'
if [[ ${1:-} != --yes ]]; then
    read -r -p 'Continue? [y/N] ' answer
    [[ "$answer" = y || "$answer" = Y ]] || exit 0
fi
rm -f -- "$HOME/.local/bin/chatgpt-account2" \
    "$HOME/.local/share/applications/chatgpt-account2.desktop" \
    "$HOME/.local/share/icons/chatgpt-account2.png"
if command -v update-desktop-database >/dev/null 2>&1 && [[ -d "$HOME/.local/share/applications" ]]; then
    update-desktop-database "$HOME/.local/share/applications" || true
fi
printf 'Launcher removed. Secondary data remains at %s/.chatgpt-account2\n' "$HOME"
