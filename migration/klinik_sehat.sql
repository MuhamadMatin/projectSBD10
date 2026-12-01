-- create DB
CREATE DATABASE klinik_sehat;

-- create table doctor
CREATE TABLE dokter (
    id_dokter INT PRIMARY KEY AUTO_INCREMENT,
    nama VARCHAR(80) NOT NULL,
    spesialis VARCHAR(50) NOT NULL,
    gaji DECIMAL(12,2) NOT NULL
) ENGINE=InnoDB;

-- create table patient
CREATE TABLE pasien (
    id_pasien INT PRIMARY KEY AUTO_INCREMENT,
    nama VARCHAR(80) NOT NULL,
    nik VARBINARY(255) NOT NULL,
    alamat TEXT,
    no_hp VARCHAR(20)
) ENGINE=InnoDB;

-- create table medical_record
CREATE TABLE rekam_medis (
    id_rm INT PRIMARY KEY AUTO_INCREMENT,
    id_pasien INT NOT NULL,
    id_dokter INT NOT NULL,
    tanggal DATE NOT NULL,
    diagnosis TEXT NOT NULL,
    resep TEXT,
    CONSTRAINT fk_rm_pasien FOREIGN KEY (id_pasien) REFERENCES pasien(id_pasien),
    CONSTRAINT fk_rm_dokter FOREIGN KEY (id_dokter) REFERENCES dokter(id_dokter)
) ENGINE=InnoDB;

-- create table payment
CREATE TABLE pembayaran (
    id_bayar INT PRIMARY KEY AUTO_INCREMENT,
    id_rm INT NOT NULL,
    total DECIMAL(12,2) NOT NULL,
    status ENUM('BELUM', 'LUNAS') NOT NULL DEFAULT 'BELUM',
    CONSTRAINT fk_bayar_rm FOREIGN KEY (id_rm) REFERENCES rekam_medis(id_rm)
) ENGINE=InnoDB;

-- create table users
CREATE TABLE users (
    id_user INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role_label VARCHAR(30) NOT NULL
) ENGINE=InnoDB;

-- seed doctor
INSERT INTO dokter (id_dokter, nama, spesialis, gaji) VALUES
(1,  'dr. Ani Wijaya',    'Umum',           12000000.00),
(2,  'dr. Rio Pratama',   'Anak',           16500000.00),
(3,  'dr. Dimas Santoso', 'Umum',           11500000.00),
(4,  'dr. Citra Lestari', 'Umum',           12500000.00),
(5,  'dr. Dina Marlina',  'Anak',           17000000.00),
(6,  'dr. Eko Saputra',   'Anak',           16000000.00),
(7,  'dr. Fajar Nugroho', 'Penyakit Dalam', 21000000.00),
(8,  'dr. Gita Permata',  'Penyakit Dalam', 22500000.00),
(9,  'dr. Hendra Kusuma', 'Penyakit Dalam', 20500000.00),
(10, 'dr. Irma Suryani',  'Saraf',          28500000.00);

-- seed AES key
SET @seed_aes_key = 'hacker_jangan_mencuri';

