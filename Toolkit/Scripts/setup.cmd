@echo off
title TEAM 7 SYSTEM SOLUTION - App Setup
color 0A
echo ===================================================
echo             TEAM 7 SYSTEM SOLUTION
echo                  By: Viki
echo ===================================================
echo.
echo Installing Applications... Please wait.
echo.

set APP_DIR=%~dp0..\Apps
set LOG_FILE=%~dp0..\Apps\install_log.txt

echo Installation Log - %date% %time% > "%LOG_FILE%"

echo [1/4] Installing Google Chrome...
if exist "%APP_DIR%\ChromeSetup.exe" (
    start /wait "" "%APP_DIR%\ChromeSetup.exe" /silent /install
    echo Chrome installed successfully.
    echo Chrome Installed >> "%LOG_FILE%"
) else (
    echo [SKIP] ChromeSetup.exe not found in %APP_DIR%.
    echo Chrome Skipped >> "%LOG_FILE%"
)

echo.
echo [2/4] Installing 7-Zip...
if exist "%APP_DIR%\7z*.exe" (
    for %%i in ("%APP_DIR%\7z*.exe") do (
        start /wait "" "%%i" /S
        echo 7-Zip installed successfully.
        echo 7-Zip Installed >> "%LOG_FILE%"
    )
) else (
    echo [SKIP] 7z*.exe not found in %APP_DIR%.
    echo 7-Zip Skipped >> "%LOG_FILE%"
)

echo.
echo [3/4] Installing AnyDesk...
if exist "%APP_DIR%\AnyDesk.exe" (
    start /wait "" "%APP_DIR%\AnyDesk.exe" --install "C:\Program Files (x86)\AnyDesk" --start-with-win --silent
    echo AnyDesk installed successfully.
    echo AnyDesk Installed >> "%LOG_FILE%"
) else (
    echo [SKIP] AnyDesk.exe not found in %APP_DIR%.
    echo AnyDesk Skipped >> "%LOG_FILE%"
)

echo.
echo [4/4] Installing Microsoft Office (Volume)...
if exist "%APP_DIR%\Office\setup.exe" (
    if exist "%APP_DIR%\Office\configuration.xml" (
        start /wait "" "%APP_DIR%\Office\setup.exe" /configure "%APP_DIR%\Office\configuration.xml"
        echo Microsoft Office installed successfully.
        echo Office Installed >> "%LOG_FILE%"
    ) else (
        echo [ERROR] configuration.xml not found.
    )
) else (
    echo [SKIP] Office setup.exe not found in %APP_DIR%\Office.
    echo Office Skipped >> "%LOG_FILE%"
)

echo.
echo All standard applications processed. See install_log.txt for details.
pause
