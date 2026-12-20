@echo off
setlocal
cd /d "%~dp0"
if not exist "Nachtschicht.exe" exit /b 1
set "APPDATA=%LOCALAPPDATA%\Nachtschicht\Koop-Testgast"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%APPDATA%" exit /b 1
if /i "%~1"=="check" (
    "Nachtschicht.exe" --headless --quit-after 10
    exit /b
)
start "Koop-Testgast" "Nachtschicht.exe" --windowed --resolution 960x540 --max-fps 60 --audio-driver Dummy
endlocal