-- seed patients
INSERT INTO pasien (id_pasien, nama, nik, alamat, no_hp) VALUES
(1,  'Andi Fiktif',      AES_ENCRYPT('3578000000000001', @seed_aes_key), 'Jl. Contoh No. 1, Surabaya',    '081200000001'),
(2,  'Bintang Pratama',  AES_ENCRYPT('3578000000000002', @seed_aes_key), 'Jl. Melati No. 12, Surabaya',   '081200000002'),
(3,  'Cahya Dewi',       AES_ENCRYPT('3578000000000003', @seed_aes_key), 'Jl. Mawar No. 8, Sidoarjo',     '081200000003'),
(4,  'Darmawan Putra',   AES_ENCRYPT('3578000000000004', @seed_aes_key), 'Jl. Anggrek No. 25, Surabaya',  '081200000004'),
(5,  'Endah Kusuma',     AES_ENCRYPT('3578000000000005', @seed_aes_key), 'Jl. Kenanga No. 4, Gresik',     '081200000005'),
(6,  'Fikri Ramadhan',   AES_ENCRYPT('3578000000000006', @seed_aes_key), 'Jl. Flamboyan No. 9, Surabaya', '081200000006'),
(7,  'Galuh Larasati',   AES_ENCRYPT('3578000000000007', @seed_aes_key), 'Jl. Dahlia No. 17, Surabaya',   '081200000007'),
(8,  'Hadi Wijoyo',      AES_ENCRYPT('3578000000000008', @seed_aes_key), 'Jl. Kamboja No. 3, Sidoarjo',   '081200000008'),
(9,  'Intan Permatasari',AES_ENCRYPT('3578000000000009', @seed_aes_key), 'Jl. Cempaka No. 21, Surabaya',  '081200000009'),
(10, 'Joko Susanto',     AES_ENCRYPT('3578000000000010', @seed_aes_key), 'Jl. Teratai No. 6, Surabaya',   '081200000010');

-- seed medical_record
INSERT INTO rekam_medis (id_rm, id_pasien, id_dokter, tanggal, diagnosis, resep) VALUES
(1,  1,  1,  '2026-11-25', 'ISPA Ringan',                'Paracetamol 500mg 3x1, Vitamin C'),
(2,  2,  2,  '2026-11-26', 'Demam Berdarah Fase Awal',   'Oralit, Paracetamol Sirup, Monitoring Trombosit'),
(3,  3,  7,  '2026-11-27', 'Gastritis Akut',             'Omeprazole 20mg 2x1, Antasida'),
(4,  4,  10, '2026-11-28', 'Migrain Kronis',             'Sumatriptan 50mg, Istirahat Cukup'),
(5,  5,  1,  '2026-09-10', 'Hipertensi Derajat 1',       'Amlodipine 5mg 1x1'),
(6,  6,  3,  '2026-09-18', 'Faringitis Akut',            'Amoxicillin 500mg 3x1, Lozenges'),
(7,  7,  5,  '2026-10-05', 'Alergi Kulit Ringan',        'Cetirizine 10mg 1x1, Salep Hidrokortison'),
(8,  8,  8,  '2026-10-14', 'Dislipidemia',               'Simvastatin 10mg 1x1 malam'),
(9,  9,  4,  '2026-10-22', 'Influenza Musiman',          'Paracetamol 500mg, Dekongestan'),
(10, 10, 9,  '2026-11-04', 'Diabetes Mellitus Tipe 2',   'Metformin 500mg 2x1'),
(11, 1,  6,  '2026-11-12', 'Kontrol Imunisasi Anak',     'Suplemen Multivitamin'),
(12, 3,  10, '2026-11-19', 'Vertigo Perifer',            'Betahistine 6mg 3x1');

-- seed payment
INSERT INTO pembayaran (id_bayar, id_rm, total, status) VALUES
(1,  1,  150000.00, 'BELUM'),
(2,  2,  275000.00, 'BELUM'),
(3,  3,  320000.00, 'BELUM'),
(4,  4,  450000.00, 'BELUM'),
(5,  5,  200000.00, 'LUNAS'),
(6,  6,  175000.00, 'LUNAS'),
(7,  7,  225000.00, 'LUNAS'),
(8,  8,  350000.00, 'LUNAS'),
(9,  9,  160000.00, 'LUNAS'),
(10, 10, 400000.00, 'LUNAS'),
(11, 11, 185000.00, 'LUNAS'),
(12, 12, 420000.00, 'LUNAS');

-- seed users
INSERT INTO users (username, password, role_label) VALUES
('admin',   'passwordadmin',     'Admin Klinik'),
('dr_ani',  'passworddrani',     'Dokter'),
('sinta',   'passwordsinta',     'Resepsionis'),
('tono',    'passwordtono',      'Kasir'),
('maya',    'passwordmaya',      'Manajer');

-- create roles
CREATE ROLE 'admin_klinik', 'dokter', 'resepsionis', 'kasir', 'manajer';

