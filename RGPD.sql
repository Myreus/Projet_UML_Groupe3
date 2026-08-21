USE R_Manager;
DELIMITER $$

CREATE EVENT IF NOT EXISTS evt_purge_users
ON SCHEDULE EVERY 1 DAY
STARTS (CURRENT_DATE + INTERVAL 1 DAY)
DO
BEGIN
    DECLARE v_anon_id INT;
    
    SELECT Id_Retention_State INTO v_anon_id
        FROM Retention_State WHERE Name_Retention_State = 'Anonymise';

    DROP TEMPORARY TABLE IF EXISTS tmp_purge_targets;

    CREATE TEMPORARY TABLE tmp_purge_targets AS
    SELECT u.Id_User
    FROM Users u
    WHERE u.Purge_Date IS NOT NULL
      AND u.Purge_Date <= CURDATE()
      AND u.Id_Retention_State <> v_anon_id
      AND NOT EXISTS (
          SELECT 1 FROM Litigation_Exception le
          WHERE le.Id_User = u.Id_User
            AND le.Closed_Date IS NULL
      );

    UPDATE Users u
    JOIN tmp_purge_targets t ON t.Id_User = u.Id_User
    SET u.Name_User        = 'Anonymise',
        u.Surname_User     = 'Anonymise',
        u.Email_User       = CONCAT('anonyme_', u.Id_User, '@purge.local'),
        u.`Password`       = 'ANONYMIZED_ACCOUNT_LOCKED',
        u.Id_Retention_State = v_anon_id;

    INSERT INTO Purge_Log (Id_Purged_User, Action_Type)
    SELECT Id_User, 'ANONYMIZED' FROM tmp_purge_targets;

    DROP TEMPORARY TABLE IF EXISTS tmp_purge_targets;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_candidates_purge_date
BEFORE UPDATE ON Candidates
FOR EACH ROW
BEGIN
    DECLARE v_status_name VARCHAR(50);

    IF NEW.Id_Recruitment_Status <> OLD.Id_Recruitment_Status THEN
        SELECT Name_Recruitment_Status INTO v_status_name
            FROM Recruitment_Status WHERE Id_Recruitment_Status = NEW.Id_Recruitment_Status;

        -- Adapter ces libelles aux valeurs reelles de ta table Recruitment_Status
        IF v_status_name IN ('Refuse', 'Archive') THEN
            SET NEW.Purge_Date_Candidate = DATE_ADD(CURDATE(), INTERVAL 2 YEAR);
            SET NEW.Notified_Date = NULL;
        END IF;
    END IF;

    IF NEW.Extended = TRUE AND OLD.Extended = FALSE THEN
        SET NEW.Purge_Date_Candidate = DATE_ADD(NEW.Purge_Date_Candidate, INTERVAL 2 YEAR);
        SET NEW.Notified_Date = NULL;
        SET NEW.Extended = FALSE;
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- PARTIE 3 : Job automatique d'anonymisation des candidats
-- ============================================================
DELIMITER $$

CREATE EVENT IF NOT EXISTS evt_purge_candidates
ON SCHEDULE EVERY 1 DAY
STARTS (CURRENT_DATE + INTERVAL 1 DAY)
DO
BEGIN
    DECLARE v_anon_id INT;

    SELECT Id_Retention_State INTO v_anon_id
        FROM Retention_State WHERE Name_Retention_State = 'Anonymise';

    DROP TEMPORARY TABLE IF EXISTS tmp_purge_candidates;

    CREATE TEMPORARY TABLE tmp_purge_candidates AS
    SELECT c.Id_Candidate
    FROM Candidates c
    WHERE c.Purge_Date_Candidate IS NOT NULL
      AND c.Purge_Date_Candidate <= CURDATE()
      AND c.Id_Retention_State <> v_anon_id
      AND NOT EXISTS (
          SELECT 1 FROM Litigation_Exception le
          WHERE le.Id_Candidate = c.Id_Candidate
            AND le.Closed_Date IS NULL
      );

    UPDATE Candidates c
    JOIN tmp_purge_candidates t ON t.Id_Candidate = c.Id_Candidate
    SET c.Name_Candidate     = 'Anonymise',
        c.Surname_Candidate = 'Anonymise',
        c.Email_Candidate    = CONCAT('anonyme_', c.Id_Candidate, '@purge.local'),
        c.Id_Retention_State = v_anon_id;

    INSERT INTO Purge_Log (Id_Candidate, Action_Type)
    SELECT Id_Candidate, 'ANONYMIZED' FROM tmp_purge_candidates;

    DROP TEMPORARY TABLE IF EXISTS tmp_purge_candidates;
END$$

DELIMITER ;