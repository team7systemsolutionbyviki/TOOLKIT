@echo off
title TEAM 7 SYSTEM SOLUTION - KMS Activation
color 0C
echo ===================================================
echo             TEAM 7 SYSTEM SOLUTION
echo                  By: Viki
echo ===================================================
echo.
echo Activating Windows via Local KMS Server...
echo.

set KMS_SERVER=192.168.1.10

echo [1/3] Pointing Windows to Local KMS Server (%KMS_SERVER%)...
cscript //nologo c:\windows\system32\slmgr.vbs /skms %KMS_SERVER%
if %errorlevel% neq 0 (
    echo [ERROR] Failed to set KMS server. Check network connection to %KMS_SERVER%.
    pause
    exit /b
)

echo.
echo [2/3] Activating Windows...
cscript //nologo c:\windows\system32\slmgr.vbs /ato

echo.
echo [3/3] Checking Activation Status...
cscript //nologo c:\windows\system32\slmgr.vbs /dli

echo.
echo Activation process complete.
pause
