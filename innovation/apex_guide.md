# Oracle APEX Integration Guide (Using the Same PDB Auth & PL/SQL Layer)

If your local Oracle 21c installation has **Oracle APEX + ORDS** enabled on `D_29844_CYUSA_MUSEUMTRACK_DB`:
1. Run `innovation/sql/01_app_users_auth.sql` in `CYUSA_ADMIN`.
2. In **APEX App Builder -> Shared Components -> Authentication Schemes -> Create -> Custom**:
   - **Authentication Function Name:** `apex_museumtrack_auth`
   - **PL/SQL Code:**
     ```sql
     FUNCTION apex_museumtrack_auth (
         p_username IN VARCHAR2,
         p_password IN VARCHAR2
     ) RETURN BOOLEAN IS
         v_role VARCHAR2(20);
     BEGIN
         SELECT role_code INTO v_role FROM app_users WHERE UPPER(username) = UPPER(p_username);
         RETURN fn_authenticate_user(v_role, p_username, p_password) = 'Y';
     EXCEPTION WHEN NO_DATA_FOUND THEN
         RETURN FALSE;
     END;
     ```
3. Create **Authorization Schemes** (`IS_ADMIN`, `IS_CURATOR`, `IS_CONSERVATOR`, `IS_CLERK`, `IS_BORROWER`) checking `app_users.role_code` for `:APP_USER`.
4. Bind Interactive Grids & Form Processes directly to `VW_AVAILABLE_ARTWORKS_RO`, `SP_REQUEST_LOAN`, `SP_RETURN_LOAN`, `SP_RENEW_LOAN`, and `SP_CREATE_APP_USER`.
