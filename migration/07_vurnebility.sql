USE klinik_sehat;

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