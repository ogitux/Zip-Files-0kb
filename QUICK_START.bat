@echo off
REM ============================================
REM ZIP Checker - Quick Start Guide
REM ============================================

cls
echo.
echo ============================================
echo      ZIP INTEGRITY CHECKER - QUICK START
echo ============================================
echo.

echo 1. INSTALASI
echo.
echo   a) Download 7-Zip dari: https://www.7-zip.org/download.html
echo   b) Install ke lokasi default (C:\Program Files\7-Zip\)
echo   c) Restart computer
echo.
echo   Verifikasi:
echo   - Buka Command Prompt
echo   - Ketik: 7z
echo   - Jika muncul menu 7-Zip, installation OK
echo.

pause

cls

echo 2. KONFIGURASI PATH
echo.
echo   Edit script dengan Notepad:
echo   - Klik kanan check_zip_integrity.bat
echo   - Pilih "Edit with Notepad"
echo   - Cari baris: set "BACKUP_PATH=D:\Backup"
echo   - Ganti dengan path Anda
echo   - Simpan file (Ctrl+S)
echo.

pause

cls

echo 3. MENJALANKAN SCRIPT
echo.
echo   OPSI A - Default path (D:\Backup):
echo   - Double-click: check_zip_integrity.bat
echo.
echo   OPSI B - Custom path:
echo   - Double-click: check_zip_integrity_advanced.bat
echo   - Script akan minta input path
echo.
echo   OPSI C - Test tanpa delete:
echo   - Double-click: check_zip_integrity_testmode.bat
echo   - Cek file corrupt tanpa menghapus
echo.
echo   OPSI D - Setup wizard:
echo   - Double-click: setup_wizard.bat
echo   - Guided setup process
echo.

pause

cls

echo 4. HASIL LAPORAN
echo.
echo   Console output ditampilkan saat script running
echo.
echo   File log disimpan di:
echo   - corrupt_zip.log (main report)
echo   - zip_test_report.log (test mode)
echo.
echo   Isi log:
echo   - Timestamp setiap file checked
echo   - File yang corrupt dan alasannya
echo   - Summary statistik
echo.

pause

cls

echo 5. TROUBLESHOOTING
echo.
echo   ERROR: "7z.exe tidak ditemukan"
echo   SOLUSI:
echo   - Pastikan 7-Zip sudah diinstall
echo   - Restart computer
echo   - Atau set PATH environment variable
echo.

pause

cls

echo   ERROR: "Folder tidak ditemukan"
echo   SOLUSI:
echo   - Cek path di script benar
echo   - Pastikan folder benar-benar ada
echo   - Cek spelling dan drive letter
echo.

pause

cls

echo   ERROR: "File tidak terhapus"
echo   SOLUSI:
echo   - Close semua aplikasi yang buka file ZIP
echo   - Run script sebagai Administrator
echo   - Cek permission folder (read-only?)
echo   - Cek drive space cukup
echo.

pause

cls

echo 6. BEST PRACTICES
echo.
echo   SEBELUM JALANKAN:
echo   1) BACKUP data penting Anda!
echo   2) Test script di test folder dulu
echo   3) Monitor output dengan seksama
echo   4) Verify corrupt_zip.log sebelum approve delete
echo.

pause

cls

echo   SAAT JALANKAN:
echo   1) Close aplikasi yang akses backup folder
echo   2) Jangan disconnect drive
echo   3) Jangan restart computer saat running
echo   4) Monitor progress di console
echo.

pause

cls

echo   SESUDAH JALANKAN:
echo   1) Check corrupt_zip.log
echo   2) Verify deleted files memang corrupt
echo   3) Archive log untuk reference
echo   4) Update backup strategy
echo.

pause

cls

echo 7. AUTOMATION (OPTIONAL)
echo.
echo   Untuk jalankan otomatis harian:
echo   - Windows Key + R
echo   - Ketik: taskschd.msc
echo   - Klik "Create Basic Task"
echo   - Name: "Daily ZIP Check"
echo   - Trigger: Daily at 2:00 AM
echo   - Action: Program = cmd.exe
echo   - Arguments = /c "C:\path\to\script.bat"
echo.

pause

cls

echo 8. SCRIPT FILES
echo.
echo   check_zip_integrity.bat
echo   - Main script dengan hardcoded path
echo   - Paling simple, recommended untuk pemula
echo.
echo   check_zip_integrity_advanced.bat
echo   - Support custom path saat runtime
echo   - Better untuk multiple paths
echo.
echo   check_zip_integrity_testmode.bat
echo   - Test tanpa menghapus file
echo   - Gunakan untuk verify sebelum production
echo.
echo   setup_wizard.bat
echo   - Interactive setup dan configuration
echo   - Generate config file otomatis
echo.

pause

cls

echo 9. CONTOH WORKFLOW
echo.
echo   Step 1: Run setup_wizard.bat
echo   Step 2: Review recommended settings
echo   Step 3: Run check_zip_integrity_testmode.bat
echo   Step 4: Check zip_test_report.log
echo   Step 5: Jika OK, run check_zip_integrity.bat
echo   Step 6: Monitor output dan corrupt_zip.log
echo.

pause

cls

echo 10. SUPPORT
echo.
echo   Dokumentasi lengkap: README.md
echo   Log files: corrupt_zip.log (main folder)
echo   Questions? Review README.md atau test lagi
echo.
echo   Pastikan:
echo   - 7-Zip terinstall dengan benar
echo   - Path folder correct
echo   - Permissions OK
echo   - Backup data sudah dibuat
echo.

pause

cls

echo.
echo ============================================
echo              READY TO START!
echo ============================================
echo.
echo Pilih script yang ingin jalankan:
echo.
echo 1. check_zip_integrity.bat
echo 2. check_zip_integrity_advanced.bat
echo 3. check_zip_integrity_testmode.bat
echo 4. setup_wizard.bat
echo.
echo Atau ketik EXIT untuk keluar
echo.
pause

endlocal
exit /b 0
