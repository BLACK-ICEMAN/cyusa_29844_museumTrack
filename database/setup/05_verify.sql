-- 05_verify.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

ALTER SESSION SET CONTAINER = d_29844_cyusa_museumtrack_db;

-- EM Express port (last two digits of 29844 -> 5544)
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5544);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS em_https_port FROM dual;

SELECT name, open_mode FROM v$pdbs;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'CYUSA_ADMIN';

SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 1) AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 1) AS max_mb
FROM dba_data_files
WHERE tablespace_name IN ('MUSEUMTRACK_DATA', 'MUSEUMTRACK_IDX')
UNION ALL
SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 1) AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 1) AS max_mb
FROM dba_temp_files
WHERE tablespace_name = 'MUSEUMTRACK_TEMP';

SELECT name, log_mode FROM v$database;