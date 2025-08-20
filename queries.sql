-- In this SQL file, write (and comment!) the typical SQL queries users will run on your database

-- AddressType
INSERT INTO `AddressType` (`type`, `description`) VALUES
('Home', 'Residential address for individuals'),
('Work', 'Workplace address for staff'),
('Mailing', 'Address for sending mail'),
('Main Entrance', 'Primary entrance for facilities'),
('Loading Dock', 'Logistics and supply entrance for facilities'),
('Donor Drop-off', 'Specific drop-off point for donors at a facility');

-- FacilityType
INSERT INTO `FacilityType` (`type`, `description`) VALUES
('Main Center', 'Large, primary blood donation and processing center'),
('Mobile Unit', 'Mobile blood collection vehicle'),
('Clinic', 'Smaller, local donation clinic');

-- GenderType
INSERT INTO `GenderType` (`type`, `description`) VALUES
('Female', 'Biological female'),
('Male', 'Biological male');

-- BloodTypeLookup
INSERT INTO `BloodTypeLookup` (`type`, `description`) VALUES
('A+', 'A positive blood type'),
('A-', 'A negative blood type'),
('B+', 'B positive blood type'),
('B-', 'B negative blood type'),
('AB+', 'AB positive blood type (Universal Recipient)'),
('AB-', 'AB negative blood type'),
('O+', 'O positive blood type'),
('O-', 'O negative blood type (Universal Donor)');

-- UrgencyLevelType
INSERT INTO `UrgencyLevelType` (`level`, `PriorityValue`, `description`) VALUES
('Low', 1, 'Non-critical, routine request'),
('Medium', 2, 'Moderate need, not immediately critical'),
('High', 3, 'Urgent need, immediate attention required'),
('Critical', 4, 'Life-threatening emergency, highest priority');

-- DonationLogStatus
INSERT INTO `DonationLogStatus` (`Status`, `description`) VALUES
('Completed', 'Donation successfully collected and processed'),
('Deferred', 'Donation attempt deferred due to eligibility issues'),
('Rejected', 'Donation collected but rejected due to quality/safety issues');

-- BloodInventoryStatus
INSERT INTO `BloodInventoryStatus` (`Status`, `description`) VALUES
('Available', 'Blood unit is ready for use'),
('Issued', 'Blood unit has been dispatched for transfusion'),
('Expired', 'Blood unit has passed its expiration date'),
('Discarded', 'Blood unit was discarded due to damage or contamination'),
('In Testing', 'Blood unit is undergoing required lab tests'),
('Quarantined', 'Blood unit is held for further investigation');

-- DonationRequestStatus
INSERT INTO `DonationRequestStatus` (`Status`, `description`) VALUES
('Pending', 'Request is awaiting fulfillment'),
('Fulfilled', 'Request has been completely satisfied'),
('Cancelled', 'Request was cancelled by the requester'),
('On Hold', 'Request temporarily paused');

-- DonationFacilities
INSERT INTO `DonationFacilities` (`name`, `type_id`, `contactNumber`, `openingHours`, `operational`) VALUES
('Central Blood Bank', (SELECT id FROM `FacilityType` WHERE type = 'Main Center'), '0212345678', 'Mon-Fri 8AM-8PM', TRUE),
('Mobile Unit Alpha', (SELECT id FROM `FacilityType` WHERE type = 'Mobile Unit'), '0109876543', 'Variable', TRUE),
('City Clinic Donation', (SELECT id FROM `FacilityType` WHERE type = 'Clinic'), '0298765432', 'Mon-Sat 9AM-5PM', TRUE),
('Research Lab Facility', (SELECT id FROM `FacilityType` WHERE type = 'Main Center'), '0255512345', 'Mon-Fri 9AM-5PM', FALSE);

