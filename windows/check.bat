@echo off
setlocal
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
echo === Windows Firewall profiles ===
netsh advfirewall show allprofiles
echo.
echo === Listening TCP ports ===
netstat -ano | findstr LISTENING
echo.
echo === Existing osec-guard rules ===
for /f "tokens=*" %%A in ('netsh advfirewall firewall show rule name^=all ^| findstr /r /c:"Rule Name:.*osec-guard"') do echo %%A
for /f %%A in ('netsh advfirewall firewall show rule name^=all ^| findstr /r /c:"Rule Name:.*osec-guard" ^| find /c /v ""') do echo Rule count: %%A
echo.
echo Check only: no firewall settings were changed.
exit /b 0

:usage
echo Usage: check.bat
echo Reads firewall profiles, listening ports, and existing osec-guard rules.
exit /b 0
