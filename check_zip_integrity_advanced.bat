@echo off
REM ============================================
REM ZIP Integrity Checker - Advanced Version
REM ============================================
REM Script untuk mengecek integritas file ZIP
REM Dengan support custom path dan config file
REM ============================================

setlocal enabledelayedexpansion
chcp 65001 >nul

REM ===== VARIABLE DECLARATION =====
set "SCRIPT_VERSION=2.0"
set "BACKUP_PATH="
set "LOG_FILE="
set "TEMP_LOG="
set "SEVENZIP_PATH="
set "COUNT_TOTAL=0"
set "COUNT_VALID=0"
set "COUNT_CORRUPT=0"
set "COUNT_DELETED=0"

REM ===== PARSE COMMAND LINE ARGUMENTS =====
if not "%~1"=="" (
    set "BACKUP_PATH=%~1"
) else (
    set "BACKUP_PATH=D:\Backup"
)

REM ===== SETUP LOG FILES =====
set "LOG_FILE=!BACKUP_PATH!\corrupt_zip.log"
set "TEMP_LOG=!BACKUP_PATH!\temp_check.log"

REM ===== CEK BACKUP PATH =====
if not exist "!BACKUP_PATH!" (
    echo [ERROR] Folder tidak ditemukan: !BACKUP_PATH!
    echo.
    echo Penggunaan:
    echo   %0
    echo     atau
    echo   %0 "D:\Path\To\Backup"
    echo.
    pause
    exit /b 1
)

REM ===== DISPLAY HEADER =====
cls
echo.
echo ============================================
echo ZIP Integrity Checker v!SCRIPT_VERSION!
echo ============================================
echo.
echo Lokasi target : !BACKUP_PATH!
echo.

REM ===== CEK 7Z.EXE =====
echo [INFO] Mencari 7z.exe...
where 7z.exe >nul 2>&1
if !errorlevel! equ 0 (
    set "SEVENZIP_PATH=7z.exe"
    echo [OK] 7z.exe ditemukan di PATH
) else (
    if exist "C:\Program Files\7-Zip\7z.exe" (
        set "SEVENZIP_PATH=C:\Program Files\7-Zip\7z.exe"
        echo [OK] 7z.exe ditemukan di: C:\Program Files\7-Zip\7z.exe
    ) else if exist "C:\Program Files (x86)\7-Zip\7z.exe" (
        set "SEVENZIP_PATH=C:\Program Files (x86)\7-Zip\7z.exe"
        echo [OK] 7z.exe ditemukan di: C:\Program Files ^(x86^)\7-Zip\7z.exe
    ) else (
        echo [ERROR] 7z.exe tidak ditemukan!
        echo.
        echo Solusi:
        echo 1. Instal 7-Zip dari https://www.7-zip.org/
        echo 2. Atau tambahkan lokasi 7z.exe ke sistem PATH
        echo.
        pause
        exit /b 1
    )
)

echo.
echo [INFO] Menghapus log lama...
if exist "!LOG_FILE!" del "!LOG_FILE!"

REM ===== BUAT TIMESTAMP =====
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set "MYDATE=%%c-%%a-%%b")
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set "MYTIME=%%a:%%b")
set "TIMESTAMP=!MYDATE! !MYTIME!"

REM ===== WRITE LOG HEADER =====
(
    echo [%TIMESTAMP%] Pemeriksaan integritas ZIP dimulai
    echo Lokasi target: !BACKUP_PATH!
    echo Versi script: !SCRIPT_VERSION!
    echo.
) >> "!LOG_FILE!"

echo [%TIMESTAMP%] Mulai memindai file ZIP...
echo.

REM ===== MAIN LOOP =====
for /r "!BACKUP_PATH!" %%F in (*.zip) do (
    set "ZIP_FILE=%%F"
    set "ZIP_NAME=%%~nxF"
    set "ZIP_PARENT=%%~dpF"
    
    set /a COUNT_TOTAL+=1
    
    REM Get file size
    for %%A in ("!ZIP_FILE!") do (
        set "FILE_SIZE=%%~zA"
    )
    
    REM Display current file
    echo Checking : !ZIP_FILE!
    
    REM ===== CEK FILE SIZE =====
    if !FILE_SIZE! equ 0 (
        set "STATUS=CORRUPT"
        set "ERROR_TYPE=Empty Archive (0 KB)"
        echo Status   : !STATUS!
        echo Error    : !ERROR_TYPE!
        echo Action   : DELETED
        echo.
        
        set /a COUNT_CORRUPT+=1
        
        (
            echo [%TIMESTAMP%] [CORRUPT] !ZIP_NAME!
            echo   Alasan: !ERROR_TYPE!
            echo   Path  : !ZIP_FILE!
            echo   Aksi  : DELETED
            echo.
        ) >> "!LOG_FILE!"
        
        del "!ZIP_FILE!" >nul 2>&1
        set /a COUNT_DELETED+=1
        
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
        
        REM Display status
        echo Status   : !STATUS!
        
        if "!STATUS!"=="CORRUPT" (
            echo Error    : !ERROR_TYPE!
            echo Action   : DELETED
            echo.
            
            set /a COUNT_CORRUPT+=1
            
            (
                echo [%TIMESTAMP%] [CORRUPT] !ZIP_NAME!
                echo   Alasan: !ERROR_TYPE!
                echo   Path  : !ZIP_FILE!
                echo   Aksi  : DELETED
                echo.
            ) >> "!LOG_FILE!"
            
            del "!ZIP_FILE!" >nul 2>&1
            set /a COUNT_DELETED+=1
        ) else (
            echo.
            set /a COUNT_VALID+=1
        )
    )
)

REM ===== DISPLAY SUMMARY =====
echo.
echo =================================
echo             SUMMARY
echo =================================
echo Total ZIP     : !COUNT_TOTAL!
echo Valid ZIP     : !COUNT_VALID!
echo Corrupt ZIP   : !COUNT_CORRUPT!
echo Deleted ZIP   : !COUNT_DELETED!
echo =================================
echo.

REM ===== WRITE SUMMARY TO LOG =====
(
    echo.
    echo =================================
    echo             SUMMARY
    echo =================================
    echo Total ZIP     : !COUNT_TOTAL!
    echo Valid ZIP     : !COUNT_VALID!
    echo Corrupt ZIP   : !COUNT_CORRUPT!
    echo Deleted ZIP   : !COUNT_DELETED!
    echo =================================
    echo [%TIMESTAMP%] Pemeriksaan selesai
) >> "!LOG_FILE!"

REM ===== CLEANUP TEMP FILES =====
if exist "!TEMP_LOG!" del "!TEMP_LOG!"

echo [INFO] Pemeriksaan selesai!
echo [INFO] Log file: !LOG_FILE!
echo.
pause

endlocal
exit /b 0
