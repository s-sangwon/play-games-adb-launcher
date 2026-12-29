# Google Play Games ADB Launcher

Launch Google Play Games on PC and connect ADB to its emulator with one click.

## Guides

- [한국어 사용 설명서](docs/README.ko.md)
- [English user guide](docs/README.en.md)

## Quick start

1. Extract the release ZIP to a folder.
2. Run `Start-Google-Play-Games-ADB.bat`.
3. Approve the Windows UAC prompt.

The launcher uses the included `adb.exe` to connect to `127.0.0.1:6520`. Configure your macro tool to use that same `adb.exe` from the extracted folder and select `127.0.0.1:6520` as the device. See the guides in `docs/` for setup details.

## Files

- `Start-Google-Play-Games-ADB.bat` — one-click launcher
- `setup-dev-flags.ps1` — local ADB and developer-flag setup
- `adb.exe` — the supplied ADB client used by the launcher
- `docs/` — Korean and English guides

## License

Launcher source is MIT licensed. See [LICENSE](LICENSE). The included ADB binary is distributed as provided for this project; see the upstream Android SDK Platform-Tools license before redistributing it elsewhere.

## Questions and issues

For questions or problem reports, please open a [GitHub issue](https://github.com/s-sangwon/play-games-adb-launcher/issues).
