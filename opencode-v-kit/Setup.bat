@echo off
setlocal EnableExtensions
title MASK MAN - V - OpenCode depth engine

set "KIT_ROOT=%~dp0"
if "%KIT_ROOT:~-1%"=="\" set "KIT_ROOT=%KIT_ROOT:~0,-1%"
set "OC_HOME=%USERPROFILE%\.config\opencode"

if not exist "%KIT_ROOT%\lib\menu.ps1" (
    echo.
    echo  ERROR: Run this from the extracted forge folder ^(lib\ missing^).
    echo.
    pause
    exit /b 1
)

if not exist "%KIT_ROOT%\forge\persona\AGENTS.md" (
    echo.
    echo  ERROR: forge\persona\AGENTS.md missing ^(V operating instruction^).
    echo.
    pause
    exit /b 1
)

chcp 65001 >nul 2>&1

REM --- scripted entry points (no menu, no keypress). Goto keeps %errorlevel%
REM     readable: inside a parenthesized if-block it would expand at parse time. ---
if /i "%~1"=="install" goto do_install
if /i "%~1"=="free" goto do_free
if /i "%~1"=="nofree" goto do_nofree
goto do_menu

:do_install
powershell -NoProfile -ExecutionPolicy Bypass -File "%KIT_ROOT%\lib\install.ps1" -KitRoot "%KIT_ROOT%" -OcHome "%OC_HOME%" -BackupRoot "%OC_HOME%\.persona-kit-backups" -ForceAgentsMd -SkipRestart
echo.
echo  [i] files + config installed, free-model lane included.
echo  [i] close and reopen OpenCode to arm the engine.
exit /b %errorlevel%

:do_free
powershell -NoProfile -ExecutionPolicy Bypass -File "%KIT_ROOT%\lib\free-models.ps1" -Action enable -OcHome "%OC_HOME%"
exit /b %errorlevel%

:do_nofree
powershell -NoProfile -ExecutionPolicy Bypass -File "%KIT_ROOT%\lib\install.ps1" -KitRoot "%KIT_ROOT%" -OcHome "%OC_HOME%" -BackupRoot "%OC_HOME%\.persona-kit-backups" -ForceAgentsMd -SkipRestart -NoFreeModels
exit /b %errorlevel%

:do_menu
mode con: cols=112 lines=42 >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%KIT_ROOT%\lib\menu.ps1" -KitRoot "%KIT_ROOT%"
endlocal
exit /b 0
