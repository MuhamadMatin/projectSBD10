-- create role
CREATE ROLE 'admin_klinik', 'dokter', 'resepsionis', 'kasir', 'manajer';

-- create user pegawai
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

-- role receptionis
GRANT INSERT, SELECT(id_pasien, nama, alamat, no_hp), UPDATE(nama, alamat, no_hp)
    ON klinik_sehat.pasien TO 'resepsionis';

-- add role user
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