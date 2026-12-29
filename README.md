# Google Play Games ADB Launcher

Launch Google Play Games for PC with ADB enabled, then connect the included ADB client to its local emulator.

## Requirements

- Windows PowerShell 5.1 (included with Windows)
- Google Play Games for PC installed
- The Google Play Games service files and `store.db` available on this PC

## Use

1. Download the repository files together, keeping `setup-dev-flags.ps1` beside `Start-Play-Games-ADB.bat`.
2. Double-click `Start-Play-Games-ADB.bat`.

On each PC, the launcher closes Google Play Games processes from that installation, backs up `store.db` once as `store.db.bak`, enables ADB in the local settings, creates or reuses that Windows user's encryption key, writes a matching `dev_flags.bin`, starts the service, and connects ADB to `127.0.0.1:6520`. Save any active game first because setup closes Google Play Games before changing its database.

The generated files stay under the current Windows user's `%LOCALAPPDATA%`. They are machine specific and are not included in this repository. The setup script does not need administrator rights because it only updates per-user data and files in the Google Play Games installation are read-only inputs.

## Different install folder

The default installation path is `%ProgramFiles%\Google\Play Games\current`. If Google Play Games is installed elsewhere, set `GPG_ROOT` to the `current` folder before starting the BAT. For example:

```bat
set "GPG_ROOT=E:\Apps\Google\Play Games\current"
Start-Play-Games-ADB.bat
```

The included `adb.exe` is used automatically. To use another compatible ADB build, place it beside the BAT; that copy takes priority.

## Notes

- `store.db.bak` is created only if it does not already exist. Keep it if you may want to restore the original settings.
- Google Play Games updates can change private DLL APIs or database formats. If setup reports a missing type, method, table, or column after an update, the script may need an update for that version.
- Do not commit `dev_flags.bin`, `phenotype_encryption_key`, `store.db`, or `store.db.bak`. These are ignored by Git.

## License

MIT. See [LICENSE](LICENSE).
