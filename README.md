# ZIP Integrity Checker - Dokumentasi Lengkap

## Daftar Isi
1. [Fitur Utama](#fitur-utama)
2. [Sistem Requirement](#sistem-requirement)
3. [Instalasi](#instalasi)
4. [Cara Penggunaan](#cara-penggunaan)
5. [Output Log](#output-log)
6. [Troubleshooting](#troubleshooting)

---

## Fitur Utama

✅ Scan rekursif semua file `.zip` di folder dan subfolder
✅ Validasi integritas menggunakan 7-Zip
✅ Deteksi berbagai jenis kerusakan:
   - CRC Error
   - Unexpected End of Archive
   - Cannot Open Archive
   - Empty Archive (0 KB)
   - Archive Error

✅ Auto-delete file ZIP yang corrupt
✅ Logging dengan timestamp
✅ Summary statistik lengkap
✅ Support path dengan spasi
✅ Compatible dengan berbagai Windows versi

---

## Sistem Requirement

### Windows Version
- Windows 7, 8, 10, 11
- Windows Server 2016, 2019, 2022

### Software Requirement
- **7-Zip** (WAJIB)
  - Download: https://www.7-zip.org/
  - Version: 19.x atau lebih baru
  - Installation: Standar di `C:\Program Files\7-Zip\` atau `C:\Program Files (x86)\7-Zip\`

### Minimum Space
- Minimal 100 MB free disk untuk menyimpan log

---

## Instalasi

### Step 1: Install 7-Zip
1. Download 7-Zip dari https://www.7-zip.org/download.html
2. Jalankan installer (pilih 32-bit atau 64-bit sesuai system)
3. Install di lokasi default (C:\Program Files\7-Zip\)
4. Finish dan restart computer (optional tapi recommended)

### Step 2: Copy Script
1. Copy file `check_zip_integrity.bat` ke folder mana saja
2. Atau letakkan di Desktop untuk mudah akses
3. Pastikan folder tidak memerlukan admin permission

### Step 3: Konfigurasi Path (Jika diperlukan)
1. Buka script dengan Notepad
2. Cari baris: `set "BACKUP_PATH=D:\Backup"`
3. Ganti `D:\Backup` dengan path folder yang ingin dicek
4. Simpan file

---

## Cara Penggunaan

### Metode 1: Default Path (D:\Backup)
```bash
check_zip_integrity.bat
```

### Metode 2: Custom Path (Ubah di script)
Edit script dan ubah baris:
```batch
set "BACKUP_PATH=D:\Backup"
```
Menjadi:
```batch
set "BACKUP_PATH=C:\MyBackups"
```

### Metode 3: Advanced Version dengan Custom Path
```bash
check_zip_integrity_advanced.bat "E:\Custom\Backup\Path"
```

### Step-by-Step Eksekusi

1. **Double-click** file `.bat`
2. **Console window** akan muncul
3. Script akan:
   - Mencari 7z.exe
   - Scan semua file `.zip`
   - Validasi integritas setiap file
   - Hapus file yang corrupt
   - Tampilkan summary
4. **Tekan Enter** untuk menutup window

---

## Output Log

### Format Output di Console

```
[2026-06-05 10:15:01]
Checking : D:\Backup\File1.zip
Status   : VALID

Checking : D:\Backup\SubFolder\File2.zip
Status   : CORRUPT
Error    : CRC Error
Action   : DELETED

=================================
             SUMMARY
=================================
Total ZIP     : 100
Valid ZIP     : 95
Corrupt ZIP   : 5
Deleted ZIP   : 5
=================================

[INFO] Pemeriksaan selesai!
[INFO] Log file: D:\Backup\corrupt_zip.log
```

### File Log: corrupt_zip.log

```
[2026-06-05 10:15:01] Pemeriksaan integritas ZIP dimulai
Lokasi target: D:\Backup

[2026-06-05 10:15:02] [CORRUPT] corrupted_file.zip
  Alasan: CRC Error
  Path  : D:\Backup\SubFolder\corrupted_file.zip
  Aksi  : DELETED

[2026-06-05 10:15:03] [CORRUPT] empty_archive.zip
  Alasan: Empty Archive (0 KB)
  Path  : D:\Backup\empty_archive.zip
  Aksi  : DELETED

=================================
             SUMMARY
=================================
Total ZIP     : 100
Valid ZIP     : 95
Corrupt ZIP   : 5
Deleted ZIP   : 5
=================================
```

### Interpretasi Summary

| Metric | Penjelasan |
|--------|-----------|
| Total ZIP | Jumlah semua file .zip yang ditemukan |
| Valid ZIP | File .zip yang passed validation |
| Corrupt ZIP | File .zip yang detected sebagai corrupt |
| Deleted ZIP | File .zip yang berhasil dihapus |

---

## Troubleshooting

### Error 1: "7z.exe tidak ditemukan"
**Solusi:**
1. Install 7-Zip dari https://www.7-zip.org/
2. Pilih custom installation path dan pastikan di default location
3. Restart computer
4. Jalankan script lagi

**Alternatif:**
- Tambahkan path 7z.exe ke Windows Environment Variable
- Atau copy 7z.exe ke folder System32

### Error 2: "Folder tidak ditemukan"
**Solusi:**
1. Cek path di script benar
2. Pastikan folder benar-benar ada dan accessible
3. Cek permission folder (Run as Administrator jika perlu)

### Error 3: Script tidak berjalan
**Solusi:**
1. Right-click script → Run as Administrator
2. Cek Windows Execution Policy:
   ```powershell
   Get-ExecutionPolicy
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Error 4: File tidak terhapus
**Solusi:**
1. File mungkin sedang digunakan (close semua aplikasi yang akses file)
2. Jalankan script sebagai Administrator
3. Cek permission folder (read-only?)

### Error 5: Banyak false positive (file valid dianggap corrupt)
**Solusi:**
1. Update 7-Zip ke versi terbaru
2. Test manual dengan: `7z t "file.zip"`
3. Jika file benar-benar valid, ada bug di script

---

## Advanced Features

### Cron Job / Task Scheduler

Buat automated check setiap hari/minggu:

1. **Buka Task Scheduler:**
   - Windows Key → Task Scheduler

2. **Create Basic Task:**
   - Name: "ZIP Integrity Check Daily"
   - Trigger: Daily at specific time
   - Action: Start a program
   - Program: `cmd.exe`
   - Arguments: `/c "C:\path\to\check_zip_integrity.bat"`

### Multiple Paths
Buat script wrapper untuk check multiple paths:

```batch
@echo off
echo Checking multiple backup locations...
call check_zip_integrity.bat "D:\Backup1"
call check_zip_integrity.bat "E:\Backup2"
call check_zip_integrity.bat "F:\Backup3"
echo All checks completed!
pause
```

### Email Notification (via 3rd party)
Combine dengan PowerShell untuk email notification:

```powershell
$logfile = "D:\Backup\corrupt_zip.log"
$content = Get-Content $logfile
Send-MailMessage -To "admin@example.com" -From "notification@example.com" -Subject "ZIP Check Report" -Body $content -SmtpServer "smtp.gmail.com"
```

---

## Tips & Tricks

### 1. Performance
- Script akan lambat jika ada ribuan file ZIP
- Untuk backup size > 1TB, pertimbangkan membagi per subfolder

### 2. Dry-Run (Cek tanpa delete)
Edit script, comment baris:
```batch
REM del "!ZIP_FILE!" >nul 2>&1
```

### 3. Customize Error Detection
Edit bagian error detection untuk menambah pattern baru:
```batch
findstr /i "YOUR_PATTERN" "!TEMP_LOG!" >nul 2>&1
if !errorlevel! equ 0 (
    set "STATUS=CORRUPT"
    set "ERROR_TYPE=Your Custom Error"
)
```

### 4. Exclude Tertentu
Tambahkan logic untuk skip file:
```batch
if "!ZIP_NAME!"=="IGNORE_THIS.zip" goto :SKIP_FILE
```

---

## Version History

### v2.0 (Current)
- Advanced version dengan custom path support
- Better error detection logic
- Improved logging format
- Support untuk path dengan spasi

### v1.0
- Initial release
- Basic validation dan deletion
- Summary statistics

---

## Support & Contact

Untuk pertanyaan atau issue:
1. Cek troubleshooting section
2. Verify 7-Zip installation
3. Test script dengan 1-2 file ZIP terlebih dahulu
4. Check corrupt_zip.log untuk detail error

---

## License & Disclaimer

Script ini disediakan AS-IS. User bertanggung jawab untuk:
- Backup data penting SEBELUM menjalankan script
- Verify bahwa file yang dihapus memang corrupt
- Test di environment test terlebih dahulu

**PENTING:** Script ini akan MENGHAPUS file yang corrupt!
Pastikan sudah backup data penting Anda.

---

**Last Updated:** 2026-06-05
**Script Version:** 2.0
