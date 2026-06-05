@echo off
REM ============================================
REM ZIP Integrity Checker - Test Mode (No Delete)
REM ============================================
REM Gunakan script ini untuk test tanpa menghapus
REM file yang corrupt, hanya untuk validasi
REM ============================================

setlocal enabledelayedexpansion
chcp 65001 >nul

REM ===== KONFIGURASI =====
set "BACKUP_PATH=%~1"
if "!BACKUP_PATH!"=="" (
    set "BACKUP_PATH=D:\Backup"
)

set "LOG_FILE=!BACKUP_PATH!\zip_test_report.log"
set "TEMP_LOG=!BACKUP_PATH!\temp_test.log"

REM ===== INISIALISASI COUNTER =====
set "COUNT_TOTAL=0"
set "COUNT_VALID=0"
set "COUNT_CORRUPT=0"

REM ===== CEK BACKUP PATH =====
if not exist "!BACKUP_PATH!" (
    echo [ERROR] Folder tidak ditemukan: !BACKUP_PATH!
    echo.
    pause
    exit /b 1
)

REM ===== CEK 7Z.EXE =====
echo.
echo ========================================
echo ZIP Integrity Checker - TEST MODE
echo ========================================
echo Test Path: !BACKUP_PATH!
echo.
echo [INFO] Mencari 7z.exe...

where 7z.exe >nul 2>&1
if errorlevel 1 (
    if not exist "C:\Program Files\7-Zip\7z.exe" (
        if not exist "C:\Program Files (x86)\7-Zip\7z.exe" (
            echo [ERROR] 7z.exe tidak ditemukan!
            pause
            exit /b 1
        ) else (
            set "SEVENZIP_PATH=C:\Program Files (x86)\7-Zip\7z.exe"
        )
    ) else (
        set "SEVENZIP_PATH=C:\Program Files\7-Zip\7z.exe"
    )
) else (
    set "SEVENZIP_PATH=7z.exe"
)

echo [OK] 7z.exe ditemukan
echo.

REM ===== BUAT LOG FILE =====
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set "MYDATE=%%c-%%a-%%b")
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set "MYTIME=%%a:%%b")
set "TIMESTAMP=!MYDATE! !MYTIME!"

if exist "!LOG_FILE!" del "!LOG_FILE!"

(
    echo [%TIMESTAMP%] TEST MODE - Pemeriksaan integritas ZIP (tanpa delete)
    echo Lokasi: !BACKUP_PATH!
    echo.
) >> "!LOG_FILE!"

echo [%TIMESTAMP%] Scanning ZIP files...
echo.

REM ===== MAIN LOOP =====
for /r "!BACKUP_PATH!" %%F in (*.zip) do (
    set "ZIP_FILE=%%F"
    set "ZIP_NAME=%%~nxF"
    
    set /a COUNT_TOTAL+=1
    
    REM Get file size
    for %%A in ("!ZIP_FILE!") do (
        set "FILE_SIZE=%%~zA"
        set "FILE_DATE=%%~tF"
    )
    
    REM Display current file
    echo Checking : !ZIP_FILE!
    echo Size     : !FILE_SIZE! bytes
    
    REM ===== CEK FILE SIZE =====
    if !FILE_SIZE! equ 0 (
        set "STATUS=CORRUPT"
        set "ERROR_TYPE=Empty Archive (0 KB)"
    ) else (
        REM ===== TEST INTEGRITAS DENGAN 7Z =====
        "!SEVENZIP_PATH!" t "!ZIP_FILE!" >"!TEMP_LOG!" 2>&1
        set "TEST_RESULT=!errorlevel!"
        
        REM Analisis hasil test
        set "STATUS=VALID"
        set "ERROR_TYPE="
        
        REM Cek berbagai jenis error
        findstr /i "CRC" "!TEMP_LOG!" >nul 2>&1
        if !errorlevel! equ 0 (
            set "STATUS=CORRUPT"
            set "ERROR_TYPE=CRC Error"
        )
        
        if "!STATUS!"=="VALID" (
            findstr /i "Unexpected End" "!TEMP_LOG!" >nul 2>&1
            if !errorlevel! equ 0 (
                set "STATUS=CORRUPT"
                set "ERROR_TYPE=Unexpected End of Archive"
            )
        )
        
        if "!STATUS!"=="VALID" (
            findstr /i "Cannot Open" "!TEMP_LOG!" >nul 2>&1
            if !errorlevel! equ 0 (
                set "STATUS=CORRUPT"
                set "ERROR_TYPE=Cannot Open Archive"
            )
        )
        
        if "!STATUS!"=="VALID" (
            findstr /i "ERROR" "!TEMP_LOG!" >nul 2>&1
            if !errorlevel! equ 0 (
                set "STATUS=CORRUPT"
                set "ERROR_TYPE=Archive Error"
            )
        )
        
        if "!STATUS!"=="VALID" (
            if not !TEST_RESULT! equ 0 (
                set "STATUS=CORRUPT"
                set "ERROR_TYPE=Archive Validation Failed"
            )
        )
    )
    
    REM Display result
    echo Status   : !STATUS!
    
    if "!STATUS!"=="CORRUPT" (
        echo Error    : !ERROR_TYPE!
        set /a COUNT_CORRUPT+=1
        
        (
            echo [TEST] CORRUPT - !ZIP_NAME!
            echo   Error : !ERROR_TYPE!
            echo   Path  : !ZIP_FILE!
            echo   Size  : !FILE_SIZE! bytes
            echo   NOTE  : File NOT deleted (test mode)
            echo.
        ) >> "!LOG_FILE!"
    ) else (
        set /a COUNT_VALID+=1
    )
    
    echo.
)

REM ===== DISPLAY SUMMARY =====
echo ========================================
echo              TEST SUMMARY
echo ========================================
echo Total ZIP     : !COUNT_TOTAL!
echo Valid ZIP     : !COUNT_VALID!
echo Corrupt ZIP   : !COUNT_CORRUPT!
echo ========================================
echo.
echo NOTE: Test mode - no files were deleted
echo Report saved to: !LOG_FILE!
echo.

REM ===== LOG SUMMARY =====
(
    echo ========================================
    echo              TEST SUMMARY
    echo ========================================
    echo Total ZIP     : !COUNT_TOTAL!
    echo Valid ZIP     : !COUNT_VALID!
    echo Corrupt ZIP   : !COUNT_CORRUPT!
    echo ========================================
    echo [%TIMESTAMP%] Test mode complete - no files deleted
) >> "!LOG_FILE!"

REM ===== CLEANUP =====
if exist "!TEMP_LOG!" del "!TEMP_LOG!"

echo [INFO] Test selesai. Report: !LOG_FILE!
echo.
pause

endlocal
exit /b 0
