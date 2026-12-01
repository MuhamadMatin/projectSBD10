# Klinik Sehat - Database Security Lab (Tugas Praktikum Minggu 10 Sitem Basis Data)

Proyek ini dibuat untuk memenuhi **Tugas Praktikum Kelompok Minggu 10: Database Security** pada mata kuliah **Sistem Basis Data (CAK2CAB3)**, Prodi S1 Informatika, Telkom University Surabaya.

---

## Tujuan

Studi kasus proyek ini adalah pengamanan database **"Klinik Sehat"** pada **MySQL 8**. Sebelumnya, seluruh pegawai (admin, dokter, resepsionis, kasir, dan manajer) mengakses sistem memakai satu akun superuser yang sama (`root`), sehingga terjadi berbagai celah keamanan (resepsionis bisa membaca diagnosis pasien, kasir bisa mengubah total tagihan, NIK pasien tersimpan terbuka, login aplikasi rentan SQL Injection, dan data agregasi membocorkan gaji individu).

Proyek ini mengimplementasikan dan membuktikan secara langsung seluruh kontrol keamanan database sesuai **Langkah 1 s/d Langkah 9** pada panduan praktikum:

1. **Analisis Ancaman CIA** (_Confidentiality, Integrity, Availability_).
2. **RBAC (_Role-Based Access Control_):** 5 role & 6 akun pegawai MySQL (hak akses diberikan ke _role_, bukan langsung ke _user_).
3. **Column-Level Privilege:** pembatasan hak `UPDATE(status)` khusus kasir agar tidak bisa mengubah kolom `total`.
4. **View & Data Masking:** `v_pasien_dokter` (tanpa kolom `nik`) dan `v_pendapatan_bulanan` (ringkasan transaksi `LUNAS`).
5. **Stored Procedure:** `bayar_lunas(id_bayar)` (`SQL SECURITY DEFINER`) untuk pelunasan aman.
6. **DAC (_Discretionary Access Control_):** simulasi `WITH GRANT OPTION`, penerusan izin, `REVOKE`, dan pembuktian perilaku khusus MySQL 8 (_orphan privilege_).
7. **Enkripsi Data (_Encryption at Rest_):** enkripsi kolom `nik` memakai `AES_ENCRYPT()` / `AES_DECRYPT()` dengan kunci yang disimpan terpisah di `.env` (tidak di-hardcode di kode PHP).
8. **Pencegahan SQL Injection (Aplikasi PHP):** perbandingan halaman login versi **tidak aman** (`login2.php` — string concatenation) vs **aman** (`login.php` — `mysqli_prepare` Prepared Statement) beserta halaman hasil login (`index.php`) yang hanya menampilkan data user tanpa password.
9. **Mitigasi Kebocoran Ringkasan (_Inference / Aggregation Attack_):** pencegahan kebocoran gaji dokter spesialis tunggal (`Saraf`) dengan `HAVING COUNT(*) >= 3`.

---

## Struktur Proyek

```text
tugasSBDWeek10/
├── .env                                    # Konfigurasi lokal & AES_SECRET_KEY (diabaikan Git)
├── .env.example                            # Template variabel environment
├── .gitignore                              # Mengecualikan .env
├── config.php                              # Parser .env & koneksi mysqli ($conn) ke klinik_sehat
├── login.php                               # Halaman Login AMAN (mysqli Prepared Statement)
├── login2.php                              # Halaman Login TIDAK AMAN (rentan SQL Injection)
├── index.php                               # Halaman setelah login (data semua user tanpa password)
├── prd.md                                  # Dokumen spesifikasi awal
├── flow.md                                 # Dokumen alur praktikum
├── readme.md                               # Dokumentasi panduan ini
└── migration/
    ├── klinik_sehat.sql                    # File SQL UTAMA gabungan utuh (re-runnable 0 error)
    ├── vurnebility.sql                     # Gabungan seluruh query pengujian bukti (Langkah 2-9)
    ├── 00_setup_database_dan_seed.sql      # Tahap 0: Buat DB, 5 tabel, & seed >= 10 baris/tabel
    ├── 01_role_user.sql                    # Tahap 1 (Langkah 2 PDF): 5 Role & 6 User RBAC
    ├── 02_role_column.sql                  # Tahap 2 (Langkah 3 PDF): Hak akses per kolom kasir
    ├── 03_view.sql                         # Tahap 3 (Langkah 4 PDF): View dokter & manajer
    ├── 04_stored_procedure.sql             # Tahap 4 (Langkah 5 PDF): Stored procedure bayar_lunas
    ├── 05_grant_revoke.sql                 # Tahap 5 (Langkah 6 PDF): Uji DAC GRANT OPTION & REVOKE
    ├── 06_encryption.sql                   # Tahap 6 (Langkah 7 PDF): Bukti enkripsi & dekripsi NIK
    └── 07_vurnebility.sql                  # Tahap 7 (Langkah 9 PDF): View agregasi rentan vs aman
```

