-- 04_archive_log.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

/*
  Archive logging cannot be turned on for a single PDB alone because redo logs
  and archived redo logs belong to the whole Container Database (CDB), not to
  individual PDBs. Changing LOG_MODE requires SYSDBA at CDB$ROOT and a full
  database restart (MOUNT -> ALTER DATABASE ARCHIVELOG -> OPEN).
*/

SELECT name, log_mode FROM v$database;

-- Only for a local personal install (never run on a shared lab server):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;