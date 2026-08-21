CREATE DATABASE IF NOT EXISTS R_Manager;
USE R_Manager;

CREATE TABLE IF NOT EXISTS Department(
Id_Department INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Department VARCHAR(50) NOT NULL
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Role(
Id_Role INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Role VARCHAR(50) NOT NULL
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Retention_State(
Id_Retention_State INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
Name_Retention_State VARCHAR(50) NOT NULL UNIQUE
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Users(
Id_User INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_User VARCHAR(50) NOT NULL,
Surname_User VARCHAR(50) NOT NULL,
Email_User VARCHAR(255) NOT NULL UNIQUE,
Birthdate_User DATE NOT NULL,
`Password` VARCHAR(255) NOT NULL,
Date_Departure DATE NULL,
Purge_Date DATE GENERATED ALWAYS AS (DATE_ADD(Date_Departure, INTERVAL 5 YEAR)) STORED,
Id_Role INT NOT NULL ,
Id_Department INT NOT NULL,
Id_Retention_State INT NOT NULL,
CONSTRAINT fk_users_role
	FOREIGN KEY(Id_Role) REFERENCES Role(Id_Role)
	ON DELETE RESTRICT,
CONSTRAINT fk_users_department
	FOREIGN KEY(Id_Department) REFERENCES Department(Id_Department)
	ON DELETE RESTRICT,
CONSTRAINT fk_users_retention_state
	FOREIGN KEY(Id_Retention_State) REFERENCES Retention_State(Id_Retention_State)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Interview_Type(
Id_Interview_Type INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Interview_Type VARCHAR(50) NOT NULL
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Interview(
Id_Interview INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Date_Interview DATETIME NOT NULL,
Id_Interview_Type INT NOT NULL,
CONSTRAINT fk_interview_interview_type
	FOREIGN KEY(Id_Interview_Type) REFERENCES Interview_Type(Id_Interview_Type)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Organize(
Id_User INT NOT NULL,
Id_Interview INT NOT NULL,
PRIMARY KEY(Id_User, Id_Interview),
CONSTRAINT fk_organize_users
	FOREIGN KEY(Id_User) REFERENCES Users(Id_User)
	ON DELETE RESTRICT,
CONSTRAINT fk_organize_interview
	FOREIGN KEY(Id_Interview) REFERENCES Interview(Id_Interview)
    ON DELETE CASCADE
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Recruitment_Status(
Id_Recruitment_Status INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Recruitment_Status VARCHAR(50) NOT NULL UNIQUE
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Candidates(
Id_Candidate INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Candidate VARCHAR(50) NOT NULL,
Surname_Candidate VARCHAR(50) NOT NULL,
Email_Candidate VARCHAR(255) NOT NULL UNIQUE,
Birthdate_Candidate DATE NOT NULL,
`Extended` BOOL NOT NULL,
Purge_Date_Candidate DATE NULL,
Notified_Date DATE NULL,
Id_Converted_To_User INT NULL,
Id_Retention_State INT NOT NULL,
Id_Recruitment_Status INT NOT NULL,
CONSTRAINT fk_candidates_users
	FOREIGN KEY(Id_Converted_To_User) REFERENCES Users(Id_User)
	ON DELETE SET NULL,
CONSTRAINT fk_candidates_retention_state
	FOREIGN KEY(Id_Retention_State) REFERENCES Retention_State(Id_Retention_State)
	ON DELETE RESTRICT,
CONSTRAINT fk_candidates_recruitment_status
	FOREIGN KEY(Id_Recruitment_Status) REFERENCES Recruitment_Status(Id_Recruitment_Status)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Participate(
Id_Candidate INT NOT NULL,
Id_Interview INT NOT NULL,
PRIMARY KEY(Id_Candidate, Id_Interview),
CONSTRAINT fk_participate_candidates
	FOREIGN KEY(Id_Candidate) REFERENCES Candidates(Id_Candidate)
	ON DELETE CASCADE,
CONSTRAINT fk_participate_interview
	FOREIGN KEY(Id_Interview) REFERENCES Interview(Id_Interview)
    ON DELETE CASCADE
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Report(
Id_Report INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Date_Report DATE NOT NULL,
Content_Report TEXT NOT NULL,
Id_Candidate INT NOT NULL,
Id_Writer INT NOT NULL,
Id_Interview INT NOT NULL,
CONSTRAINT fk_report_candidates
	FOREIGN KEY(Id_Candidate) REFERENCES Candidates(Id_Candidate)
	ON DELETE RESTRICT,
CONSTRAINT fk_report_users
	FOREIGN KEY(Id_Writer) REFERENCES Users(Id_User)
	ON DELETE RESTRICT,
CONSTRAINT fk_report_interview
	FOREIGN KEY(Id_Interview) REFERENCES Interview(Id_Interview)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Offer_Type(
Id_Offer_Type INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Name_Offer_Type VARCHAR(50) NOT NULL
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Offers(
Id_Offer INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
Title_Offer VARCHAR(255) NOT NULL,
Content_Offer TEXT NOT NULL,
Creation_Date DATE NOT NULL,
Update_Date DATE NOT NULL,
Archived_Offer BOOL NOT NULL,
Id_Created_By INT NOT NULL,
Id_Department INT NOT NULL,
Id_Offer_Type INT NOT NULL,
CONSTRAINT fk_offers_users
	FOREIGN KEY(Id_Created_By) REFERENCES Users(Id_User)
	ON DELETE RESTRICT,
CONSTRAINT fk_offers_department
	FOREIGN KEY(Id_Department) REFERENCES Department(Id_Department)
	ON DELETE RESTRICT,
CONSTRAINT fk_offers_offer_type
	FOREIGN KEY(Id_Offer_Type) REFERENCES Offer_Type(Id_Offer_Type)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Apply(
Id_Offer INT NOT NULL,
Id_Candidate INT NOT NULL,
Applied_Date DATE NOT NULL,
PRIMARY KEY(Id_Candidate, Id_Offer),
CONSTRAINT fk_apply_offers
	FOREIGN KEY(Id_Offer) REFERENCES Offers(Id_Offer)
	ON DELETE RESTRICT,
CONSTRAINT fk_apply_candidates
	FOREIGN KEY(Id_Candidate) REFERENCES Candidates(Id_Candidate)
	ON DELETE RESTRICT
)ENGINE=InnoDB;

ALTER TABLE Department
	ADD COLUMN Id_Led_By INT NULL,
	ADD CONSTRAINT fk_department_users
		FOREIGN KEY(Id_Led_By) REFERENCES Users(Id_User)
        ON DELETE SET NULL;
        
CREATE TABLE IF NOT EXISTS Litigation_Exception(
    Id_Litigation INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
    Id_User INT NULL,
    Id_Candidate INT NULL,
    Reason VARCHAR(255) NOT NULL,
    Opened_Date DATE NOT NULL,
    Closed_Date DATE NULL,
    CONSTRAINT fk_litigation_users
        FOREIGN KEY(Id_User) REFERENCES Users(Id_User)
        ON DELETE RESTRICT,
    CONSTRAINT fk_litigation_candidates
        FOREIGN KEY(Id_Candidate) REFERENCES Candidates(Id_Candidate)
        ON DELETE RESTRICT,
		-- arc exclusif :
    CONSTRAINT chk_litigation_exclusive
        CHECK (
            (Id_User IS NOT NULL AND Id_Candidate IS NULL) OR
            (Id_User IS NULL AND Id_Candidate IS NOT NULL)
        )
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Purge_Log(
    Id_Purge_Log INT NOT NULL UNIQUE AUTO_INCREMENT PRIMARY KEY,
    Id_Purged_User INT NULL,
    Id_Candidate INT NULL,
    Action_Type VARCHAR(20) NOT NULL,
    Executed_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_purgelog_users
        FOREIGN KEY(Id_Purged_User) REFERENCES Users(Id_User)
        ON DELETE RESTRICT,
    CONSTRAINT fk_purgelog_candidates
        FOREIGN KEY(Id_Candidate) REFERENCES Candidates(Id_Candidate)
        ON DELETE RESTRICT,
    -- arc exclusif :
    CONSTRAINT chk_purgelog_exclusive
        CHECK (
            (Id_Purged_User IS NOT NULL AND Id_Candidate IS NULL) OR
            (Id_Purged_User IS NULL AND Id_Candidate IS NOT NULL)
        )
) ENGINE=InnoDB;