---

## Prasyarat & Cara Instalasi

### Prasyarat

- **Laragon** / **XAMPP** dengan **PHP 8.1+** (diuji pada PHP 8.2) dan **MySQL 8.0+** (diuji pada MySQL 8.0.30).
  > _Penting:_ Pastikan DBMS yang aktif adalah **MySQL 8.0+** (bukan MariaDB lama) agar fitur `CREATE ROLE`, `SET DEFAULT ROLE ALL`, dan `ROLE_ADMIN` berjalan sesuai spesifikasi.
- DBMS kesukaan kalian seperti **phpMyAdmin**, **DBeaver**, **Navicat** atau **Terminal MySQL**

### Instalasi

1. Letakkan folder proyek `tugasSBDWeek10` di direktori kerja/web server Anda (misalnya `d:\Eksperimen\tugasSBDWeek10` atau `C:\laragon\www\tugasSBDWeek10`).
2. Salin `.env.example` menjadi `.env` (jika belum ada), lalu isi dengan nilai berikut:
   ```ini
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_NAME=klinik_sehat
   AES_SECRET_KEY=hacker_jangan_mencuri
   ```
   > Nilai `AES_SECRET_KEY` harus sama dengan `@seed_aes_key` pada script SQL agar proses dekripsi NIK berhasil.
3. Jalankan **Laragon** dan klik **Start All** untuk mengaktifkan **Apache** dan **MySQL 8**.

---

## Import SQL

Anda dapat memilih **Opsi A (1 file gabungan utuh)** atau **Opsi B (bertahap per langkah)**.

### Opsi A — Import 1 File Utama (`migration/klinik_sehat.sql`)

File ini sudah _idempotent_ (memakai `DROP ... IF EXISTS`) sehingga aman dijalankan ulang dari awal.

- **Via phpMyAdmin:**
  1. Buka `http://localhost/phpmyadmin` dan login sebagai `root`.
  2. Klik tab **Import** di bar atas.
  3. Klik **Choose File**, pilih `migration/klinik_sehat.sql`.
  4. Klik tombol **Import / Go** di bagian bawah.
- **Via Terminal / PowerShell:**
  ```powershell
  Get-Content migration\klinik_sehat.sql | mysql -u root
  ```

### Opsi B — Import Bertahap per File (`00_` s/d `07_`)

Jika ingin mendemonstrasikan pembuatan database tahap demi tahap:

1. Jika database/role lama belum pernah dibuat, hapus atau tambahkan `IF EXISTS` pada baris `DROP` di `00_setup_database_dan_seed.sql`.
2. Jalankan berurutan sebagai `root` (untuk `04_stored_procedure.sql` yang memakai `DELIMITER //`, gunakan menu **Import** di phpMyAdmin agar tidak terkena error delimiter):
   ```powershell
   Get-Content migration\00_setup_database_dan_seed.sql | mysql -u root
   Get-Content migration\01_role_user.sql               | mysql -u root
   Get-Content migration\02_role_column.sql             | mysql -u root
   Get-Content migration\03_view.sql                    | mysql -u root
   Get-Content migration\04_stored_procedure.sql        | mysql -u root
   Get-Content migration\07_vurnebility.sql             | mysql -u root
   ```
