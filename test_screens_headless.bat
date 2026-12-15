@echo off
setlocal
set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "CLIENT_DIR=%ROOT_DIR%\Client"
set "LOG_FILE=%ROOT_DIR%\headless_screen_test.txt"

set "GODOT_DIR=C:\Users\Martin\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
if exist "%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe" (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64_console.exe"
) else (
    set "GODOT_EXE=%GODOT_DIR%\Godot_v4.7.2-stable_win64.exe"
)

if not exist "%GODOT_EXE%" (
    echo [ERROR] Khong tim thay Godot EXE: "%GODOT_EXE%"
    pause
    exit /b 1
)

echo === HEADLESS SCREEN & TEST DIAGNOSTIC === > "%LOG_FILE%"
echo Timestamp: %DATE% %TIME% >> "%LOG_FILE%"
echo Godot EXE: %GODOT_EXE% >> "%LOG_FILE%"
echo Client Dir: %CLIENT_DIR% >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Continue'; $exe=$env:GODOT_EXE; $cwd=$env:CLIENT_DIR; $log=$env:LOG_FILE; function Run-Step([string]$title,[string[]]$argList,[int]$timeoutSec){ Add-Content -Encoding UTF8 -Path $log -Value ('========================================'+[Environment]::NewLine+'[STEP] '+$title+' (timeout='+$timeoutSec+'s)'+[Environment]::NewLine+'Args: '+($argList -join ' ')+[Environment]::NewLine); Write-Host ('[RUN] '+$title+' (timeout='+$timeoutSec+'s)...'); $outTmp=[System.IO.Path]::GetTempFileName(); $errTmp=[System.IO.Path]::GetTempFileName(); $p=Start-Process -FilePath $exe -ArgumentList $argList -WorkingDirectory $cwd -NoNewWindow -PassThru -RedirectStandardOutput $outTmp -RedirectStandardError $errTmp; $null=$p.Handle; $finished=$p.WaitForExit($timeoutSec*1000); if(-not $finished){ Add-Content -Encoding UTF8 -Path $log -Value ('[TIMEOUT] Process exceeded '+$timeoutSec+'s -> killing PID '+$p.Id); Write-Host ('[TIMEOUT] '+$title); try{ & taskkill /PID $p.Id /T /F 2>$null | Out-Null }catch{}; try{ $p.Kill() }catch{}; Start-Sleep -Milliseconds 300; $code=124 }else{ $p.WaitForExit(); $code=$p.ExitCode }; if(Test-Path $outTmp){ $txt=Get-Content -Encoding UTF8 -Path $outTmp -Raw -ErrorAction SilentlyContinue; if($txt){ Add-Content -Encoding UTF8 -Path $log -Value $txt }; Remove-Item $outTmp -Force -ErrorAction SilentlyContinue }; if(Test-Path $errTmp){ $err=Get-Content -Encoding UTF8 -Path $errTmp -Raw -ErrorAction SilentlyContinue; if($err){ Add-Content -Encoding UTF8 -Path $log -Value ('--- STDERR ---'+[Environment]::NewLine+$err) }; Remove-Item $errTmp -Force -ErrorAction SilentlyContinue }; Add-Content -Encoding UTF8 -Path $log -Value ('[EXIT_CODE] '+$title+' => '+$code+[Environment]::NewLine); Write-Host ('[DONE] '+$title+' => exit='+$code); return $code }; $cachePath=Join-Path $cwd '.godot\global_script_class_cache.cfg'; $needImport=(-not (Test-Path $cachePath)); if(-not $needImport){ $ct=(Get-Item $cachePath).LastWriteTimeUtc; $newer=Get-ChildItem -Path $cwd -Recurse -Filter '*.gd' | Where-Object { $_.FullName -notlike '*\.godot\*' -and $_.LastWriteTimeUtc -gt $ct } | Select-Object -First 1; if($newer){ $needImport=$true } }; if($needImport){ $c1=Run-Step '1. Headless Import (.godot cache)' @('--headless','--import','--path','.') 120; if(-not (Test-Path $cachePath)){ $null=Run-Step '1b. Fallback Editor Quit (.godot cache)' @('--headless','--editor','--quit','--path','.') 90 } }else{ Add-Content -Encoding UTF8 -Path $log -Value ('[SKIP] .godot/global_script_class_cache.cfg is up to date.'+[Environment]::NewLine) }; $c2=Run-Step '2. Smoke Screen Walk (res://tests/smoke_screen_walk.gd)' @('--headless','--path','.','--script','res://tests/smoke_screen_walk.gd') 120; $c3=Run-Step '3. Unit & Runtime Test Suite (res://tests/run_tests.gd)' @('--headless','--path','.','--script','res://tests/run_tests.gd') 180; Add-Content -Encoding UTF8 -Path $log -Value ('=== FINAL EXIT SUMMARY: smoke='+$c2+' suite='+$c3+' ===')"

echo.
echo [DONE] Log da duoc luu tai: "%LOG_FILE%"
echo Hay gui file "headless_screen_test.txt" cho minh doc nhe.
pause
