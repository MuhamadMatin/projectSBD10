USE klinik_sehat;

-- view doctor
CREATE VIEW klinik_sehat.v_pasien_dokter AS
SELECT id_pasien, nama, alamat, no_hp
FROM klinik_sehat.pasien;

-- view manager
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