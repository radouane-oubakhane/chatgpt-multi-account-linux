#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
export HOME="$TMP/home with space"
mkdir -p "$HOME/.codex" "$HOME/.config/Codex"
printf original > "$HOME/.codex/sentinel"
printf original > "$HOME/.config/Codex/sentinel"
export CHATGPT_BIN="$TMP/mock-chatgpt"
export CHATGPT_ICON="$TMP/source.png"
cat > "$CHATGPT_BIN" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
P="$HOME/.chatgpt-account2"
[[ "$CODEX_HOME" = "$P/codex" ]]
[[ "$CODEX_ELECTRON_USER_DATA_PATH" = "$P/data" ]]
[[ "$XDG_CONFIG_HOME" = "$P/config" ]]
[[ "$XDG_CACHE_HOME" = "$P/cache" ]]
[[ "$XDG_DATA_HOME" = "$P/data" ]]
[[ "$1" = "--user-data-dir=$P/data" ]]
[[ "$2" = --class=chatgpt-account2 ]]
[[ "$3" = --test-argument ]]
printf secondary > "$P/data/sentinel"
MOCK
chmod 700 "$CHATGPT_BIN"
if command -v magick >/dev/null; then IM=magick; else IM=convert; fi
"$IM" -size 64x64 xc:none -fill white -draw 'roundrectangle 4,4 59,59 8,8' -fill black -draw 'circle 32,32 32,16' "PNG32:$CHATGPT_ICON"
for script in install.sh uninstall.sh tests/smoke.sh; do bash -n "$ROOT/$script"; done
bash "$ROOT/install.sh"
LAUNCHER="$HOME/.local/bin/chatgpt-account2"
ICON="$HOME/.local/share/icons/chatgpt-account2.png"
DESKTOP="$HOME/.local/share/applications/chatgpt-account2.desktop"
[[ -x "$LAUNCHER" && -s "$ICON" && -f "$DESKTOP" ]]
[[ $(stat -c '%a' "$HOME/.chatgpt-account2") = 700 ]]
[[ $(stat -c '%a' "$LAUNCHER") = 700 ]]
[[ $("$IM" "$ICON" -format '%[pixel:p{0,0}]' info:) == *',0)' ]]
grep -Fx "Exec=\"$LAUNCHER\"" "$DESKTOP"
grep -Fx "Icon=$ICON" "$DESKTOP"
"$LAUNCHER" --test-argument
before=$(sha256sum "$LAUNCHER" "$ICON" "$DESKTOP")
if bash "$ROOT/install.sh"; then echo 'ERROR: overwrite protection failed'; exit 1; fi
[[ "$before" = "$(sha256sum "$LAUNCHER" "$ICON" "$DESKTOP")" ]]
bash "$ROOT/uninstall.sh" --yes
[[ ! -e "$LAUNCHER" && ! -e "$ICON" && ! -e "$DESKTOP" ]]
[[ $(cat "$HOME/.chatgpt-account2/data/sentinel") = secondary ]]
[[ $(cat "$HOME/.codex/sentinel") = original ]]
[[ $(cat "$HOME/.config/Codex/sentinel") = original ]]
# Reinstall must retain the existing secondary profile.
bash "$ROOT/install.sh"
[[ $(cat "$HOME/.chatgpt-account2/data/sentinel") = secondary ]]
printf '\nPASS: mock setup, launch, overwrite protection, removal and reinstall.\n'
