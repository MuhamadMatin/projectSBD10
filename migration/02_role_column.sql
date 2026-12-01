-- add role access to table payment
GRANT SELECT, UPDATE(status) ON klinik_sehat.pembayaran TO 'kasir';