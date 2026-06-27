@echo off
title TEAM 7 SYSTEM SOLUTION - Network Config
color 0E
echo ===================================================
echo             TEAM 7 SYSTEM SOLUTION
echo                  By: Viki
echo ===================================================
echo.
echo Configuring Static IP for Local Server Network...
echo.

:: Local Network Schema
set BASE_IP=192.168.1.
set MASK=255.255.255.0
set GW=192.168.1.1
set DNS1=192.168.1.10
set DNS2=8.8.8.8

echo Network Configuration Schema:
echo Subnet: 192.168.1.0/24
echo Gateway: %GW%
echo Primary DNS (Local Server): %DNS1%
echo.

set /p ip_end="Enter the last octet for this PC's IP (e.g., 50 for 192.168.1.50): "
set IP=%BASE_IP%%ip_end%

:: Get primary Ethernet adapter name dynamically
set ADAPTER_NAME=
for /f "tokens=3*" %%a in ('netsh interface show interface ^| find "Connected"') do (
    set ADAPTER_NAME=%%b
    goto :found_adapter
)

:found_adapter
if "%ADAPTER_NAME%"=="" (
    echo [ERROR] No connected network adapter found. Please check physical connection.
    pause
    exit /b
)

echo.
echo Applying settings to "%ADAPTER_NAME%"...
netsh interface ip set address name="%ADAPTER_NAME%" static %IP% %MASK% %GW% 1

echo Setting DNS Servers...
netsh interface ip set dns name="%ADAPTER_NAME%" static %DNS1% primary
netsh interface ip add dns name="%ADAPTER_NAME%" %DNS2% index=2

echo.
echo Network configuration applied. Verifying:
ipconfig | findstr /i "IPv4"
ipconfig /all | findstr /i "DNS Servers"

echo.
pause
