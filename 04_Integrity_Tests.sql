-- Run one test at a time. Execute START TRANSACTION, then the test, then ROLLBACK separately even on expected errors.
-- Do not run the entire script at once; Workbench may stop at the first error.
USE gymmanagementdb;

-- T01: Valid insert/default; expected Success; IsActive=1
START TRANSACTION;
INSERT INTO members (FirstName,LastName,Email,Phone,DateOfBirth,JoinDate) VALUES ('Test','Member','default.test@example.com','2025550199','2000-01-01','2026-12-30');
SELECT MemberID,IsActive FROM members WHERE Email='default.test@example.com';
ROLLBACK;

-- T02: Duplicate PK; expected 1062 primary
START TRANSACTION;
INSERT INTO members (MemberID,FirstName,LastName,Email,Phone,DateOfBirth,JoinDate) VALUES (1,'Test','User','duplicate.pk@example.com','2025550199','2000-01-01','2026-12-30');
ROLLBACK;

-- T03: Duplicate unique email; expected 1062 email
START TRANSACTION;
INSERT INTO members (FirstName,LastName,Email,Phone,DateOfBirth,JoinDate) VALUES ('Test','User','sara@example.com','2025550199','2000-01-01','2026-12-30');
ROLLBACK;

-- T04: NOT NULL; expected 1048
START TRANSACTION;
INSERT INTO members (FirstName,LastName,Email,Phone,DateOfBirth,JoinDate) VALUES (NULL,'User','null.test@example.com','2025550199','2000-01-01','2026-12-30');
ROLLBACK;

-- T05: Invalid FK; expected 1452
START TRANSACTION;
INSERT INTO memberprofiles VALUES (999,170,65,'General fitness','Beginner','2026-12-30');
ROLLBACK;

-- T06: CHECK; expected 3819
START TRANSACTION;
INSERT INTO membershipplans (PlanName,DurationDays,Price) VALUES ('Invalid Test Plan',30,-100);
ROLLBACK;

-- T07: Composite PK; expected 1062
START TRANSACTION;
INSERT INTO classbookings VALUES (5,2,'2026-12-29 11:00:00','Confirmed');
ROLLBACK;

-- T08: Unavailable plan; expected 1644
START TRANSACTION;
INSERT INTO subscriptions (MemberID,PlanID,StartDate,EndDate,AgreedPrice) VALUES (18,14,'2026-12-30','2027-03-30',350);
ROLLBACK;

-- T09: Inactive trainer; expected 1644
START TRANSACTION;
INSERT INTO fitnessclasses (TrainerID,ClassName,StartDateTime,EndDateTime,Capacity,Room) VALUES (15,'Test Class','2027-01-13 09:00:00','2027-01-13 10:00:00',10,'Room A');
ROLLBACK;

-- T10: Trainer conflict; expected 1644
START TRANSACTION;
INSERT INTO fitnessclasses (TrainerID,ClassName,StartDateTime,EndDateTime,Capacity,Room) VALUES (1,'Conflicting Class','2027-01-02 09:15:00','2027-01-02 10:15:00',10,'Room C');
ROLLBACK;

-- T11: Room conflict; expected 1644
START TRANSACTION;
INSERT INTO fitnessclasses (TrainerID,ClassName,StartDateTime,EndDateTime,Capacity,Room) VALUES (3,'Conflicting Room','2027-01-02 09:15:00','2027-01-02 10:15:00',10,'Room A');
ROLLBACK;

-- T12: Capacity limit; expected 1644
START TRANSACTION;
INSERT INTO classbookings VALUES (5,1,'2026-12-30 12:00:00','Confirmed');
ROLLBACK;

-- T13: No valid subscription; expected 1644
START TRANSACTION;
INSERT INTO classbookings VALUES (18,3,'2026-12-30 12:00:00','Confirmed');
ROLLBACK;

-- T14: Inactive member; expected 1644
START TRANSACTION;
INSERT INTO classbookings VALUES (17,3,'2026-12-30 12:00:00','Confirmed');
ROLLBACK;

-- T15: Late booking; expected 1644
START TRANSACTION;
INSERT INTO classbookings VALUES (6,3,'2027-01-03 10:30:00','Confirmed');
ROLLBACK;

-- T16: Payment limit; expected 1644
START TRANSACTION;
INSERT INTO payments (SubscriptionID,Amount,PaymentMethod,TransactionRef) VALUES (1,100,'Cash','TEST-OVERPAYMENT');
ROLLBACK;

-- T17: Reduce capacity; expected 1644
START TRANSACTION;
UPDATE fitnessclasses SET Capacity=3 WHERE ClassID=1;
ROLLBACK;

-- T18: Reduce price; expected 1644
START TRANSACTION;
UPDATE subscriptions SET AgreedPrice=200 WHERE SubscriptionID=1;
ROLLBACK;

-- T19: Restrict delete; expected 1451
START TRANSACTION;
DELETE FROM membershipplans WHERE PlanID=1;
ROLLBACK;
