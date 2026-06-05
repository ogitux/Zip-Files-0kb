@echo off
REM ============================================
REM ZIP Integrity Checker Script
REM ============================================
REM Script untuk mengecek integritas file ZIP
REM Penulis: Admin
REM Tanggal: 2026-06-05
REM ============================================

setlocal enabledelayedexpansion
chcp 65001 >nul

REM ===== KONFIGURASI =====
set "BACKUP_PATH=D:\Backup"
set "LOG_FILE=%BACKUP_PATH%\corrupt_zip.log"
set "TEMP_LOG=%BACKUP_PATH%\temp_check.log"

REM ===== INISIALISASI COUNTER =====
set "COUNT_TOTAL=0"
set "COUNT_VALID=0"
set "COUNT_CORRUPT=0"
set "COUNT_DELETED=0"

REM ===== CEK 7Z.EXE =====
echo.
echo Memproses script pemeriksaan integritas ZIP...
echo Lokasi target: %BACKUP_PATH%
echo.

REM Cek apakah 7z.exe tersedia di system PATH
where 7z.exe >nul 2>&1
if errorlevel 1 (
    REM Coba cari 7z.exe di lokasi default
    if not exist "C:\Program Files\7-Zip\7z.exe" (
        if not exist "C:\Program Files (x86)\7-Zip\7z.exe" (
            echo [ERROR] 7z.exe tidak ditemukan di system!
            echo [ERROR] Pastikan 7-Zip sudah diinstal dan tersedia di PATH
            echo.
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

echo [INFO] 7z.exe ditemukan: !SEVENZIP_PATH!
echo.

REM ===== CEK BACKUP PATH =====
if not exist "%BACKUP_PATH%" (
    echo [ERROR] Folder tidak ditemukan: %BACKUP_PATH%
    pause
    exit /b 1
)

REM ===== HAPUS LOG LAMA =====
if exist "%LOG_FILE%" (
    del "%LOG_FILE%"
)

REM ===== BUAT HEADER LOG =====
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set "MYDATE=%%c-%%a-%%b")
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set "MYTIME=%%a:%%b")
set "TIMESTAMP=!MYDATE! !MYTIME!"

(
    echo [%TIMESTAMP%]
    echo Pemeriksaan integritas ZIP dimulai
    echo Lokasi: %BACKUP_PATH%
    echo.
) >> "%LOG_FILE%"

echo [%TIMESTAMP%]
echo Pemeriksaan integritas ZIP dimulai
echo Lokasi: %BACKUP_PATH%
echo.

REM ===== MAIN LOOP SCAN ZIP FILES =====
for /r "%BACKUP_PATH%" %%F in (*.zip) do (
    set "ZIP_FILE=%%F"
    set "ZIP_NAME=%%~nxF"
    
    REM Update counter total
    set /a COUNT_TOTAL+=1
    
    REM Cek ukuran file
    for %%A in ("!ZIP_FILE!") do (
        set "FILE_SIZE=%%~zA"
    )
    
    if !FILE_SIZE! equ 0 (
        REM File size 0 KB
        set "STATUS=CORRUPT"
        set "ERROR_TYPE=Empty Archive (0 KB)"
        echo Checking : !ZIP_FILE!
        echo Status   : !STATUS!
        echo Error    : !ERROR_TYPE!
        echo.
        
        (
            echo [ERROR] !ZIP_NAME!
            echo Alasan : !ERROR_TYPE!
            echo Path   : !ZIP_FILE!
        ) >> "%LOG_FILE%"
        
        REM Hapus file
        del "!ZIP_FILE!" >nul 2>&1
        if !errorlevel! equ 0 (
            set /a COUNT_DELETED+=1
            echo Action   : DELETED
            echo.
            (
                echo Aksi   : DELETED
                echo.
            ) >> "%LOG_FILE%"
        )
        
        set /a COUNT_CORRUPT+=1
    ) else (
        REM Gunakan 7z untuk test integritas
        "!SEVENZIP_PATH!" t "!ZIP_FILE!" >"%TEMP_LOG%" 2>&1
        
        REM Analisis hasil
        set "ZIP_ERROR="
        set "STATUS=VALID"
        
        for /f "delims=" %%L in ('findstr /i "ERROR CRC error Unexpected End Cannot Open" "%TEMP_LOG%"') do (
            set "ZIP_ERROR=%%L"
        )
        
        REM Cek error lebih detail
        findstr /i "CRC" "%TEMP_LOG%" >nul 2>&1
        if !errorlevel! equ 0 (
            set "STATUS=CORRUPT"
            set "ERROR_TYPE=CRC Error"
        )
        
        findstr /i "Unexpected End" "%TEMP_LOG%" >nul 2>&1
        if !errorlevel! equ 0 (
            set "STATUS=CORRUPT"
            set "ERROR_TYPE=Unexpected End of Archive"
        )
        
        findstr /i "Cannot Open" "%TEMP_LOG%" >nul 2>&1
        if !errorlevel! equ 0 (
            set "STATUS=CORRUPT"
            set "ERROR_TYPE=Cannot Open Archive"
        )
        
        findstr /i "ERROR" "%TEMP_LOG%" >nul 2>&1
        if !errorlevel! equ 0 (
            set "STATUS=CORRUPT"
            set "ERROR_TYPE=Archive Error"
        )
        
        REM Cek apakah 7z command gagal
        if !errorlevel! neq 0 (
            findstr /i "error" "%TEMP_LOG%" >nul 2>&1
            if !errorlevel! equ 0 (
                set "STATUS=CORRUPT"
                set "ERROR_TYPE=Archive Validation Failed"
            )
        )
        
        REM Tampilkan status
        echo Checking : !ZIP_FILE!
        echo Status   : !STATUS!
        
        if "!STATUS!"=="CORRUPT" (
            echo Error    : !ERROR_TYPE!
            echo.
            set /a COUNT_CORRUPT+=1
            
            REM Log hasil
            (
                echo [ERROR] !ZIP_NAME!
                echo Alasan : !ERROR_TYPE!
                echo Path   : !ZIP_FILE!
            ) >> "%LOG_FILE%"
            
            REM Hapus file corrupt
            del "!ZIP_FILE!" >nul 2>&1
            if !errorlevel! equ 0 (
                set /a COUNT_DELETED+=1
                echo Action   : DELETED
                echo.
                (
                    echo Aksi   : DELETED
                    echo.
                ) >> "%LOG_FILE%"
            )
        ) else (
            echo.
            set /a COUNT_VALID+=1
        )
    )
)

REM ===== SUMMARY =====
echo.
echo =================================
echo SUMMARY
echo =================================
echo Total ZIP     : !COUNT_TOTAL!
echo Valid ZIP     : !COUNT_VALID!
echo Corrupt ZIP   : !COUNT_CORRUPT!
echo Deleted ZIP   : !COUNT_DELETED!
echo =================================
echo.

REM ===== LOG SUMMARY =====
(
    echo.
    echo =================================
    echo SUMMARY
    echo =================================
    echo Total ZIP     : !COUNT_TOTAL!
    echo Valid ZIP     : !COUNT_VALID!
    echo Corrupt ZIP   : !COUNT_CORRUPT!
    echo Deleted ZIP   : !COUNT_DELETED!
    echo =================================
) >> "%LOG_FILE%"

REM ===== BERSIHKAN FILE TEMP =====
if exist "%TEMP_LOG%" (
    del "%TEMP_LOG%"
)

echo [INFO] Pemeriksaan selesai. Log disimpan di: %LOG_FILE%
echo.
pause

endlocal
exit /b 0
