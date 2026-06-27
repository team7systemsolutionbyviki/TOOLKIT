@echo off
title TEAM 7 SYSTEM SOLUTION - System Cleanup
color 0F
echo ===================================================
echo             TEAM 7 SYSTEM SOLUTION
echo                  By: Viki
echo ===================================================
echo.
echo Cleaning temporary files and system junk...
echo.

echo Emptying Windows Temp...
del /q /f /s %WINDIR%\Temp\*.* >nul 2>&1
rd /s /q %WINDIR%\Temp >nul 2>&1
md %WINDIR%\Temp >nul 2>&1

echo Emptying User Temp...
del /q /f /s %TEMP%\*.* >nul 2>&1
rd /s /q %TEMP% >nul 2>&1
md %TEMP% >nul 2>&1

echo Emptying Prefetch...
del /q /f /s %WINDIR%\Prefetch\*.* >nul 2>&1

echo Emptying SoftwareDistribution Download (Windows Update Cache)...
net stop wuauserv >nul 2>&1
del /q /f /s %WINDIR%\SoftwareDistribution\Download\*.* >nul 2>&1
net start wuauserv >nul 2>&1

echo Emptying Recycle Bin...
rd /s /q %systemdrive%\$Recycle.bin >nul 2>&1

echo.
echo Cleanup complete.
pause