3. File `05_grant_revoke.sql` dan `06_encryption.sql` dijalankan secara interaktif per akun pada tahap pembuktian (bagian 6 di bawah).

> **Catatan Jika Muncul Error `#1396 - Operation CREATE ROLE failed`:**
> Role dan User di MySQL 8 bersifat global (disimpan di `mysql.user`, bukan di dalam `klinik_sehat`). Jalankan reset `DROP USER IF EXISTS` & `DROP ROLE IF EXISTS` terlebih dahulu (atau langsung import `migration/klinik_sehat.sql`).

---

## Menjalankan Kode Web PHP (Langkah 8)

Pastikan **MySQL 8 di Laragon sudah aktif** dan `migration/klinik_sehat.sql` sudah di-import.

### Cara 1 — Menggunakan Built-in PHP Server (Paling Praktis)

Jalankan perintah berikut di terminal dari dalam folder proyek:

```powershell
php -S localhost:8080
```

Lalu buka di browser:

- **Login Aman (Prepared Statement):** `http://localhost:8080/login.php`
- **Login Tidak Aman (SQL Injection):** `http://localhost:8080/login2.php`
- **Halaman Hasil Login:** `http://localhost:8080/index.php` _(otomatis redirect ke `login.php` jika belum login)_

### Cara 2 — Menggunakan Apache Laragon

Jika folder proyek berada di dalam `C:\laragon\www\tugasSBDWeek10`, cukup buka:

- `http://localhost/tugasSBDWeek10/login.php`
- `http://localhost/tugasSBDWeek10/login2.php`

---

## Pengambilan Bukti

### Daftar Akun MySQL (Untuk Langkah 2–7 & 9)

| Role           | Username MySQL     | Password           | Hak Akses Utama                                                         |
| :------------- | :----------------- | :----------------- | :---------------------------------------------------------------------- |
| `admin_klinik` | `budi`             | `budi123`          | Semua tabel `klinik_sehat`, membuat user/role, audit grants             |
| `dokter`       | `dr_ani`, `dr_rio` | `ani123`, `rio123` | `SELECT`/`INSERT` `rekam_medis`, `SELECT` `v_pasien_dokter` (tanpa NIK) |
| `resepsionis`  | `sinta`            | `sinta123`         | `INSERT` pasien, `SELECT`/`UPDATE` (`nama`, `alamat`, `no_hp`)          |
| `kasir`        | `tono`             | `tono123`          | `SELECT` & `UPDATE(status)` `pembayaran`, `EXECUTE bayar_lunas`         |
| `manajer`      | `maya`             | `maya123`          | `SELECT` `v_pendapatan_bulanan` & view ringkasan gaji dokter            |

### Daftar Akun Login Aplikasi Web (Tabel `users`)

| Username | Password        | Role         |
| :------- | :-------------- | :----------- |
| `admin`  | `passwordadmin` | Admin Klinik |
| `dr_ani` | `passworddrani` | Dokter       |
| `sinta`  | `passwordsinta` | Resepsionis  |
| `tono`   | `passwordtono`  | Kasir        |
| `maya`   | `passwordmaya`  | Manajer      |

> **Tips phpMyAdmin:** Agar bisa logout dan login berganti akun di phpMyAdmin, pastikan `$cfg['Servers'][$i]['auth_type'] = 'cookie';` di `config.inc.php` phpMyAdmin. Sebagai alternatif yang lebih cepat, gunakan Terminal Laragon (`mysql -u <user> -p<pass> klinik_sehat`).

---

### Langkah 1 — Role dan User / RBAC

- **Referensi file:** `migration/01_role_user.sql` atau `migration/vurnebility.sql` blok `[01]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`maya`** (`maya123`).
  2. Jalankan:
     ```sql
     SELECT diagnosis FROM klinik_sehat.rekam_medis;
     ```
  3. **Bukti Diharapkan:** Error **`#1142 - SELECT command denied to user 'maya' for table 'rekam_medis'`**.

