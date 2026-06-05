@echo off
REM ============================================
REM ZIP Checker - System Verification & Install
REM ============================================

setlocal enabledelayedexpansion
chcp 65001 >nul

cls
echo.
echo ============================================
echo ZIP Integrity Checker - System Verifier
echo ============================================
echo.

set "ERRORS=0"
set "WARNINGS=0"

REM ===== CHECK 1: 7-ZIP INSTALLATION =====
echo [CHECK 1] Verifying 7-Zip Installation...
echo.

where 7z.exe >nul 2>&1
if !errorlevel! equ 0 (
    echo   [OK] 7z.exe found in PATH
    set /a RESULT=0
) else (
    set /a RESULT=1
)

if !RESULT! neq 0 (
    if exist "C:\Program Files\7-Zip\7z.exe" (
        echo   [OK] 7z.exe found in: C:\Program Files\7-Zip\7z.exe
        set /a RESULT=0
    ) else if exist "C:\Program Files (x86)\7-Zip\7z.exe" (
        echo   [OK] 7z.exe found in: C:\Program Files ^(x86^)\7-Zip\7z.exe
        set /a RESULT=0
    )
)

if !RESULT! neq 0 (
    echo   [ERROR] 7-Zip NOT FOUND!
    echo   ACTION: Install 7-Zip from https://www.7-zip.org/
    set /a ERRORS+=1
) else (
    REM Test 7z
    7z >nul 2>&1
    if !errorlevel! equ 0 (
        echo   [OK] 7-Zip is working correctly
    ) else (
        echo   [WARNING] Could not verify 7-Zip functionality
        set /a WARNINGS+=1
    )
)

echo.

REM ===== CHECK 2: SCRIPT FILES =====
echo [CHECK 2] Verifying Script Files...
echo.

set "SCRIPTS[0]=check_zip_integrity.bat"
set "SCRIPTS[1]=check_zip_integrity_advanced.bat"
set "SCRIPTS[2]=check_zip_integrity_testmode.bat"
set "SCRIPTS[3]=setup_wizard.bat"

set "SCRIPT_COUNT=4"

for /l %%i in (0, 1, 3) do (
    if exist "!SCRIPTS[%%i]!" (
        echo   [OK] !SCRIPTS[%%i]!
    ) else (
        echo   [ERROR] !SCRIPTS[%%i]! NOT FOUND
        set /a ERRORS+=1
    )
)

echo.

REM ===== CHECK 3: DOCUMENTATION FILES =====
echo [CHECK 3] Verifying Documentation Files...
echo.

set "DOCS[0]=README.md"
set "DOCS[1]=7Z_REFERENCE.txt"
set "DOCS[2]=SCENARIOS_USECASES.txt"
set "DOCS[3]=QUICK_REFERENCE.txt"

for /l %%i in (0, 1, 3) do (
    if exist "!DOCS[%%i]!" (
        echo   [OK] !DOCS[%%i]!
    ) else (
        echo   [WARNING] !DOCS[%%i]! NOT FOUND
        set /a WARNINGS+=1
    )
)

echo.

REM ===== CHECK 4: WINDOWS VERSION =====
echo [CHECK 4] Checking Windows Version...
echo.

for /f "tokens=3 delims= " %%a in ('reg query "HKLM\Software\Microsoft\Windows NT\CurrentVersion" /v ProductName') do (
    set "OS_NAME=%%a"
)

echo   OS: !OS_NAME!

findstr /i "Windows Server 2016" >nul
if !errorlevel! equ 0 echo   [OK] Windows Server 2016 detected
findstr /i "Windows Server 2019" >nul
if !errorlevel! equ 0 echo   [OK] Windows Server 2019 detected
findstr /i "Windows Server 2022" >nul
if !errorlevel! equ 0 echo   [OK] Windows Server 2022 detected
findstr /i "Windows 7" >nul
if !errorlevel! equ 0 echo   [OK] Windows 7 detected
findstr /i "Windows 8" >nul
if !errorlevel! equ 0 echo   [OK] Windows 8 detected
findstr /i "Windows 10" >nul
if !errorlevel! equ 0 echo   [OK] Windows 10 detected
findstr /i "Windows 11" >nul
if !errorlevel! equ 0 echo   [OK] Windows 11 detected

echo.

REM ===== CHECK 5: DISK SPACE =====
echo [CHECK 5] Checking Disk Space...
echo.

for /f "skip=1 delims=" %%a in ('wmic logicaldisk get freespace 2^>nul') do (
    if defined FREE_SPACE goto :SKIP_SPACE_CHECK
    set "FREE_SPACE=%%a"
)

