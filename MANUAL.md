# Manual setup on Ubuntu

These steps assume the official ChatGPT application is already installed. No system application files are edited. Keep your original account signed in throughout testing.

## 1. Check the installation

```bash
command -v chatgpt
dpkg -l chatgpt
readlink -f /usr/bin/chatgpt
```

## 2. Create private secondary directories

```bash
mkdir -p "$HOME/.chatgpt-account2"/{codex,config,cache,data}
chmod 700 "$HOME/.chatgpt-account2" "$HOME/.chatgpt-account2"/{codex,config,cache,data}
```

The existing `~/.codex`, `~/.config/Codex` and cache directories are not targeted by these commands.

## 3. Test a second instance

Keep the original window open. In a terminal, run:

```bash
PROFILE="$HOME/.chatgpt-account2"
env \
    CODEX_HOME="$PROFILE/codex" \
    CODEX_ELECTRON_USER_DATA_PATH="$PROFILE/data" \
    XDG_CONFIG_HOME="$PROFILE/config" \
    XDG_CACHE_HOME="$PROFILE/cache" \
    XDG_DATA_HOME="$PROFILE/data" \
    /usr/bin/chatgpt \
    --user-data-dir="$PROFILE/data" \
    --class=chatgpt-account2
```

Only sign in to the second account after confirming a separate login window appears. If it opens the original account instead, stop. Check both accounts and their chat histories before continuing.

## 4. Create a launcher script

Use the following commands only for a new setup; they overwrite the named launcher if it already exists. If you already have a working secondary launcher, keep it or back it up first.

```bash
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/chatgpt-account2" <<'LAUNCH'
#!/usr/bin/env bash
PROFILE="$HOME/.chatgpt-account2"
export CODEX_HOME="$PROFILE/codex"
export CODEX_ELECTRON_USER_DATA_PATH="$PROFILE/data"
export XDG_CONFIG_HOME="$PROFILE/config"
export XDG_CACHE_HOME="$PROFILE/cache"
export XDG_DATA_HOME="$PROFILE/data"
exec /usr/bin/chatgpt --user-data-dir="$PROFILE/data" --class=chatgpt-account2 "$@"
LAUNCH
chmod 700 "$HOME/.local/bin/chatgpt-account2"
```

## 5. Generate a dark icon

```bash
command -v magick || command -v convert
```

If neither is present, run `sudo apt install imagemagick`. The following command uses the ImageMagick 6 executable `convert`; on ImageMagick 7, use `magick` instead.

```bash
mkdir -p "$HOME/.local/share/icons"
convert /usr/lib/chatgpt/resources/icon-chatgpt.png \
    -colorspace Gray -channel RGB -level 42%,80% \
    -negate +channel -colorspace sRGB \
    PNG32:"$HOME/.local/share/icons/chatgpt-account2.png"
xdg-open "$HOME/.local/share/icons/chatgpt-account2.png"
```

The transformation reduces gradients while reversing the logo and background, retaining transparency. It replaces only the named custom icon if it already exists. Results depend on the source artwork. To locate alternatives:

```bash
dpkg -L chatgpt | grep -Ei '\.(png|svg|ico|icns)$'
```

## 6. Add a desktop shortcut

For a new setup, create the desktop entry below. If it already exists, back it up before replacing it.

```bash
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/chatgpt-account2.desktop" <<DESKTOP
[Desktop Entry]
Version=1.0
Name=ChatGPT 2
Comment=ChatGPT secondary account
Exec="$HOME/.local/bin/chatgpt-account2"
Icon=$HOME/.local/share/icons/chatgpt-account2.png
Terminal=false
Type=Application
Categories=Utility;Office;
StartupNotify=true
StartupWMClass=chatgpt-account2
DBusActivatable=false
DESKTOP
chmod 644 "$HOME/.local/share/applications/chatgpt-account2.desktop"
if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$HOME/.local/share/applications"
fi
```

## 7. Verify

Search for ChatGPT 2 in the Ubuntu application menu. Add both launchers to Favorites, open them, and confirm each shows the correct account. Restart both normally and repeat the check. The system tray icon is not customized, and dock grouping depends on the desktop environment.

For removal and update instructions, see [README](README.md).
