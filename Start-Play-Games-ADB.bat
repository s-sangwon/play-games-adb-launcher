@echo off
setlocal EnableExtensions
chcp 65001 >nul

rem Google Play Games ADB launcher
rem Optional: set GPG_ROOT before running to use a non-default install folder.
if not defined GPG_ROOT set "GPG_ROOT=%ProgramFiles%\Google\Play Games\current"
set "SERVICE=%GPG_ROOT%\service\Service.exe"
set "FLAGS=%LOCALAPPDATA%\Google\Play Games Tools\dev_flags.bin"
set "ADB=%GPG_ROOT%\emulator\adb.exe"
set "DEVICE=127.0.0.1:6520"
set "SETUP=%~dp0scripts\setup-dev-flags.ps1"

rem Prefer an adb.exe placed beside this script for portable/custom setups.
if exist "%~dp0adb.exe" set "ADB=%~dp0adb.exe"

if not exist "%SERVICE%" (
    echo [ERROR] Google Play Games service was not found:
    echo         "%SERVICE%"
    echo Set GPG_ROOT to the folder containing current\service\Service.exe.
    goto :fail
)
if not exist "%ADB%" (
    echo [ERROR] adb.exe was not found:
    echo         "%ADB%"
    echo Install Google Play Games or place adb.exe beside this BAT.
    goto :fail
)

if not exist "%SETUP%" (
    echo [ERROR] Setup script was not found:
    echo         "%SETUP%"
    goto :fail
)

echo [1/4] Preparing Google Play Games developer settings...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SETUP%" -ServiceDir "%GPG_ROOT%\service"
if errorlevel 1 goto :fail

if not exist "%FLAGS%" (
    echo [ERROR] Setup completed without creating developer flags:
    echo         "%FLAGS%"
    goto :fail
)

echo [2/4] Starting Google Play Games service...
start "" "%SERVICE%" /flags "%FLAGS%"

echo [3/4] Waiting for %DEVICE%...
set /a TRIES=0
:wait_port
set /a TRIES+=1
netstat -ano -p TCP | findstr /R /C:"127\.0\.0\.1:6520[ ]*0\.0\.0\.0:0[ ]*LISTENING" >nul 2>&1
if not errorlevel 1 goto :connect_device
if %TRIES% GEQ 45 goto :port_timeout
timeout /t 2 /nobreak >nul
goto :wait_port

:connect_device
echo [4/4] Connecting ADB...
"%ADB%" connect %DEVICE%
"%ADB%" devices -l
exit /b 0

:port_timeout
echo [ERROR] %DEVICE% did not open within 90 seconds.
:fail
pause
exit /b 1