:SKIP_SPACE_CHECK
if defined FREE_SPACE (
    for /f %%a in ('powershell -NoProfile -Command "[math]::floor(%%a / 1024 / 1024 / 1024)"') do (
        set "FREE_GB=%%a"
    )
    echo   Free disk space: !FREE_SPACE! bytes
) else (
    echo   [WARNING] Could not determine free disk space
    set /a WARNINGS+=1
)

echo.

REM ===== CHECK 6: PERMISSIONS =====
echo [CHECK 6] Checking Permissions...
echo.

set "TEST_FILE=%TEMP%\zip_check_test.txt"
echo test > "!TEST_FILE!" 2>nul

if exist "!TEST_FILE!" (
    echo   [OK] Write permission to TEMP folder
    del "!TEST_FILE!" >nul 2>&1
) else (
    echo   [WARNING] Cannot write to TEMP folder
    set /a WARNINGS+=1
)

REM Try write to current folder
echo test > "zip_check_perm_test.txt" 2>nul
if exist "zip_check_perm_test.txt" (
    echo   [OK] Write permission to current folder
    del "zip_check_perm_test.txt" >nul 2>&1
) else (
    echo   [ERROR] Cannot write to current folder
    set /a ERRORS+=1
)

echo.

REM ===== CHECK 7: BATCH SUPPORT =====
echo [CHECK 7] Checking Batch Support...
echo.

echo   [OK] Batch files supported
if defined ENABLEDELAYEDEXPANSION (
    echo   [OK] Delayed expansion enabled
) else (
    echo   [WARNING] Delayed expansion check inconclusive
)

echo.

REM ===== SUMMARY =====
echo.
echo ============================================
echo              VERIFICATION SUMMARY
echo ============================================
echo.

if !ERRORS! equ 0 (
    echo [OK] No critical errors found!
) else (
    echo [ERROR] Found !ERRORS! critical issue^(es^)!
)

if !WARNINGS! equ 0 (
    echo [OK] No warnings!
) else (
    echo [WARNING] Found !WARNINGS! warning^(s^)!
)

echo.
echo Status: 
if !ERRORS! equ 0 (
    if !WARNINGS! equ 0 (
        echo ✓ System ready to use
    ) else (
        echo ✓ Ready with warnings
    )
) else (
    echo ✗ System not ready - fix errors first
)

echo.

REM ===== RECOMMENDATIONS =====
echo Recommendations:
echo.

if !ERRORS! neq 0 (
    echo 1. Fix critical errors before running scripts
)

if !WARNINGS! neq 0 (
    echo 2. Address warnings for better experience
)

if !ERRORS! equ 0 (
    echo 1. Run setup_wizard.bat for configuration
    echo 2. Use check_zip_integrity_testmode.bat first
    echo 3. Review corrupt_zip.log after each run
)

echo 4. Read README.md for complete documentation
echo 5. Check QUICK_REFERENCE.txt for quick help

echo.

REM ===== OFFER AUTO-INSTALL =====
if !ERRORS! neq 0 (
    echo.
    set /p INSTALL="Attempt to fix errors? (y/n): "
    
    if /i "!INSTALL!"=="y" (
        call :AUTO_FIX_ERRORS
    )
)

echo.
pause

endlocal
exit /b 0

REM ===== AUTO-FIX SUBROUTINE =====
:AUTO_FIX_ERRORS

echo.
echo Attempting to fix errors...
echo.

REM Try to find 7z.exe in common locations
if not exist "C:\Program Files\7-Zip\7z.exe" (
    if not exist "C:\Program Files (x86)\7-Zip\7z.exe" (
        echo [INFO] 7-Zip not found in standard locations
        echo.
        echo Please install 7-Zip manually:
        echo 1. Go to: https://www.7-zip.org/download.html
        echo 2. Download and install the version for your system
        echo 3. Choose default installation location
        echo 4. Restart this script
        echo.
        pause
        exit /b 1
    )
)

echo [OK] 7-Zip located successfully
echo.

REM Try to add 7-Zip to PATH
echo Attempting to add 7-Zip to system PATH...
setx PATH "%PATH%;C:\Program Files\7-Zip" 2>nul
if !errorlevel! equ 0 (
    echo [OK] Added to PATH successfully
    echo [INFO] Restart terminal for changes to take effect
) else (
    echo [WARNING] Could not add to PATH (may require admin rights)
)

echo.
goto :EOF
