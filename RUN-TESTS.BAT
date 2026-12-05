@echo off
REM ===========================================================================
REM  RUN-TESTS.BAT - replay every automated test inside DOSBox.
REM  Input scripts: TESTS\T1..T7*.TXT   Output files: TESTS\T1.OUT ... T7.OUT
REM ===========================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
set "DB=%ProgramFiles(x86)%\DOSBox-0.74-3\DOSBox.exe"
if not exist "%DB%" set "DB=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"

set "CONF=%TEMP%\asmpley_tests.conf"
> "%CONF%" echo [autoexec]
>>"%CONF%" echo mount c "%~dp0."
>>"%CONF%" echo c:
>>"%CONF%" echo cd \TESTS
>>"%CONF%" echo RUNALL.BAT
>>"%CONF%" echo exit

echo Replaying automated tests...
start /wait "" "%DB%" -conf "%CONF%"
echo Done. Results are in the TESTS folder (T1.OUT ... T7.OUT).
pause
