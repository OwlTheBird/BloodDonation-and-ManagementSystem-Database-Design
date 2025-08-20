-- In this SQL file, write (and comment!) the schema of your database, including the CREATE TABLE, CREATE INDEX, CREATE VIEW, etc. statements that compose it


-- Core TABLES

CREATE TABLE IF NOT EXISTS `DonationFacilities` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(37) NOT NULL UNIQUE,
    `type_id` SMALLINT UNSIGNED NOT NULL,
    `contactNumber` VARCHAR(37) NOT NULL,
    `openingHours` VARCHAR(37), --(e.g., 9-to-5, 24/7)
    `operational` BOOLEAN,

    FOREIGN KEY (`type_id`) REFERENCES `Facilitytype`(`id`)
);

CREATE TABLE IF NOT EXISTS `FacilityAddresses` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `facility_id`INT UNSIGNED NOT NULL,
    `street` VARCHAR(37),
    `city` VARCHAR(37) NOT NULL,
    `governorate` VARCHAR(37) NOT NULL,
    `isPrimary` BOOLEAN,
    `addressType_id` INT UNSIGNED NOT NULL,

    FOREIGN KEY (`facility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`addressType_id`) REFERENCES `AddressType`(`id`)
);

CREATE TABLE IF NOT EXISTS `Staffs` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `assignedFacility_id` INT UNSIGNED,
    `work_id` VARCHAR(37) NOT NULL, -- it's a bit odd i know, but this id from the hopsital staff, each hospital has different id system so 2 ids can be matching that lead to different staff if facility was tracked
    `firstName` VARCHAR(37) NOT NULL,
    `lastName` VARCHAR(37) NOT NULL,
    `roleType_id` SMALLINT UNSIGNED NOT NULL,
    `contactNumber` VARCHAR(37) NOT NULL,
    `email` VARCHAR(37) NOT NULL UNIQUE,

    FOREIGN KEY (`assignedFacility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`roleType_id`) REFERENCES `RoleTypes`(`id`)
);

