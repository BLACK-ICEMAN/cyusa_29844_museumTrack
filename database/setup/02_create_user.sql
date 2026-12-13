-- 02_create_user.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

ALTER SESSION SET CONTAINER = d_29844_cyusa_museumtrack_db;

CREATE USER cyusa_admin IDENTIFIED BY cyusa;
GRANT DBA TO cyusa_admin;

-- CONNECT cyusa_admin/cyusa@localhost:1521/d_29844_cyusa_museumtrack_db
SHOW USER;
SHOW CON_NAME;