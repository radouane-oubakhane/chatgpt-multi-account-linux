# ChatGPT Multi-Account for Linux

Run two independent ChatGPT desktop sessions on Ubuntu using a single installed application. Keep separate sign-ins and launch each account from its own application shortcut, with a dark icon for the second account.

> **Unofficial community workaround.** This repository is not affiliated with or endorsed by OpenAI. It does not contain or distribute the ChatGPT application or its logo. The custom icon is generated locally from the installed package. Multiple native instances are not guaranteed to remain supported after updates.

## Features

| | ChatGPT | ChatGPT 2 |
|---|---|---|
| Account | Original | Secondary |
| Profile | Existing | `~/.chatgpt-account2` |
| Launcher icon | Original | Dark, white logo |
| Executable | Shared | Shared |
| Updates | Shared | Shared |

No second installation is required. The original package and profile files are not deliberately modified by these scripts. The system tray icon remains unchanged. This is profile separation, not a security sandbox: both processes run as the same Linux user and may share OS services.

## Requirements

- Ubuntu with the official ChatGPT desktop `.deb` package already installed.
- Bash and ImageMagick (either `magick` or `convert`).
- A desktop environment that supports `.desktop` launchers; Ubuntu GNOME is the intended environment.
- Two ChatGPT accounts.

Check the package:

```bash
command -v chatgpt
dpkg -l chatgpt
```

Install ImageMagick if necessary:

```bash
sudo apt update
sudo apt install imagemagick
```

The scripts do not need `sudo`. The approach was confirmed on one Ubuntu installation of the official desktop application, but the packaged automation has not been tested against every application version, distribution, or desktop environment. The included tests use a mock executable, not the real ChatGPT service.

## Quick start

Download or clone this repository, enter its directory, and run:

```bash
bash install.sh
```

Keep the original ChatGPT window open. Press **Super**, search for **ChatGPT 2**, and launch it. Confirm that a separate login/profile appears before signing in with the second account. If the original account appears instead or no new window opens, stop and do not sign out of the original account.

After logging in, check that both windows show different accounts and conversation histories. Right-click each application in the application menu and choose **Add to Favorites**. Close both normally, relaunch them, and verify that the sessions remain separate.

If you already created a launcher manually at the same paths, the installer refuses to overwrite it. You can continue using your existing setup; reinstalling is unnecessary.

## Manual setup

If you prefer to understand or perform each step yourself, see [Manual setup](MANUAL.md). It includes the exact profile variables, launcher, icon generation and desktop entry.

## How it works

```text
Official ChatGPT package (/usr/bin/chatgpt)
├── Default launcher → existing profile → account 1
└── ChatGPT 2 launcher → isolated profile → account 2
    ├── codex/
    ├── config/
    ├── cache/
    └── data/
```

The second launcher sets `CODEX_HOME`, `CODEX_ELECTRON_USER_DATA_PATH`, `XDG_CONFIG_HOME`, `XDG_CACHE_HOME` and `XDG_DATA_HOME`, and supplies the `--user-data-dir` and `--class` arguments. Support for these settings is application-version dependent. The launcher uses the same package executable as the original.

## Updates

If the package is managed by an enabled APT repository, update it normally:

```bash
sudo apt update
sudo apt install --only-upgrade chatgpt
```

Both launchers will use the updated binary after restart. Whether updates install automatically depends on the system's configuration. Custom files live in the home directory and are not normally replaced by package updates. Recheck account isolation after a major update.

## Uninstall

Close ChatGPT 2 normally, then run:

```bash
bash uninstall.sh
```

This removes only the named secondary launcher, shortcut and custom icon. It intentionally retains `~/.chatgpt-account2` and does not uninstall the official package. If you want to remove the secondary profile too, back it up and verify the directory contents first; the scripts never delete it.

## Troubleshooting

- **Only one window opens:** the application may enforce a single-instance lock or ignore the supplied profile path. Do not log out of the original window. Remove the shortcut if needed and use a separate browser profile as a fallback.
- **Both windows show the same account:** stop before changing authentication; the workaround is not isolating all relevant session state on your build.
- **The icon looks wrong:** inspect the installed source icon. The transformation assumes a dark logo on a light background. If the upstream artwork changes, adjust the ImageMagick level values or use the original icon.
- **The dock groups both windows together:** GNOME or the application may ignore `--class` / `StartupWMClass`. This does not necessarily indicate a shared login. The system tray icon is intentionally not changed.
- **The icon is missing from the menu:** reopen the application menu; if needed, log out of Ubuntu and log back in.
- **The launcher stops working after an update:** rerun the account-isolation checks. Do not patch system application files to force this workaround.

## Privacy

This repository contains only source code and generic documentation. No account credentials, chat histories, personal paths, screenshots, telemetry or application binaries are bundled. The scripts perform no network requests themselves. ChatGPT itself still communicates with its normal services. Never copy a profile directory into a Git repository.

## Tests

```bash
for script in install.sh uninstall.sh tests/smoke.sh; do bash -n "$script"; done
bash tests/smoke.sh
```

The smoke test requires ImageMagick. It uses a temporary home directory and mock application, checks the launcher and profile variables, verifies overwrite protection, and checks that uninstall preserves the profile and original-data sentinels. It does not test actual login or GUI behavior.

## License

MIT for the repository's scripts and documentation. OpenAI names, logos and application assets belong to their respective owners; they are not covered by this license.