CREATE TABLE IF NOT EXISTS `RoleTypes` (
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `role` VARCHAR(37) NOT NULL UNIQUE,
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `Donors` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `firstName` VARCHAR(37) NOT NULL,
    `lastName` VARCHAR(37) NOT NULL,
    `nationalID` VARCHAR(137) UNIQUE NOT NULL,
    `registeredInFacility_id` INT UNSIGNED NOT NULL,
    `registeredByStaff_id` INT UNSIGNED NOT NULL,
    `dateOfBirth` DATE NOT NULL,
    `height` NUMERIC(3, 1) NOT NULL,
    `weight` NUMERIC(3, 1) NOT NULL,
    `bloodType_id` TINYINT UNSIGNED NOT NULL,
    `gender_id` TINYINT UNSIGNED NOT NULL,
    `email` VARCHAR(37) NOT NULL UNIQUE,
    `contactNumber` VARCHAR(37) NOT NULL,
    `notes` TEXT DEFAULT NULL,

    FOREIGN KEY (`registeredInFacility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`registeredByStaff_id`) REFERENCES `Staffs`(`id`),
    FOREIGN KEY (`bloodType_id`) REFERENCES `BloodTypeLookup`(`id`),
    FOREIGN KEY (`gender_id`) REFERENCES `GenderType`(`id`)
);

CREATE TABLE IF NOT EXISTS `PeopleAddresses`(
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `donor_id`INT UNSIGNED DEFAULT NULL,
    `staff_id` INT UNSIGNED DEFAULT NULL,
    `street` VARCHAR(37),
    `city` VARCHAR(37) NOT NULL,
    `governorate` VARCHAR(37) NOT NULL,
    `addressType_id` SMALLINT UNSIGNED NOT NULL,

    FOREIGN KEY (`donor_id`) REFERENCES `Donors`(`id`),
    FOREIGN KEY (`staff_id`) REFERENCES `Staffs`(`id`),
    FOREIGN KEY (`addressType_id`) REFERENCES `AddressType`(`id`),

    CHECK((`donor_id` IS NULL AND `staff_id` IS NOT NULL) OR (`donor_id` IS NOT NULL AND `staff_id` IS NULL))
);

CREATE TABLE IF NOT EXISTS `EligibilityAssessment` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `donor_id` INT UNSIGNED NOT NULL,
    `assessmentDate` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `assessedByStaff_id` INT UNSIGNED NOT NULL,
    `isEligibleNow` BOOLEAN GENERATED ALWAYS AS ( IF(deferralReason IS NULL OR DATE(assessmentDate) > deferralEndDate , 1, 0) ) STORED,
    `deferralReason` VARCHAR(137) DEFAULT NULL,
    `deferralEndDate` DATE DEFAULT NULL,
    `notes` TEXT DEFAULT NULL,

    FOREIGN KEY (`donor_id`) REFERENCES `Donors`(`id`),
    FOREIGN KEY (`assessedByStaff_id`) REFERENCES `Staffs`(`id`)
);

CREATE TABLE IF NOT EXISTS `DonationRequest` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `requestingFacility_id` INT UNSIGNED NOT NULL,
    `bloodType_id` TINYINT UNSIGNED NOT NULL,
    `urgencyLevel_id` SMALLINT UNSIGNED NOT NULL,
    `quanityRequested` NUMERIC(5, 2) NOT NULL, --in liters
    `requestedDate` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status_id` SMALLINT UNSIGNED NOT NULL,

    FOREIGN KEY (`requestingFacility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`bloodType_id`) REFERENCES `BloodTypeLookup`(`id`),
    FOREIGN KEY (`urgencyLevel_id`) REFERENCES `UrgencyLevelType`(`id`),
    FOREIGN KEY (`status_id`) REFERENCES `DonationRequestStatus`(`id`)
);

CREATE TABLE IF NOT EXISTS `DonationLog` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `donor_id` INT UNSIGNED NOT NULL,
    `facility_id` INT UNSIGNED NOT NULL,
    `performedByStaff_id` INT UNSIGNED NOT NULL,
    `donationDate` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `takenBloodVolume` NUMERIC(5, 2), --in liters
    `Status_id` SMALLINT UNSIGNED NOT NULL,

    FOREIGN KEY (`donor_id`) REFERENCES `Donors`(`id`),
    FOREIGN KEY (`facility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`performedByStaff_id`) REFERENCES `Staffs`(`id`),
    FOREIGN KEY (`Status_id`) REFERENCES `DonationLogStatus`(`id`)
);

CREATE TABLE IF NOT EXISTS `BloodInventory`(
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `facility_id` INT UNSIGNED NOT NULL,
    `donationLog_id` INT UNSIGNED NOT NULL UNIQUE,
    `bloodType_id` TINYINT UNSIGNED NOT NULL,
    `volume` NUMERIC(5,2) NOT NULL, --in liters
    `collectionDate` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `expirationDate` DATETIME DEFAULT NULL,
    `status_id` SMALLINT UNSIGNED NOT NULL,

    FOREIGN KEY (`facility_id`) REFERENCES `DonationFacilities`(`id`),
    FOREIGN KEY (`donationLog_id`) REFERENCES `DonationLog`(`id`),
    FOREIGN KEY (`bloodType_id`) REFERENCES `BloodTypeLookup`(`id`),
    FOREIGN KEY (`status_id`) REFERENCES `BloodInventoryStatus`(`id`)
);
-- LookUp TABLES

CREATE TABLE IF NOT EXISTS `AddressType` (
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Home', 'Work', 'Mailing', 'Main Entrance', 'Loading Dock', 'Donor Drop-off')
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `FacilityType`(
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Main Center', 'Mobile Unit', 'Clinic')
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `GenderType`(
    `id` TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Female', 'Male')
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `BloodTypeLookup`(
    `id` TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')
    `description` TEXT DEFAULT NULL -- (.e.g, "Universal Recipient")
);

CREATE TABLE IF NOT EXISTS `UrgencyLevelType`(
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `level` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Low', 'Medium', 'High', 'Critical')
    `PriorityValue` TINYINT UNSIGNED UNIQUE CHECK (`PriorityValue` < 5) , -- (.e.g, 1 for Low, 4 for Critical)
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `DonationLogStatus`(
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `Status` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Completed', 'Deferred', 'Rejected')
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `BloodInventoryStatus`(
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `Status` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Available', 'Issued', 'Expired', 'Discarded', 'In Testing', 'Quarantined')
    `description` TEXT DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS `DonationRequestStatus`(
    `id` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `Status` VARCHAR(37) NOT NULL UNIQUE, -- it should be within this scope ('Pending', 'Fulfilled', 'Cancelled', 'On Hold')
    `description` TEXT DEFAULT NULL
);

-- TRIGGERs

CREATE TRIGGER `expirationDateCalc` BEFORE INSERT ON `BloodInventory`
    FOR EACH ROW
    SET NEW.expirationDate = DATE_ADD(NEW.collectionDate, INTERVAL 42 DAY); -- in ideal conditions blood donation can last to 42 days before expiring

-- VIEWs

CREATE VIEW `EligibleDonors` AS
    SELECT * FROM `Donors` AS D
    JOIN `EligibilityAssessment` AS EA ON D.id = EA.donor_id
    WHERE EA.isEligibleNow = 1;

CREATE VIEW `AvailableBloodInventory` AS
    SELECT BI.id, BTLU.type, BI.volume, BI.collectionDate, BI.expirationDate, BIS.Status, BI.facility_id
    FROM `BloodInventory` AS BI

    JOIN `BloodInventoryStatus` AS BIS ON BI.status_id = BIS.id
    JOIN `BloodTypeLookup` AS BTLU ON BI.bloodType_id = BTLU.id

    WHERE BIS.Status = 'Available' AND BI.expirationDate > CURRENT_TIMESTAMP;

CREATE VIEW `DonorDonationHistory` AS
    SELECT D.firstName, D.lastName, D.nationalID, BTLU.type, DL.donationDate, DL.takenBloodVolume, DLS.Status, DL.performedByStaff_id, DL.facility_id, DF.name
    FROM `DonationLog` AS DL

    JOIN `Donors` AS D ON DL.donor_id = D.id

    JOIN `DonationLogStatus` AS DLS ON DL.Status_id = DLS.id

    JOIN `BloodTypeLookup` AS BTLU ON D.bloodType_id = BTLU.id

    JOIN `DonationFacilities` AS DF ON DL.facility_id = DF.id;

CREATE VIEW `DetailedFacilityAddresses` AS
    SELECT FA.id, FA.facility_id, DF.name, FA.street, FA.city, FA.governorate, FA.isPrimary, TYP.type
    FROM `FacilityAddresses` AS FA

    JOIN `DonationFacilities` AS DF ON FA.facility_id = DF.id
    JOIN `AddressType` AS TYP ON FA.addressType_id = TYP.id;

CREATE VIEW `ActiveUrgentRequests` AS
    SELECT ULT.level, ULT.PriorityValue, DR.quanityRequested, BTLU.type, DR.requestedDate, DRS.Status, DR.requestingFacility_id, DF.name, FA.street, FA.city, FA.governorate, ULT.description
    FROM `DonationRequest` AS DR

    JOIN  `UrgencyLevelType` AS ULT ON DR.urgencyLevel_id = ULT.id

    JOIN  `DonationRequestStatus` AS DRS ON DR.status_id = DRS.id

    JOIN `DonationFacilities` AS DF ON DR.requestingFacility_id = DF.id

    JOIN `FacilityAddresses` AS FA ON DF.id = FA.facility_id AND FA.isPrimary = TRUE

    JOIN `BloodTypeLookup` AS BTLU ON DR.bloodType_id = BTLU.id

    WHERE DRS.Status IN ('Pending', 'On Hold') AND ULT.level IN ('High', 'Critical')
    ORDER BY ULT.PriorityValue DESC, DR.requestedDate ASC;

 -- INDEXES

 CREATE INDEX idex_donor_name ON Donors (lastName, firstName);

 CREATE INDEX idex_ea_date ON EligibilityAssessment (assessmentDate);

 CREATE INDEX idex_ea_donor_date ON EligibilityAssessment (donor_id, assessmentDate DESC);

 CREATE INDEX idex_bi_collection_date ON BloodInventory (collectionDate DESC);

 CREATE INDEX idx_bi_status_exp ON BloodInventory (status_id, expirationDate);

 CREATE INDEX idex_dr_status_urgency_date ON DonationRequest (status_id, urgencyLevel_id, requestedDate ASC);
