@echo off
cd /d "%~dp0Client"
set "GODOT_DIR=C:\Users\Martin\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
if exist "%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe" (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe"
) else (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64.exe"
)

if not exist ".godot\global_script_class_cache.cfg" (
    echo [start_client] Lan dau khoi tao cache class_name ^(.godot^), vui long doi...
    "%GODOT_EXE%" --headless --import --path .
    if not exist ".godot\global_script_class_cache.cfg" (
        "%GODOT_EXE%" --headless --editor --quit --path .
    )
)

echo [start_client] Dang khoi dong game...
"%GODOT_EXE%" --path .
echo.
pause