-- FacilityAddresses
INSERT INTO `FacilityAddresses` (`facility_id`, `street`, `city`, `governorate`, `isPrimary`, `addressType_id`) VALUES
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), '123 Main St', 'Cairo', 'Cairo', TRUE, (SELECT id FROM `AddressType` WHERE type = 'Main Entrance')),
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), '456 Back Rd', 'Cairo', 'Cairo', FALSE, (SELECT id FROM `AddressType` WHERE type = 'Loading Dock')),
((SELECT id FROM `Mobile Unit Alpha'), 'N/A', 'Various', 'Various', TRUE, (SELECT id FROM `AddressType` WHERE type = 'Main Entrance')),
((SELECT id FROM `City Clinic Donation'), '789 Oak Ave', 'Giza', 'Giza', TRUE, (SELECT id FROM `AddressType` WHERE type = 'Main Entrance')),
((SELECT id FROM `Research Lab Facility'), '10 Research Blvd', 'Alexandria', 'Alexandria', TRUE, (SELECT id FROM `AddressType` WHERE type = 'Main Entrance'));

-- Staffs
INSERT INTO `Staffs` (`assignedFacility_id`, `work_id`, `firstName`, `lastName`, `roleType_id`, `contactNumber`, `email`) VALUES
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), 'CBB001', 'Ahmed', 'Hassan', (SELECT id FROM `RoleTypes` WHERE role = 'Doctor'), '0111222333', 'ahmed.hassan@cbb.com'),
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), 'CBB002', 'Fatma', 'Ali', (SELECT id FROM `RoleTypes` WHERE role = 'Nurse'), '0111444555', 'fatma.ali@cbb.com'),
((SELECT id FROM `DonationFacilities` WHERE name = 'City Clinic Donation'), 'CC001', 'Omar', 'Kamal', (SELECT id FROM `RoleTypes` WHERE role = 'Phlebotomist'), '0122333444', 'omar.kamal@cityclinic.com'),
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), 'CBB003', 'Laila', 'Said', (SELECT id FROM `RoleTypes` WHERE role = 'Administrator'), '0100999888', 'laila.said@cbb.com');

-- Donors
INSERT INTO `Donors` (`firstName`, `lastName`, `nationalID`, `registeredInFacility_id`, `registeredByStaff_id`, `dateOfBirth`, `height`, `weight`, `bloodType_id`, `gender_id`, `email`, `contactNumber`, `notes`) VALUES
('Mona', 'Sayed', '29012345678901', (SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `Staffs` WHERE email = 'ahmed.hassan@cbb.com'), '1990-05-15', 1.65, 60.5, (SELECT id FROM `BloodTypeLookup` WHERE type = 'O+'), (SELECT id FROM `GenderType` WHERE type = 'Female'), 'mona.sayed@example.com', '01011122233', 'Regular donor'),
('Khaled', 'Mansour', '28509876543210', (SELECT id FROM `DonationFacilities` WHERE name = 'City Clinic Donation'), (SELECT id FROM `Staffs` WHERE email = 'omar.kamal@cityclinic.com'), '1985-11-20', 1.80, 85.0, (SELECT id FROM `BloodTypeLookup` WHERE type = 'A-'), (SELECT id FROM `GenderType` WHERE type = 'Male'), 'khaled.m@example.com', '01044455566', NULL),
('Sara', 'Adel', '29501020304050', (SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `Staffs` WHERE email = 'fatma.ali@cbb.com'), '1995-03-25', 1.70, 68.2, (SELECT id FROM `BloodTypeLookup` WHERE type = 'B+'), (SELECT id FROM `GenderType` WHERE type = 'Female'), 'sara.adel@example.com', '01233344455', 'First-time donor');

-- PeopleAddresses (linking to Donors and Staffs)
INSERT INTO `PeopleAddresses` (`donor_id`, `staff_id`, `street`, `city`, `governorate`, `addressType_id`) VALUES
((SELECT id FROM `Donors` WHERE nationalID = '29012345678901'), NULL, '10 Nile St', 'Cairo', 'Cairo', (SELECT id FROM `AddressType` WHERE type = 'Home')),
(NULL, (SELECT id FROM `Staffs` WHERE email = 'ahmed.hassan@cbb.com'), '5 Hospital Rd', 'Cairo', 'Cairo', (SELECT id FROM `AddressType` WHERE type = 'Work')),
((SELECT id FROM `Donors` WHERE nationalID = '28509876543210'), NULL, '20 Desert St', 'Giza', 'Giza', (SELECT id FROM `AddressType` WHERE type = 'Home')),
(NULL, (SELECT id FROM `Staffs` WHERE email = 'omar.kamal@cityclinic.com'), '3 Clinic Lane', 'Giza', 'Giza', (SELECT id FROM `AddressType` WHERE type = 'Work'));

-- EligibilityAssessment
INSERT INTO `EligibilityAssessment` (`donor_id`, `assessedByStaff_id`, `assessmentDate`, `deferralReason`, `deferralEndDate`, `notes`) VALUES
((SELECT id FROM `Donors` WHERE nationalID = '29012345678901'), (SELECT id FROM `Staffs` WHERE email = 'ahmed.hassan@cbb.com'), '2025-07-01 10:00:00', NULL, NULL, 'Passed all checks'),
((SELECT id FROM `Donors` WHERE nationalID = '28509876543210'), (SELECT id FROM `Staffs` WHERE email = 'omar.kamal@cityclinic.com'), '2025-06-20 11:30:00', 'Recent Tattoo', '2025-12-20', 'Deferred for 6 months'),
((SELECT id FROM `Donors` WHERE nationalID = '29501020304050'), (SELECT id FROM `Staffs` WHERE email = 'fatma.ali@cbb.com'), '2025-07-05 09:00:00', NULL, NULL, 'Initial assessment, eligible');

-- DonationRequest
INSERT INTO `DonationRequest` (`requestingFacility_id`, `bloodType_id`, `urgencyLevel_id`, `quanityRequested`, `requestedDate`, `status_id`) VALUES
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `BloodTypeLookup` WHERE type = 'O-'), (SELECT id FROM `UrgencyLevelType` WHERE level = 'High'), 1.50, '2025-07-28 14:00:00', (SELECT id FROM `DonationRequestStatus` WHERE Status = 'Pending')),
((SELECT id FROM `DonationFacilities` WHERE name = 'City Clinic Donation'), (SELECT id FROM `BloodTypeLookup` WHERE type = 'A+'), (SELECT id FROM `UrgencyLevelType` WHERE level = 'Low'), 0.50, '2025-07-29 09:30:00', (SELECT id FROM `DonationRequestStatus` WHERE Status = 'Pending')),
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `BloodTypeLookup` WHERE type = 'AB+'), (SELECT id FROM `UrgencyLevelType` WHERE level = 'Critical'), 2.00, '2025-07-30 08:00:00', (SELECT id FROM `DonationRequestStatus` WHERE Status = 'Pending'));

-- DonationLog
INSERT INTO `DonationLog` (`donor_id`, `facility_id`, `performedByStaff_id`, `donationDate`, `takenBloodVolume`, `Status_id`) VALUES
((SELECT id FROM `Donors` WHERE nationalID = '29012345678901'), (SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `Staffs` WHERE email = 'fatma.ali@cbb.com'), '2025-07-10 09:15:00', 0.45, (SELECT id FROM `DonationLogStatus` WHERE Status = 'Completed')),
((SELECT id FROM `Donors` WHERE nationalID = '29501020304050'), (SELECT id FROM `DonationFacilities` WHERE name = 'City Clinic Donation'), (SELECT id FROM `Staffs` WHERE email = 'omar.kamal@cityclinic.com'), '2025-07-12 10:30:00', 0.40, (SELECT id FROM `DonationLogStatus` WHERE Status = 'Completed')),
((SELECT id FROM `Donors` WHERE nationalID = '28509876543210'), (SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `Staffs` WHERE email = 'ahmed.hassan@cbb.com'), '2025-07-15 11:00:00', 0.50, (SELECT id FROM `DonationLogStatus` WHERE Status = 'Deferred'));

-- BloodInventory (Trigger will set expirationDate on INSERT)
INSERT INTO `BloodInventory` (`facility_id`, `donationLog_id`, `bloodType_id`, `volume`, `collectionDate`, `status_id`) VALUES
((SELECT id FROM `DonationFacilities` WHERE name = 'Central Blood Bank'), (SELECT id FROM `DonationLog` WHERE donor_id = (SELECT id FROM `Donors` WHERE nationalID = '29012345678901') AND donationDate = '2025-07-10 09:15:00'), (SELECT id FROM `BloodTypeLookup` WHERE type = 'O+'), 0.45, '2025-07-10 09:15:00', (SELECT id FROM `BloodInventoryStatus` WHERE Status = 'In Testing')),
((SELECT id FROM `DonationFacilities` WHERE name = 'City Clinic Donation'), (SELECT id FROM `DonationLog` WHERE donor_id = (SELECT id FROM `Donors` WHERE nationalID = '29501020304050') AND donationDate = '2025-07-12 10:30:00'), (SELECT id FROM `BloodTypeLookup` WHERE type = 'B+'), 0.40, '2025-07-12 10:30:00', (SELECT id FROM `BloodInventoryStatus` WHERE Status = 'In Testing'));


-- Select Statements
SELECT D.firstName, D.lastName, D.nationalID, D.email, D.contactNumber
FROM `Donors` AS D;

-- Update Statements
UPDATE `Donors`
SET `email` = 'mona.sayed.updated@example.com'
WHERE `nationalID` = '29012345678901';

-- Delete Statements
DELETE FROM `EligibilityAssessment`
WHERE `donor_id` = (SELECT id FROM `Donors` WHERE nationalID = '28509876543210')
AND `assessmentDate` = '2025-06-20';