---

### Langkah 2 — Hak Akses per Kolom

- **Referensi file:** `migration/02_role_column.sql` atau `migration/vurnebility.sql` blok `[02]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`tono`** (`tono123`).
  2. Uji aksi sah (**BERHASIL**):
     ```sql
     UPDATE klinik_sehat.pembayaran SET status = 'LUNAS' WHERE id_bayar = 1;
     ```
  3. Uji aksi ilegal (**DITOLAK — `#1143`**):
     ```sql
     UPDATE klinik_sehat.pembayaran SET total = 0 WHERE id_bayar = 1;
     ```
  4. **Bukti Diharapkan:** Screenshot kedua hasil (berhasil pada `status`, ditolak pada `total`).

---

### Langkah 3 — Penyembunyian Data dengan View

- **Referensi file:** `migration/03_view.sql` atau `migration/vurnebility.sql` blok `[03]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`dr_ani`** (`ani123`):
     - `SELECT * FROM klinik_sehat.v_pasien_dokter;` → **BERHASIL** (kolom `nik` tidak tampil).
     - `SELECT * FROM klinik_sehat.pasien;` → **DITOLAK (`#1142`)**.
  2. Login sebagai **`maya`** (`maya123`):
     - `SELECT * FROM klinik_sehat.v_pendapatan_bulanan;` → **BERHASIL** (tampil ringkasan pendapatan bulanan berstatus `LUNAS`).

---

### Langkah 4 — Stored Procedure `bayar_lunas`

- **Referensi file:** `migration/04_stored_procedure.sql` atau `migration/vurnebility.sql` blok `[04]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`tono`** (`tono123`).
  2. Cek status awal, panggil prosedur, lalu cek sesudahnya:
     ```sql
     SELECT * FROM klinik_sehat.pembayaran WHERE id_bayar = 2;
     CALL klinik_sehat.bayar_lunas(2);
     SELECT * FROM klinik_sehat.pembayaran WHERE id_bayar = 2;
     ```
  3. **Bukti Diharapkan:** Status `id_bayar = 2` berubah dari `'BELUM'` menjadi `'LUNAS'`, disertai penjelasan 2–3 kalimat mengapa Stored Procedure lebih aman daripada `UPDATE` langsung (hanya mengizinkan 1 aksi tetap `SET status = 'LUNAS'`, mencegah perubahan balik ke `'BELUM'` atau `UPDATE` tanpa `WHERE`, serta menyembunyikan akses tulis langsung ke tabel asli).

---

### Langkah 5 — DAC (`GRANT OPTION` & `REVOKE`)

- **Referensi file:** `migration/05_grant_revoke.sql` atau `migration/vurnebility.sql` blok `[05]`.
- **Cara Uji & Bukti Screenshot (ganti login di setiap tahap!):**
  1. Login **`budi`** (`budi123`) → jalankan:
     ```sql
     GRANT SELECT ON klinik_sehat.dokter TO 'dr_ani' WITH GRANT OPTION;
     ```
  2. Login **`dr_ani`** (`ani123`) → teruskan izin:
     ```sql
     GRANT SELECT ON klinik_sehat.dokter TO 'dr_rio';
     ```
  3. Login **`dr_rio`** (`rio123`) → verifikasi pra-revoke (**BERHASIL**):
     ```sql
     SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;
     ```
  4. Login **`budi`** (`budi123`) → cabut izin `dr_ani`:
     ```sql
     REVOKE SELECT, GRANT OPTION ON klinik_sehat.dokter FROM 'dr_ani';
     ```
  5. Login **`dr_ani`** (`ani123`) → jalankan `SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;` → **DITOLAK (`#1142`)**.
  6. Login **`dr_rio`** (`rio123`) → jalankan `SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;` → **MASIH BERHASIL**.
  7. **Penjelasan Wajib Laporan (Catatan MySQL):** MySQL 8 tidak mendukung klausa `RESTRICT` maupun `CASCADE` pada `REVOKE` dan tidak melacak rantai dependensi _grant_. Akibatnya, pencabutan izin `dr_ani` menyisakan _orphan privilege_ pada `dr_rio`, berbeda dengan PostgreSQL (`RESTRICT` menolak pencabutan, `CASCADE` ikut mencabut izin `dr_rio`). Admin MySQL wajib mencabut izin `dr_rio` secara manual (`REVOKE SELECT ON klinik_sehat.dokter FROM 'dr_rio';`).

