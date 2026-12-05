@echo off
REM ===========================================================================
REM  RUN.BAT - start the menu-driven application in DOSBox
REM ===========================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
set "DB=%ProgramFiles(x86)%\DOSBox-0.74-3\DOSBox.exe"
if not exist "%DB%" set "DB=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"

if not exist "%ROOT%BIN\MENU.EXE" (
    echo MENU.EXE was not found. Run BUILD.BAT first.
    pause
    exit /b 1
)

set "CONF=%TEMP%\asmpley_run.conf"
> "%CONF%" echo [autoexec]
>>"%CONF%" echo mount c "%~dp0."
>>"%CONF%" echo c:
>>"%CONF%" echo cd \BIN
>>"%CONF%" echo MENU.EXE

start "" "%DB%" -conf "%CONF%"
