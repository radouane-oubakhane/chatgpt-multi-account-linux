#!/usr/bin/env bash
set -euo pipefail
umask 077

# Defaults match the official Ubuntu package. Overrides are useful for testing.
APP_BIN=${CHATGPT_BIN:-/usr/bin/chatgpt}
SOURCE_ICON=${CHATGPT_ICON:-/usr/lib/chatgpt/resources/icon-chatgpt.png}
PROFILE="$HOME/.chatgpt-account2"
LAUNCHER="$HOME/.local/bin/chatgpt-account2"
ICON="$HOME/.local/share/icons/chatgpt-account2.png"
DESKTOP="$HOME/.local/share/applications/chatgpt-account2.desktop"

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[[ -x "$APP_BIN" && "$APP_BIN" = /* ]] || fail 'ChatGPT executable not found. Install the official desktop package first.'
[[ -r "$SOURCE_ICON" ]] || fail 'Original application icon not found. Check the package installation.'
if command -v magick >/dev/null 2>&1; then
    IM=magick
elif command -v convert >/dev/null 2>&1; then
    IM=convert
else
    fail 'ImageMagick is required. On Ubuntu: sudo apt install imagemagick'
fi
# Desktop-entry quoting below assumes a conventional absolute home path.
[[ "$HOME" = /* && "$HOME" != *[\"\`\$\\%]* && "$HOME" != *$'\n'* && "$HOME" != *$'\r'* ]] || fail 'Unsupported home directory path.'
for target in "$LAUNCHER" "$ICON" "$DESKTOP"; do
    [[ ! -e "$target" && ! -L "$target" ]] || fail "Already exists: $target. Existing files were not overwritten."
done
[[ ! -L "$PROFILE" ]] || fail 'Secondary profile must not be a symlink.'
for dir in codex config cache data; do
    [[ ! -L "$PROFILE/$dir" ]] || fail "Profile subdirectory must not be a symlink: $dir"
done

mkdir -p "$PROFILE"/{codex,config,cache,data}
chmod 700 "$PROFILE" "$PROFILE"/{codex,config,cache,data}
mkdir -p "$(dirname "$LAUNCHER")" "$(dirname "$ICON")" "$(dirname "$DESKTOP")"

# Generate all outputs first, before installing any launcher files.
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
{
    printf '#!/usr/bin/env bash\nset -euo pipefail\n'
    printf 'APP_BIN=%q\n' "$APP_BIN"
    cat <<'LAUNCH'
PROFILE="$HOME/.chatgpt-account2"
export CODEX_HOME="$PROFILE/codex"
export CODEX_ELECTRON_USER_DATA_PATH="$PROFILE/data"
export XDG_CONFIG_HOME="$PROFILE/config"
export XDG_CACHE_HOME="$PROFILE/cache"
export XDG_DATA_HOME="$PROFILE/data"
exec "$APP_BIN" \
    --user-data-dir="$PROFILE/data" \
    --class=chatgpt-account2 \
    "$@"
LAUNCH
} > "$TMP/launcher"

# Invert the luminance of the official icon while flattening most shading.
# Preserve the alpha channel and use PNG32 for predictable transparency.
"$IM" "$SOURCE_ICON" -colorspace Gray -channel RGB -level 42%,80% \
    -negate +channel -colorspace sRGB "PNG32:$TMP/icon.png"

cat > "$TMP/desktop" <<DESKTOP_ENTRY
[Desktop Entry]
Version=1.0
Name=ChatGPT 2
Comment=ChatGPT secondary account
Exec="$LAUNCHER"
Icon=$ICON
Terminal=false
Type=Application
Categories=Utility;Office;
StartupNotify=true
StartupWMClass=chatgpt-account2
DBusActivatable=false
DESKTOP_ENTRY

if command -v desktop-file-validate >/dev/null 2>&1; then
    cp "$TMP/desktop" "$TMP/chatgpt-account2.desktop"
    desktop-file-validate "$TMP/chatgpt-account2.desktop"
fi
install -m 700 "$TMP/launcher" "$LAUNCHER"
install -m 644 "$TMP/icon.png" "$ICON"
install -m 644 "$TMP/desktop" "$DESKTOP"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$(dirname "$DESKTOP")" || printf 'Warning: desktop database refresh failed; the launcher files still exist.\n' >&2
fi
printf '\nInstalled ChatGPT 2. Search for it in your applications menu.\n'
printf 'Sign in to a different account only after confirming it opens a separate profile.\n'
printf 'Your existing ChatGPT installation was not modified.\n'
