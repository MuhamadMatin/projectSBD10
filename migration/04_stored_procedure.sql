USE klinik_sehat;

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