-- create user employee
CREATE USER 'budi'   IDENTIFIED BY 'budi123';
CREATE USER 'dr_ani' IDENTIFIED BY 'ani123';
CREATE USER 'dr_rio' IDENTIFIED BY 'rio123';
CREATE USER 'sinta'  IDENTIFIED BY 'sinta123';
CREATE USER 'tono'   IDENTIFIED BY 'tono123';
CREATE USER 'maya'   IDENTIFIED BY 'maya123';

-- add base privilege to role
GRANT ALL PRIVILEGES ON klinik_sehat.* TO 'admin_klinik' WITH GRANT OPTION;
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'admin_klinik';
GRANT SELECT ON mysql.* TO 'admin_klinik';

-- role doctor
GRANT SELECT, INSERT ON klinik_sehat.rekam_medis TO 'dokter';

-- role resepsionis
GRANT INSERT, SELECT(id_pasien, nama, alamat, no_hp), UPDATE(nama, alamat, no_hp)
    ON klinik_sehat.pasien TO 'resepsionis';

-- add role to user
GRANT 'admin_klinik' TO 'budi';
GRANT 'dokter'       TO 'dr_ani', 'dr_rio';
GRANT 'resepsionis'  TO 'sinta';
GRANT 'kasir'        TO 'tono';
GRANT 'manajer'      TO 'maya';

SET DEFAULT ROLE ALL TO
    'budi',
    'dr_ani',
    'dr_rio',
    'sinta',
    'tono',
    'maya';

-- add role access to table payment
GRANT SELECT, UPDATE(status) ON klinik_sehat.pembayaran TO 'kasir';

-- view doctor without NIK
CREATE VIEW klinik_sehat.v_pasien_dokter AS
SELECT id_pasien, nama, alamat, no_hp
FROM klinik_sehat.pasien;

-- view manager summary LUNAS per-month
CREATE VIEW klinik_sehat.v_pendapatan_bulanan AS
SELECT
    DATE_FORMAT(rm.tanggal, '%Y-%m') AS bulan,
    COUNT(p.id_bayar) AS jumlah_transaksi,
    SUM(p.total) AS total_pendapatan
FROM klinik_sehat.pembayaran p
JOIN klinik_sehat.rekam_medis rm ON p.id_rm = rm.id_rm
WHERE p.status = 'LUNAS'
GROUP BY DATE_FORMAT(rm.tanggal, '%Y-%m');

-- only select view
GRANT SELECT ON klinik_sehat.v_pasien_dokter TO 'dokter';
GRANT SELECT ON klinik_sehat.v_pendapatan_bulanan TO 'manajer';

-- create procedure
DROP PROCEDURE klinik_sehat.bayar_lunas;

DELIMITER //
CREATE PROCEDURE klinik_sehat.bayar_lunas(IN p_id_bayar INT)
SQL SECURITY DEFINER
BEGIN
    UPDATE klinik_sehat.pembayaran
    SET status = 'LUNAS'
    WHERE id_bayar = p_id_bayar;
END //
DELIMITER ;

GRANT EXECUTE ON PROCEDURE klinik_sehat.bayar_lunas TO 'kasir';

-- view doctor salary vulnerable
CREATE VIEW klinik_sehat.v_gaji_spesialis_vulnerable AS
SELECT
    spesialis,
    COUNT(*) AS jumlah_dokter,
    ROUND(AVG(gaji), 2) AS rata_rata_gaji
FROM klinik_sehat.dokter
GROUP BY spesialis;

-- view doctor salary safe
CREATE VIEW klinik_sehat.v_gaji_spesialis_safe AS
SELECT
    spesialis,
    COUNT(*) AS jumlah_dokter,
    ROUND(AVG(gaji), 2) AS rata_rata_gaji
FROM klinik_sehat.dokter
GROUP BY spesialis
HAVING COUNT(*) >= 3;

GRANT SELECT ON klinik_sehat.v_gaji_spesialis_vulnerable TO 'manajer';
GRANT SELECT ON klinik_sehat.v_gaji_spesialis_safe TO 'manajer';