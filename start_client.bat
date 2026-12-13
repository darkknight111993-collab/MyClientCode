@echo off
setlocal
set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "CLIENT_DIR=%ROOT_DIR%\Client"
set "LOG_FILE=%ROOT_DIR%\client_runtime_log.txt"

set "GODOT_DIR=C:\Users\Martin\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
if exist "%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe" (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe"
) else (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64.exe"
)

echo === CLIENT RUNTIME LOG === > "%LOG_FILE%"
echo Timestamp: %DATE% %TIME% >> "%LOG_FILE%"
echo Godot EXE: %GODOT_EXE% >> "%LOG_FILE%"
echo Client Dir: %CLIENT_DIR% >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

if not exist "%GODOT_EXE%" (
    echo [ERROR] Khong tim thay Godot EXE: "%GODOT_EXE%"
    echo [ERROR] Khong tim thay Godot EXE: "%GODOT_EXE%" >> "%LOG_FILE%"
    pause
    exit /b 1
)

cd /d "%CLIENT_DIR%"

powershell -NoProfile -ExecutionPolicy Bypass -Command "$cache='.godot\global_script_class_cache.cfg'; $need=$false; if(-not (Test-Path $cache)){ $need=$true } else { $ct=(Get-Item $cache).LastWriteTimeUtc; $newer=Get-ChildItem -Recurse -Filter '*.gd' | Where-Object { $_.FullName -notlike '*\.godot\*' -and $_.LastWriteTimeUtc -gt $ct } | Select-Object -First 1; if($newer){ $need=$true } }; if($need){ exit 1 } else { exit 0 }"
if not "%ERRORLEVEL%"=="0" (
    echo [start_client] Dang cap nhat cache class_name ^(.godot^), vui long doi...
    echo [start_client] Running --headless --import to refresh .godot cache... >> "%LOG_FILE%"
    "%GODOT_EXE%" --headless --import --path . >> "%LOG_FILE%" 2>&1
    if not exist ".godot\global_script_class_cache.cfg" (
        "%GODOT_EXE%" --headless --editor --quit --path . >> "%LOG_FILE%" 2>&1
    )
)

echo [start_client] Dang khoi dong game... (log luu tai client_runtime_log.txt)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Continue'; & $env:GODOT_EXE --path . 2>&1 | ForEach-Object { $line = $_.ToString(); Write-Host $line; Add-Content -Encoding UTF8 -Path $env:LOG_FILE -Value $line }; exit $LASTEXITCODE"
set "EXIT_CODE=%ERRORLEVEL%"

echo. >> "%LOG_FILE%"
echo [EXIT_CODE] %EXIT_CODE% >> "%LOG_FILE%"
echo.
if not "%EXIT_CODE%"=="0" (
    echo [ERROR] Game ket thuc voi ma loi %EXIT_CODE%. Xem chi tiet tai: "%LOG_FILE%"
) else (
    echo [start_client] Da dong game. Log da luu tai: "%LOG_FILE%"
)
pause
