-- 00_compile_phase6.sql
-- Name: Cyusa Bruno | ID: 29844 | Group: D | Project: MuseumTrack

SHOW CON_NAME;
SHOW USER;

@plsql/triggers/01_holidays_and_audit.sql
@plsql/triggers/02_triggers.sql

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name IN (
    'PKG_AUDIT_CONTROL',
    'SP_LOG_SECURITY_EVENT',
    'FN_CHECK_DML_ALLOWED',
    'TRG_ARTWORKS_RESTRICT_DML',
    'TRG_CHECKS_RESTRICT_DML',
    'TRG_LOANS_COMPOUND_AUDIT'
)
ORDER BY object_type, object_name;
