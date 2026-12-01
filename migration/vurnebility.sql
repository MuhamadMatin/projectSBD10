-- Login maya mysql -u maya -pmaya123 klinik_sehat
SELECT diagnosis FROM klinik_sehat.rekam_medis;

-- Login sinta mysql -u sinta -psinta123 klinik_sehat
SELECT * FROM klinik_sehat.rekam_medis;
SELECT id_pasien, nama, alamat, no_hp FROM klinik_sehat.pasien;


-- Login tono mysql -u tono -ptono123 klinik_sehat
UPDATE klinik_sehat.pembayaran SET status = 'LUNAS' WHERE id_bayar = 1;
UPDATE klinik_sehat.pembayaran SET total = 0 WHERE id_bayar = 1;

-- Login dr_ani mysql -u dr_ani -pani123 klinik_sehat
SELECT * FROM klinik_sehat.v_pasien_dokter;
SELECT * FROM klinik_sehat.pasien;

-- Login maya mysql -u maya -pmaya123 klinik_sehat
SELECT * FROM klinik_sehat.v_pendapatan_bulanan;

-- Login tono mysql -u tono -ptono123 klinik_sehat
SELECT * FROM klinik_sehat.pembayaran WHERE id_bayar = 2;
CALL klinik_sehat.bayar_lunas(2);
SELECT * FROM klinik_sehat.pembayaran WHERE id_bayar = 2;

-- Login budi mysql -u budi -pbudi123 klinik_sehat
GRANT SELECT ON klinik_sehat.dokter TO 'dr_ani' WITH GRANT OPTION;

-- Login dr_ani mysql -u dr_ani -pani123 klinik_sehat
GRANT SELECT ON klinik_sehat.dokter TO 'dr_rio';
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;

-- Login budi mysql -u budi -pbudi123 klinik_sehat
REVOKE SELECT, GRANT OPTION ON klinik_sehat.dokter FROM 'dr_ani';

-- Login dr_ani mysql -u dr_ani -pani123 klinik_sehat
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;

-- Login dr_rio mysql -u dr_rio -prio123 klinik_sehat
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;

-- Login budi mysql -u budi -pbudi123 klinik_sehat
-- nik without AES
SELECT
    id_pasien,
    nama,
    HEX(nik) AS encryption_nik,
    nik AS nik_raw_binary
FROM klinik_sehat.pasien;

-- decrypt
SELECT
    id_pasien,
    nama,
    CAST(AES_DECRYPT(nik, 'hacker_jangan_mencuri') AS CHAR) AS decrypt_nik
FROM klinik_sehat.pasien;

-- Login maya mysql -u maya -pmaya123 klinik_sehat
SELECT nama, spesialis, gaji FROM klinik_sehat.dokter;
SELECT * FROM klinik_sehat.v_gaji_spesialis_vulnerable;
SELECT * FROM klinik_sehat.v_gaji_spesialis_safe;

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
