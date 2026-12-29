# Google Play Games ADB Launcher 사용 설명서

Google Play Games PC의 Android 에뮬레이터에 ADB를 연결하는 도구입니다.

## 준비

- Windows PowerShell 5.1 이상
- Google Play Games PC 설치
- 압축을 푼 폴더 안에 `Start-Google-Play-Games-ADB.bat`, `setup-dev-flags.ps1`, `adb.exe`가 함께 있어야 합니다.

## 실행

1. 게임을 저장하고 Google Play Games PC를 종료합니다. 실행 파일이 설정을 갱신하기 전에 Google Play Games 프로세스를 종료합니다.
2. `Start-Google-Play-Games-ADB.bat`를 더블클릭합니다.
3. Windows 사용자 계정 컨트롤(UAC) 창이 뜨면 **예**를 선택합니다.
4. 포함된 `adb.exe`로 기존 ADB 연결을 정리하고 설정을 적용한 뒤, 에뮬레이터가 준비되면 `127.0.0.1:6520`에 연결합니다.

BAT는 압축 파일에 포함된 `adb.exe`로 에뮬레이터에 연결합니다. 매크로 프로그램에서도 압축을 푼 폴더 안의 동일한 `adb.exe` 파일 경로를 지정해야 합니다. 다른 ADB 실행 파일을 선택하지 말고, 기기 주소는 `127.0.0.1:6520`을 사용하세요. ADB는 특정 게임이 아니라 에뮬레이터에 연결되므로 Google Play Games에서 다른 게임을 실행해도 같은 기기 연결을 사용할 수 있습니다.

## 연결 확인

압축을 푼 폴더에서 PowerShell을 열고 실행합니다.

```powershell
.\adb.exe devices -l
```

정상 연결 예시:

```text
127.0.0.1:6520    device
```

다시 연결할 때도 포함된 파일을 사용합니다:

```powershell
.\adb.exe connect 127.0.0.1:6520
```

## 다른 설치 경로 사용

기본 경로는 `%ProgramFiles%\Google\Play Games\current`입니다. 다른 경로에 설치했다면 BAT를 실행하기 전에 `GPG_ROOT`를 해당 `current` 폴더로 지정합니다.

```powershell
$env:GPG_ROOT = 'E:\Apps\Google\Play Games\current'
Start-Process '.\Start-Google-Play-Games-ADB.bat'
```

## 문제 해결

- **UAC 창에서 아니요를 선택했어요.** BAT를 다시 실행하고 **예**를 선택합니다.
- **연결할 기기가 보이지 않아요.** Google Play Games가 실행될 때까지 기다린 뒤 `adb.exe connect 127.0.0.1:6520`을 실행합니다.
- **설정 스크립트 오류가 나요.** Google Play Games를 업데이트한 뒤라면 내부 DLL이나 데이터베이스 형식이 바뀌었을 수 있습니다. 오류 메시지와 `%LOCALAPPDATA%\Google\Play Games\Logs\Service.log`의 관련 줄을 확인합니다.
- **다시 실행할 때 연결이 끊겨요.** 정상 동작입니다. BAT가 이전 `127.0.0.1:6520` 연결을 끊고 다시 연결합니다.

## 로컬 파일과 백업

이 도구는 현재 Windows 계정의 `%LOCALAPPDATA%` 아래에 Google Play Games 설정, `dev_flags.bin`, `phenotype_encryption_key`를 만듭니다. `store.db`의 첫 백업은 `store.db.bak`으로 보관합니다. 이 파일들은 PC별 데이터이므로 GitHub에 올리지 않습니다.

## 라이선스

도구 소스 코드는 저장소의 MIT `LICENSE`를 따릅니다. 포함된 ADB 실행 파일은 이 프로젝트에 제공된 파일입니다. 다른 곳에 재배포할 때는 Android SDK Platform-Tools의 라이선스도 확인하세요.

## 문의 및 문제 제보

질문이나 문제가 있으면 [GitHub Issues](https://github.com/s-sangwon/play-games-adb-launcher/issues)에 등록해 주세요.
