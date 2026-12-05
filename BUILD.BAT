@echo off
REM ===========================================================================
REM  BUILD.BAT - assemble and link MENU.ASM and CALC.ASM inside DOSBox
REM  Requires: DOSBox 0.74-3 (default install path) and TOOLS\MASM611
REM ===========================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
set "DB=%ProgramFiles(x86)%\DOSBox-0.74-3\DOSBox.exe"
if not exist "%DB%" set "DB=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"
if not exist "%DB%" (
    echo.
    echo DOSBox was not found. Install DOSBox 0.74-3 or edit DB= in this file.
    echo.
    pause
    exit /b 1
)

set "CONF=%TEMP%\asmpley_build.conf"
> "%CONF%" echo [autoexec]
>>"%CONF%" echo mount c "%~dp0."
>>"%CONF%" echo c:
>>"%CONF%" echo cd \SRC
>>"%CONF%" echo set PATH=..\TOOLS\MASM611\BIN
>>"%CONF%" echo ML /c /FlMENU.LST MENU.ASM ^> BUILD.LOG
>>"%CONF%" echo LINK MENU.OBJ; ^>^> BUILD.LOG
>>"%CONF%" echo ML /c /FlCALC.LST CALC.ASM ^>^> BUILD.LOG
>>"%CONF%" echo LINK CALC.OBJ; ^>^> BUILD.LOG
>>"%CONF%" echo copy MENU.EXE ..\BIN ^> NUL
>>"%CONF%" echo copy CALC.EXE ..\BIN ^> NUL
>>"%CONF%" echo exit

echo Building with MASM 6.11 inside DOSBox...
start /wait "" "%DB%" -conf "%CONF%"
echo.
echo ---------------------------- build log ----------------------------
type "%ROOT%SRC\BUILD.LOG"
echo -------------------------------------------------------------------
if exist "%ROOT%BIN\MENU.EXE" if exist "%ROOT%BIN\CALC.EXE" (
    echo BUILD OK: BIN\MENU.EXE and BIN\CALC.EXE are ready.
) else (
    echo BUILD FAILED - read the log above.
)
echo.
pause
