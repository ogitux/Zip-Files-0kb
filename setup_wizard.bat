@echo off
REM ============================================
REM ZIP Checker - Configuration & Setup Helper
REM ============================================

setlocal enabledelayedexpansion
chcp 65001 >nul

cls
echo.
echo ============================================
echo ZIP Integrity Checker - Setup Wizard
echo ============================================
echo.

REM ===== CHECK 7ZIP INSTALLATION =====
echo [Step 1] Checking 7-Zip Installation...
echo.

where 7z.exe >nul 2>&1
if !errorlevel! equ 0 (
    echo [OK] 7z.exe found in PATH
    for /f "delims=" %%a in ('where 7z.exe') do (
        echo     Location: %%a
    )
) else if exist "C:\Program Files\7-Zip\7z.exe" (
    echo [OK] 7z.exe found at: C:\Program Files\7-Zip\7z.exe
) else if exist "C:\Program Files (x86)\7-Zip\7z.exe" (
    echo [OK] 7z.exe found at: C:\Program Files ^(x86^)\7-Zip\7z.exe
) else (
    echo [ERROR] 7z.exe NOT FOUND!
    echo.
    echo Please install 7-Zip first:
    echo - Download: https://www.7-zip.org/download.html
    echo - Install to default location
    echo - Restart this script after installation
    echo.
    pause
    exit /b 1
)

echo.

REM ===== CHECK 7ZIP VERSION =====
echo [Step 2] Checking 7-Zip Version...
echo.

7z >nul 2>&1
if !errorlevel! equ 0 (
    echo [OK] 7-Zip is working correctly
) else (
    echo [WARNING] Could not verify 7-Zip version
)

echo.

REM ===== BACKUP PATH SELECTION =====
echo [Step 3] Select Backup Path...
echo.
echo Options:
echo 1. D:\Backup (Default)
echo 2. Custom Path
echo 3. Skip configuration
echo.
set /p CHOICE="Enter your choice (1-3): "

if "!CHOICE!"=="1" (
    set "BACKUP_PATH=D:\Backup"
) else if "!CHOICE!"=="2" (
    set /p BACKUP_PATH="Enter backup path: "
) else if "!CHOICE!"=="3" (
    goto :SKIP_PATH_CONFIG
) else (
    echo Invalid choice!
    goto :SKIP_PATH_CONFIG
)

if not "!BACKUP_PATH!"=="" (
    echo.
    if exist "!BACKUP_PATH!" (
        echo [OK] Path exists: !BACKUP_PATH!
    ) else (
        echo [WARNING] Path does not exist: !BACKUP_PATH!
        echo This path will be created when script runs.
    )
)

:SKIP_PATH_CONFIG

echo.

REM ===== TEST SCAN =====
echo [Step 4] Test ZIP File Detection...
echo.

if "!BACKUP_PATH!"=="" (
    set "BACKUP_PATH=D:\Backup"
)

if exist "!BACKUP_PATH!" (
    setlocal enabledelayedexpansion
    set "ZIP_COUNT=0"
    
    for /r "!BACKUP_PATH!" %%F in (*.zip) do (
        set /a ZIP_COUNT+=1
        if !ZIP_COUNT! leq 5 (
            echo - %%~nxF
        )
    )
    
    if !ZIP_COUNT! equ 0 (
        echo [INFO] No .zip files found in: !BACKUP_PATH!
    ) else if !ZIP_COUNT! leq 5 (
        echo [OK] Found !ZIP_COUNT! ZIP file^(s^)
    ) else (
        echo [OK] Found !ZIP_COUNT! ZIP file^(s^)
        echo (showing first 5)
    )
) else (
    echo [INFO] Path does not exist yet: !BACKUP_PATH!
)

echo.

REM ===== TEST WITH SAMPLE ZIP =====
echo [Step 5] Test Validation with Sample ZIP...
echo.

set "TEST_ZIP=test_sample.zip"

if exist "!TEST_ZIP!" (
    echo Testing: !TEST_ZIP!
    
    where 7z.exe >nul 2>&1
    if !errorlevel! equ 0 (
        7z t "!TEST_ZIP!" >nul 2>&1
        if !errorlevel! equ 0 (
            echo [OK] Test file is valid
        ) else (
            echo [OK] Test file is corrupt (as expected for demo)
        )
    )
) else (
    echo [INFO] No test file available
    echo You can create one using: echo test > test.txt ^&^& 7z a test_sample.zip test.txt
)

echo.

REM ===== DISPLAY RECOMMENDATION =====
echo [Step 6] Recommendations...
echo.
echo - Before running the main script, BACKUP your important data
echo - Test the script in a safe environment first
echo - Monitor the first execution carefully
echo - Check corrupt_zip.log for deleted files
echo.

REM ===== CREATE CONFIG FILE =====
echo [Step 7] Create Configuration File?
echo.
set /p CREATE_CONFIG="Create config file for quick setup? (y/n): "

if /i "!CREATE_CONFIG!"=="y" (
    set "CONFIG_FILE=zip_check_config.bat"
    (
        echo @echo off
        echo REM Auto-generated configuration file
        echo REM Created: !DATE! !TIME!
        echo.
        echo set "BACKUP_PATH=!BACKUP_PATH!"
        echo.
        echo REM Run the checker with this config
        echo call check_zip_integrity.bat "!BACKUP_PATH!"
    ) > "!CONFIG_FILE!"
    
    echo.
    echo [OK] Config file created: !CONFIG_FILE!
    echo You can now run: !CONFIG_FILE!
)

echo.
echo ============================================
echo Setup Wizard Complete!
echo ============================================
echo.
echo Next steps:
echo 1. Run: check_zip_integrity.bat (or check_zip_integrity.bat "path")
echo 2. Monitor console output
echo 3. Check corrupt_zip.log in backup folder
echo.
pause

endlocal
exit /b 0
