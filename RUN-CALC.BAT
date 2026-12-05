@echo off
REM ===========================================================================
REM  RUN-CALC.BAT - start the stand-alone calculator in DOSBox
REM ===========================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
set "DB=%ProgramFiles(x86)%\DOSBox-0.74-3\DOSBox.exe"
if not exist "%DB%" set "DB=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"

if not exist "%ROOT%BIN\CALC.EXE" (
    echo CALC.EXE was not found. Run BUILD.BAT first.
    pause
    exit /b 1
)

set "CONF=%TEMP%\asmpley_calc.conf"
> "%CONF%" echo [autoexec]
>>"%CONF%" echo mount c "%~dp0."
>>"%CONF%" echo c:
>>"%CONF%" echo cd \BIN
>>"%CONF%" echo CALC.EXE

start "" "%DB%" -conf "%CONF%"
