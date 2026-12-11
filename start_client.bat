@echo off
cd /d "%~dp0Client"
set "GODOT_DIR=C:\Users\Martin\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
if exist "%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe" (
    "%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe" --path .
) else (
    "%GODOT_DIR%\Godot_v4.7.2-stable_win64.exe" --path . --verbose
)
echo.
pause
