# Google Play Games ADB Launcher Guide

This tool connects ADB to the Android emulator used by Google Play Games on PC.

## Before you start

- Windows PowerShell 5.1 or later
- Google Play Games on PC installed
- Keep `Start-Google-Play-Games-ADB.bat`, `setup-dev-flags.ps1`, and `adb.exe` together in the extracted folder.

## Launch

1. Save your game and close Google Play Games on PC. The launcher closes its processes before updating local settings.
2. Double-click `Start-Google-Play-Games-ADB.bat`.
3. Select **Yes** in the Windows User Account Control (UAC) prompt.
4. The included `adb.exe` clears the previous ADB connection, applies the settings, waits for the emulator, and connects to `127.0.0.1:6520`.

The BAT uses the `adb.exe` included in the release ZIP to connect to the emulator. Configure your macro tool to use that same `adb.exe` from the extracted launcher folder; do not select a different ADB executable. In the macro tool, select the extracted folder `adb.exe` path and use device `127.0.0.1:6520`. ADB connects to the emulator rather than a specific game, so the same connection works when you launch another game in Google Play Games.

## Verify the connection

Open PowerShell in the extracted folder and run:

```powershell
.\adb.exe devices -l
```

Expected output includes:

```text
127.0.0.1:6520    device
```

To reconnect manually with the included client:

```powershell
.\adb.exe connect 127.0.0.1:6520
```

## Use a different install folder

The default location is `%ProgramFiles%\Google\Play Games\current`. If Google Play Games is installed elsewhere, set `GPG_ROOT` to its `current` folder before launching the BAT:

```powershell
$env:GPG_ROOT = 'E:\Apps\Google\Play Games\current'
Start-Process '.\Start-Google-Play-Games-ADB.bat'
```

## Troubleshooting

- **I selected No in the UAC prompt.** Run the BAT again and select **Yes**.
- **No device appears.** Wait for Google Play Games to start, then run `adb.exe connect 127.0.0.1:6520`.
- **The setup script reports an error.** A Google Play Games update may have changed an internal DLL or database format. Check the error and the related lines in `%LOCALAPPDATA%\Google\Play Games\Logs\Service.log`.
- **The connection drops when I launch the BAT again.** This is expected. The BAT disconnects the previous `127.0.0.1:6520` session before reconnecting.

## Local files and backup

The tool creates Google Play Games settings, `dev_flags.bin`, and `phenotype_encryption_key` under the current Windows user's `%LOCALAPPDATA%`. It keeps the first `store.db` backup as `store.db.bak`. These files are specific to each PC and are not included in the GitHub repository.

## License

The launcher source is covered by the repository's MIT `LICENSE`. The included ADB executable is the file provided for this project. Check the Android SDK Platform-Tools license before redistributing it elsewhere.

## Questions and issues

If you have a question or run into a problem, please open a [GitHub issue](https://github.com/s-sangwon/play-games-adb-launcher/issues).