---

### Langkah 6 — Enkripsi Kolom NIK

- **Referensi file:** `migration/06_encryption.sql` atau `migration/vurnebility.sql` blok `[06]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`budi`** (`budi123`).
  2. Bukti **(a) Tanpa kunci** (karakter biner acak / hex):
     ```sql
     SELECT id_pasien, nama, HEX(nik) AS encryption_nik, nik AS nik_raw_binary
     FROM klinik_sehat.pasien;
     ```
  3. Bukti **(b) Dengan kunci yang benar** (hasil dekripsi kembali ke NIK asli):
     ```sql
     SELECT id_pasien, nama, CAST(AES_DECRYPT(nik, 'hacker_jangan_mencuri') AS CHAR) AS decrypt_nik
     FROM klinik_sehat.pasien;
     ```
  4. **Penjelasan Wajib Laporan:** Kunci enkripsi harus disimpan di file `.env` / _Environment Variables_ (yang dikecualikan di `.gitignore`) atau layanan **KMS / Secrets Manager**, dan **tidak boleh ditulis (_hardcoded_) di dalam kode program** agar database tetap aman apabila source code bocor.

---

### Langkah 7 — SQL Injection Login PHP

- **Referensi file:** `login2.php` (Versi Rawan), `login.php` (Versi Aman), dan `index.php`.
- **Cara Uji & Bukti Screenshot di Browser:**
  1. Buka **`login2.php`** (Tidak Aman):
     - Masukkan Username: `admin`
     - Masukkan Password: `' OR '1'='1` _(klik tombol **Lihat** jika ingin payload tampil jelas saat screenshot)_
     - Klik **Login** → **BERHASIL BYPASS** dan masuk ke **`index.php`** (menampilkan `"Berhasil Login"` dan semua data user tanpa password).
     - Klik **Logout** lalu klik tombol **`Login (login.php)`**.
  2. Buka **`login.php`** (Aman — `mysqli_prepare`):
     - Masukkan Username: `admin`
     - Masukkan Password: `' OR '1'='1`
     - Klik **Login** → **DITOLAK** (`Username atau password salah.`).
  3. _(Uji login valid)_ Di `login.php`, masukkan `admin` / `passwordadmin` → **BERHASIL LOGIN** ke `index.php`.

---

### Langkah 8 — Kebocoran Lewat Data Ringkasan

- **Referensi file:** `migration/07_vurnebility.sql` atau `migration/vurnebility.sql` blok `[07]`.
- **Cara Uji & Bukti Screenshot:**
  1. Login sebagai **`maya`** (`maya123`):
     - Bukti `maya` tetap dilarang baca tabel mentah: `SELECT nama, spesialis, gaji FROM klinik_sehat.dokter;` → **DITOLAK (`#1142`)**.
     - Query **Rentan (Bocor)**:
       ```sql
       SELECT * FROM klinik_sehat.v_gaji_spesialis_vulnerable;
       ```
       → Spesialis **`Saraf`** memiliki `jumlah_dokter = 1`, sehingga `rata_rata_gaji` (`28500000.00`) membocorkan gaji pasti satu dokter tersebut.
     - Query **Solusi Aman** (`HAVING COUNT(*) >= 3`):
       ```sql
       SELECT * FROM klinik_sehat.v_gaji_spesialis_safe;
       ```
       → Spesialis **`Saraf`** otomatis disembunyikan sehingga gaji individu tidak bocor.
