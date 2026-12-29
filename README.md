# Google Play Games ADB Launcher

A small Windows launcher that starts the Google Play Games service with the developer flags already configured on the current PC, then connects ADB to the local Google Play Games emulator at `127.0.0.1:6520`.

## Requirements

- Google Play Games for PC installed.
- Developer mode configured on this PC, with `dev_flags.bin` available at `%LOCALAPPDATA%\Google\Play Games Tools\dev_flags.bin`.
- The supplied `adb.exe` included in this repository beside the BAT.

The launcher does not create developer flags or include Google Play Games files. Each user must configure their own installation and flags.

## Use

1. Download both `Start-Play-Games-ADB.bat` and `adb.exe` from this repository into the same folder. The BAT will use the included local ADB first.
2. Double-click the BAT. It finds Google Play Games under `%ProgramFiles%\Google\Play Games\current` by default.
3. If Google Play Games is installed elsewhere, set `GPG_ROOT` to the folder that contains `service\Service.exe` and `emulator\adb.exe`, then run the BAT. Example from Command Prompt:

   ```bat
   set "GPG_ROOT=E:\Apps\Google Play Games\current"
   Start-Play-Games-ADB.bat
   ```

The script waits up to 90 seconds for the emulator's ADB port, then runs `adb connect 127.0.0.1:6520` and prints the connected devices.

## Troubleshooting

- If the script reports missing developer flags, configure developer mode on that computer first. The flags file is per-user and is intentionally not included in this repository.
- If `adb.exe` is missing, download it from this repository into the same folder as the BAT.
- If the service path differs, set `GPG_ROOT` as shown above.

## License

MIT. See [LICENSE](LICENSE).
# Google Play Games ADB Launcher

A small Windows launcher that starts the Google Play Games service with the developer flags already configured on the current PC, then connects ADB to the local Google Play Games emulator at `127.0.0.1:6520`.

## Requirements

- Google Play Games for PC installed.
- Developer mode configured on this PC, with `dev_flags.bin` available at `%LOCALAPPDATA%\Google\Play Games Tools\dev_flags.bin`.
- The Google Play Games ADB executable at `current\emulator\adb.exe`, or an `adb.exe` placed beside the BAT.

The launcher does not create developer flags or include Google Play Games files. Each user must configure their own installation and flags.

## Use

1. Download `Start-Play-Games-ADB.bat`.
2. Double-click it. It finds Google Play Games under `%ProgramFiles%\Google\Play Games\current` by default.
3. If Google Play Games is installed elsewhere, set `GPG_ROOT` to the folder that contains `service\Service.exe` and `emulator\adb.exe`, then run the BAT. Example from Command Prompt:

   ```bat
   set "GPG_ROOT=E:\Apps\Google Play Games\current"
   Start-Play-Games-ADB.bat
   ```

4. To use a different ADB executable, place `adb.exe` in the same folder as the BAT. That local copy takes priority.

The script waits up to 90 seconds for the emulator's ADB port, then runs `adb connect 127.0.0.1:6520` and prints the connected devices.

## Troubleshooting

- If the script reports missing developer flags, configure developer mode on that computer first. The flags file is per-user and is intentionally not included in this repository.
- If `adb.exe` is missing, use the ADB executable installed with Google Play Games or place a compatible ADB executable beside the BAT.
- If the service path differs, set `GPG_ROOT` as shown above.

## License

MIT. See [LICENSE](LICENSE).
