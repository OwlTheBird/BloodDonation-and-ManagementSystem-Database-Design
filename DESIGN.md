# Design Document

By YOUR NAME HERE
Mohannad Zahra

Video overview: <[URL HERE>](https://www.youtube.com/watch?v=MKJb_E_Qc1U)

## Scope

In this section you should answer the following questions:

* What is the purpose of your database?
- it's Blood Donation and Donor Management that register donors, tracks donations, and alerts for urgent needs

* Which people, places, things, etc. are you including in the scope of your database?
- everything related to the blood donation, extra stuff can be added using the LookUp tables

* Which people, places, things, etc. are *outside* the scope of your database?
- nothing appears to be outside the core scope. all necessary components are included

## Functional Requirements

In this section you should answer the following questions:

* What should a user be able to do with your database?
- register in the system, find a suitable donation facility, and view their donation history

* What's beyond the scope of what a user should be able to do with your database?
- a donor should not be able to create blood donation requests, it must be done by authorized user like hospital staff

## Representation

### Entities

In this section you should answer the following questions:

* Which entities will you choose to represent in your database?
DonationFacility, FacilityAddresses, Staff, RoleType, Donor, PeopleAddresses, EligibilityAssessment, DonationRequest, DonationLog, BloodInventory, AddressType, FacilityType, GenderType, BloodTypeLookup, UrgencyLevelType, DonationLogStatus, BloodInventoryStatus

* What attributes will those entities have?
FacilityID (PK), Name, CenterTypeID (FK), Street, City, Governorate, ContactNumber, OpeningHours, IsActive

Donor	DonorID (PK), FirstName, LastName, NationalID (unique), RegisteredInFacilityID (FK), RegisteredByStaffID (FK), DateOfBirth, Height, Weight, BloodType, Notes, AddressID (FK), Gender, Email, PhoneNumber

Staff	StaffID (PK), FirstName, LastName, AssignedCenterID (FK), RoleTypeID (FK), PhoneNumber, Email, DateHired, IsActive

DonationLog	DonationLogID (PK), DonorID (FK), DonationCenterID (FK), StaffPerformedByStaffID (FK), DonationDate, BloodBagID (unique), TakenBloodVolume, DonationStatus

BloodInventory	InventoryID (PK), CenterID (FK), DonationLogID (FK), BloodType, BloodProductTypeID (FK), CollectionDate, ExpirationDate, Volume, CurrentStatus

DonationRequest	RequestID (PK), RequestingCenterID (FK), BloodType, RequestedDate, UrgencyLevel, QuantityNeeded, FulfillmentStatus

DonorHealthConcern	DonorID (FK), ConcernID (FK), (PK: DonorID, ConcernID), DateIdentified, Notes

HealthConcern	ConcernID (PK), Description, ConcernCategory, IsPermanent

EligibilityAssessment	AssessmentID (PK), DonorID (FK), AssessmentDate, AssessedByStaffID (FK), IsEligibleNow, DeferralReason, DeferralEndDate, Notes

PeopleAddresses	AddressID (PK), PersonID, PersonType, Street, City, Governorate, PostalCode, AddressType

FacilityAddresses	AddressID (PK), FacilityID (FK), Street, City, Governorate, PostalCode, AddressType

Lookup Tables	CenterType, BloodProductType, EligibilityRule, RoleType

* Why did you choose the types you did?
VARCHAR for Names and Text: Used for variable-length text for storing names, addresses, and descriptions

DATE and DATETIME for Dates: Chosen for accurate date and time information

NUMERIC for Volumes and Counts: Chosen for precise numerical data



* Why did you choose the constraints you did?
UNIQUE Constraint NationalID: Chosen to guarantee that no two donors can have the same National ID

CHECK((donor_id IS NULL AND staff_id IS NOT NULL) OR (donor_id IS NOT NULL AND staff_id IS NULL)): chosen to guarantee only one of the foregin keys store value

### Relationships

In this section you should include your entity relationship diagram and describe the relationships between the entities in your database.

/workspaces/155675998/project/Untitled diagram _ Mermaid Chart-2025-08-03-235607.png

## Optimizations

In this section you should answer the following questions:

* Which optimizations (e.g., indexes, views) did you create? Why?

INDEXED BloodInventory.BloodType, DonationRequest.UrgencyLevel, DonationLog.DonationDate, Columns frequently used in WHERE clauses

INDEXED DonationLog with Donor, as it speeds up JOIN operations

VIEW EligibleDonors, show all eligible donors that are eligible to donate

VIEW AvailableBloodInventory, show all the available blood that is good enough to be used

VIEW DonorDonationHistory, show the history of the donor and notes if it were added by pervious staff

VIEW DetailedFacilityAddresses, link the address with the street, city and governorate and tell if a facility is the primary/main entrance not a branch

VIEW ActiveUrgentRequests, view the most critical and urgent cases that is a need of a donation

## Limitations

In this section you should answer the following questions:

* What are the limitations of your design?
LastDonationDate (if you were to add it back for caching) would rely on triggers

* What might your database not be able to represent very well?
While the design stores address components, it doesn't include specific geospatial data (latitude/longitude). This would make advanced queries like "Find all donors within 5 km of a facility" impossible
