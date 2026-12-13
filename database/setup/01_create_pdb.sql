-- 01_create_pdb.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SHOW CON_NAME;

-- Make sure the target directory exists on Windows first
HOST mkdir C:\APP\ORADATA\ORCL\D_29844_CYUSA_MUSEUMTRACK_DB

CREATE PLUGGABLE DATABASE d_29844_cyusa_museumtrack_db
  ADMIN USER pdb_seed_admin IDENTIFIED BY cyusa
  FILE_NAME_CONVERT = (
    'C:\APP\ORADATA\ORCL\PDBSEED\',
    'C:\APP\ORADATA\ORCL\D_29844_CYUSA_MUSEUMTRACK_DB\'
  );

ALTER PLUGGABLE DATABASE d_29844_cyusa_museumtrack_db OPEN;
ALTER PLUGGABLE DATABASE d_29844_cyusa_museumtrack_db SAVE STATE;

ALTER SESSION SET CONTAINER = d_29844_cyusa_museumtrack_db;
SHOW CON_NAME;