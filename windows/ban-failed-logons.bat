@echo off
setlocal EnableExtensions EnableDelayedExpansion
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
net session >nul 2>&1
if errorlevel 1 (
  echo This script needs an elevated Administrator prompt.
  exit /b 1
)
set "DATA_DIR=%ProgramData%\osec-guard"
if not exist "%DATA_DIR%" mkdir "%DATA_DIR%"
set "EVENTS=%TEMP%\osec-guard-events-%RANDOM%.txt"
wevtutil qe Security /q:"*[System[(EventID=4625) and TimeCreated[timediff(@SystemTime) <= 600000]]]" /f:text > "%EVENTS%"
for /f "tokens=1,* delims=:" %%A in ('findstr /c:"Source Network Address" "%EVENTS%"') do (
  set "IP=%%B"
  set "IP=!IP: =!"
  call :count_and_ban "!IP!"
)
del "%EVENTS%" >nul 2>&1
exit /b 0

:count_and_ban
set "IP=%~1"
if "%IP%"=="-" exit /b 0
if "%IP%"=="0.0.0.0" exit /b 0
if "%IP%"=="127.0.0.1" exit /b 0
for /f "tokens=1-4 delims=." %%A in ("%IP%") do (
  set "A=%%A"
  set "B=%%B"
)
if "%A%"=="10" exit /b 0
if "%A%"=="192" if "%B%"=="168" exit /b 0
if "%A%"=="172" if %B% GEQ 16 if %B% LEQ 31 exit /b 0
for /f %%C in ('findstr /c:"Source Network Address: %IP%" "%EVENTS%" ^| find /c /v ""') do set "COUNT=%%C"
if not defined COUNT exit /b 0
if %COUNT% LSS 5 exit /b 0
netsh advfirewall firewall add rule name="osec-guard-ban-%IP%" dir=in action=block remoteip=%IP% >nul
for /f "tokens=2 delims==" %%T in ('wmic os get LocalDateTime /value 2^>nul ^| find "="') do if not defined NOW set "NOW=%%T"
>>"%DATA_DIR%\bans.log" echo %NOW:~0,4%-%NOW:~4,2%-%NOW:~6,2%T%NOW:~8,2%:%NOW:~10,2%:%NOW:~12,2%Z %IP% rdp %COUNT%
echo Blocked %IP% after %COUNT% failed logons.
exit /b 0

:usage
echo Usage: ban-failed-logons.bat
echo Reads Security event 4625 entries from the last ten minutes and blocks 5 or more failures.
exit /b 0
