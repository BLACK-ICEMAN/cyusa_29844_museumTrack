-- 03_tablespaces.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

ALTER SESSION SET CONTAINER = d_29844_cyusa_museumtrack_db;

CREATE TABLESPACE museumtrack_data
  DATAFILE 'museumtrack_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE museumtrack_idx
  DATAFILE 'museumtrack_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE museumtrack_temp
  TEMPFILE 'museumtrack_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER cyusa_admin
  DEFAULT TABLESPACE museumtrack_data
  TEMPORARY TABLESPACE museumtrack_temp
  QUOTA UNLIMITED ON museumtrack_data
  QUOTA UNLIMITED ON museumtrack_idx;