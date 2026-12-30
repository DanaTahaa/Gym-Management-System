-- MySQL project tasks. Run queries 10-12 together in sequence; on failure ROLLBACK.
USE gymmanagementdb;

-- Q01: List available membership plans ordered by price.
SELECT PlanID, PlanName, DurationDays, Price FROM membershipplans WHERE IsAvailable = TRUE ORDER BY Price ASC, PlanID;

-- Q02: Display subscription details with members and plans.
SELECT s.SubscriptionID, CONCAT(m.FirstName, ' ', m.LastName) AS MemberName, p.PlanName, s.StartDate, s.EndDate, s.AgreedPrice, s.Status FROM subscriptions s INNER JOIN members m ON s.MemberID = m.MemberID INNER JOIN membershipplans p ON s.PlanID = p.PlanID ORDER BY s.SubscriptionID;

-- Q03: Find members without fitness profiles.
SELECT m.MemberID, m.FirstName, m.LastName FROM members m LEFT JOIN memberprofiles mp ON m.MemberID = mp.MemberID WHERE mp.MemberID IS NULL ORDER BY m.MemberID;

-- Q04: Calculate revenue by payment method.
SELECT PaymentMethod, COUNT(*) AS TotalPayments, SUM(Amount) AS TotalRevenue FROM payments GROUP BY PaymentMethod ORDER BY TotalRevenue DESC;

-- Q05: Find classes with more than three confirmed bookings.
SELECT f.ClassID, f.ClassName, COUNT(b.MemberID) AS TotalBookings FROM fitnessclasses f INNER JOIN classbookings b ON f.ClassID = b.ClassID WHERE b.BookingStatus = 'Confirmed' GROUP BY f.ClassID, f.ClassName HAVING COUNT(b.MemberID) > 3 ORDER BY TotalBookings DESC;

-- Q06: Find payments above the average amount.
SELECT PaymentID, SubscriptionID, Amount, PaymentMethod FROM payments WHERE Amount > (SELECT AVG(Amount) FROM payments) ORDER BY Amount DESC, PaymentID;

-- Q07: Combine member and trainer directories.
SELECT FirstName, LastName, Email, 'Member' AS PersonType FROM members UNION SELECT FirstName, LastName, Email, 'Trainer' AS PersonType FROM trainers ORDER BY FirstName, LastName;

-- Q08: Identify non-cancelled subscriptions with balances.
SELECT s.SubscriptionID, CONCAT(m.FirstName, ' ', m.LastName) AS MemberName, s.AgreedPrice, COALESCE(SUM(p.Amount),0) AS TotalPaid, s.AgreedPrice - COALESCE(SUM(p.Amount),0) AS RemainingBalance FROM subscriptions s INNER JOIN members m ON s.MemberID=m.MemberID LEFT JOIN payments p ON s.SubscriptionID=p.SubscriptionID WHERE s.Status <> 'Cancelled' GROUP BY s.SubscriptionID,m.FirstName,m.LastName,s.AgreedPrice HAVING RemainingBalance > 0 ORDER BY RemainingBalance DESC,s.SubscriptionID;

-- Q09: Calculate available seats for classes on/after the reference date.
SELECT f.ClassID, f.ClassName, f.Capacity, COUNT(b.MemberID) AS OccupiedSeats, f.Capacity-COUNT(b.MemberID) AS AvailableSeats FROM fitnessclasses f LEFT JOIN classbookings b ON f.ClassID=b.ClassID AND b.BookingStatus IN ('Confirmed','Attended') WHERE f.StartDateTime >= '2026-12-30' GROUP BY f.ClassID,f.ClassName,f.Capacity ORDER BY AvailableSeats ASC,f.ClassID;

-- Q10: Insert a temporary member.
START TRANSACTION;
INSERT INTO members (MemberID,FirstName,LastName,Email,Phone,DateOfBirth,JoinDate,IsActive) VALUES (19,'Test','Member','test.member@example.com','2025550199','2000-01-01','2026-12-30',TRUE);
SELECT * FROM members WHERE MemberID=19;

-- Q11: Update the temporary member.
UPDATE members SET Phone='2025550198', IsActive=FALSE WHERE MemberID=19 AND Email='test.member@example.com';
SELECT * FROM members WHERE MemberID=19;

-- Q12: Delete the temporary member and restore the original count.
DELETE FROM members WHERE MemberID=19 AND Email='test.member@example.com';
COMMIT;
SELECT COUNT(*) AS TotalMembers FROM members;
