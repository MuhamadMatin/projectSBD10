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