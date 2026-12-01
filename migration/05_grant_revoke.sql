--   mysql -u budi -pbudi123 klinik_sehat
GRANT SELECT ON klinik_sehat.dokter TO 'dr_ani' WITH GRANT OPTION;

--   mysql -u dr_ani -pani123 klinik_sehat
GRANT SELECT ON klinik_sehat.dokter TO 'dr_rio';

--   mysql -u dr_rio -prio123 klinik_sehat
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;

--   mysql -u budi -pbudi123 klinik_sehat
REVOKE SELECT, GRANT OPTION ON klinik_sehat.dokter FROM 'dr_ani';

--   mysql -u dr_ani -pani123 klinik_sehat
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;

--   mysql -u dr_rio -prio123 klinik_sehat
SELECT id_dokter, nama, spesialis FROM klinik_sehat.dokter;