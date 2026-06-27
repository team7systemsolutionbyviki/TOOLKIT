@echo off
title TEAM 7 SYSTEM SOLUTION - User Data Backup
color 0D
echo ===================================================
echo             TEAM 7 SYSTEM SOLUTION
echo                  By: Viki
echo ===================================================
echo.
echo Data Backup Tool (Robocopy)
echo.

set /p user_profile="Enter User Profile Folder Name (e.g., Viki): "
set SOURCE=C:\Users\%user_profile%

if not exist "%SOURCE%" (
    echo [ERROR] Profile %SOURCE% does not exist.
    pause
    exit /b
)

:: Ensure Backups folder exists
if not exist "%~dp0..\Backups" mkdir "%~dp0..\Backups"

set DEST=%~dp0..\Backups\%user_profile%_Backup_%date:~-4,4%%date:~-10,2%%date:~-7,2%

echo.
echo Backing up data from %SOURCE%
echo To %DEST%...
echo This might take a while depending on data size.
echo.

mkdir "%DEST%"
echo Copying Desktop...
robocopy "%SOURCE%\Desktop" "%DEST%\Desktop" /E /Z /R:1 /W:1 /XD AppData >nul
echo Copying Documents...
robocopy "%SOURCE%\Documents" "%DEST%\Documents" /E /Z /R:1 /W:1 >nul
echo Copying Downloads...
robocopy "%SOURCE%\Downloads" "%DEST%\Downloads" /E /Z /R:1 /W:1 >nul
echo Copying Pictures...
robocopy "%SOURCE%\Pictures" "%DEST%\Pictures" /E /Z /R:1 /W:1 >nul

echo.
echo Backup complete. Data saved to:
echo %DEST%
pause
