-- Trigger definitions reconstructed from the verified Windows export.
-- Table references are lowercase for case-sensitive servers; no fixed DEFINER.
USE gymmanagementdb;
DELIMITER $$

CREATE TRIGGER `trg_booking_before_insert` BEFORE INSERT ON `classbookings` FOR EACH ROW BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE ClassID = NEW.ClassID
        AND NEW.BookingDate < StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid class or booking date';
    END IF;

    IF NEW.BookingStatus IN ('Confirmed', 'Attended') THEN

        IF NOT EXISTS (
            SELECT 1
            FROM members
            WHERE MemberID = NEW.MemberID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member is not active';
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM subscriptions s
            JOIN fitnessclasses f
                ON f.ClassID = NEW.ClassID
            WHERE s.MemberID = NEW.MemberID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Valid subscription is required';
        END IF;

        IF (
            SELECT COUNT(*)
            FROM classbookings
            WHERE ClassID = NEW.ClassID
            AND BookingStatus IN ('Confirmed', 'Attended')
        ) >= (
            SELECT Capacity
            FROM fitnessclasses
            WHERE ClassID = NEW.ClassID
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fitness class is full';
        END IF;

    END IF;

END$$

CREATE TRIGGER `trg_booking_before_update` BEFORE UPDATE ON `classbookings` FOR EACH ROW BEGIN

    IF NEW.MemberID <> OLD.MemberID
       OR NEW.ClassID <> OLD.ClassID THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking identifiers cannot be changed';
    END IF;

    IF NEW.BookingStatus = 'Confirmed'
       AND OLD.BookingStatus <> 'Confirmed' THEN
        SET NEW.BookingDate = CURRENT_TIMESTAMP;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE ClassID = NEW.ClassID
        AND NEW.BookingDate < StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid booking date';
    END IF;

    IF NEW.BookingStatus = 'Confirmed' THEN

        IF NOT EXISTS (
            SELECT 1
            FROM members
            WHERE MemberID = NEW.MemberID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member is not active';
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM subscriptions s
            JOIN fitnessclasses f
                ON f.ClassID = NEW.ClassID
            WHERE s.MemberID = NEW.MemberID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Valid subscription is required';
        END IF;

    END IF;

    IF NEW.BookingStatus IN ('Confirmed', 'Attended') THEN

        IF (
            SELECT COUNT(*)
            FROM classbookings
            WHERE ClassID = NEW.ClassID
            AND MemberID <> OLD.MemberID
            AND BookingStatus IN ('Confirmed', 'Attended')
        ) >= (
            SELECT Capacity
            FROM fitnessclasses
            WHERE ClassID = NEW.ClassID
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fitness class is full';
        END IF;

    END IF;

END$$

CREATE TRIGGER `trg_class_before_insert` BEFORE INSERT ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM trainers
        WHERE TrainerID = NEW.TrainerID
        AND IsActive = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer is not active';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE TrainerID = NEW.TrainerID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer schedule conflict';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE Room = NEW.Room
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room schedule conflict';
    END IF;

END$$

CREATE TRIGGER `trg_class_before_update` BEFORE UPDATE ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NEW.TrainerID <> OLD.TrainerID THEN
        IF NOT EXISTS (
            SELECT 1
            FROM trainers
            WHERE TrainerID = NEW.TrainerID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trainer is not active';
        END IF;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE TrainerID = NEW.TrainerID
        AND ClassID <> OLD.ClassID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer schedule conflict';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM fitnessclasses
        WHERE Room = NEW.Room
        AND ClassID <> OLD.ClassID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room schedule conflict';
    END IF;

END$$

CREATE TRIGGER `trg_class_capacity_update` BEFORE UPDATE ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NEW.Capacity < (
        SELECT COUNT(*)
        FROM classbookings
        WHERE ClassID = OLD.ClassID
        AND BookingStatus IN ('Confirmed', 'Attended')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Capacity cannot be below current bookings';
    END IF;

    IF (
        NEW.StartDateTime <> OLD.StartDateTime
        OR NEW.EndDateTime <> OLD.EndDateTime
    ) AND EXISTS (
        SELECT 1
        FROM classbookings
        WHERE ClassID = OLD.ClassID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot reschedule a class with booking records';
    END IF;

END$$

CREATE TRIGGER `trg_payment_before_insert` BEFORE INSERT ON `payments` FOR EACH ROW BEGIN

    DECLARE TotalPaid DECIMAL(12,2);
    DECLARE SubscriptionPrice DECIMAL(10,2);

    SELECT COALESCE(SUM(Amount), 0)
    INTO TotalPaid
    FROM payments
    WHERE SubscriptionID = NEW.SubscriptionID;

    SELECT AgreedPrice
    INTO SubscriptionPrice
    FROM subscriptions
    WHERE SubscriptionID = NEW.SubscriptionID;

    IF TotalPaid + NEW.Amount > SubscriptionPrice THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds subscription price';
    END IF;

END$$

CREATE TRIGGER `trg_payment_before_update` BEFORE UPDATE ON `payments` FOR EACH ROW BEGIN

    DECLARE TotalPaid DECIMAL(12,2);
    DECLARE SubscriptionPrice DECIMAL(10,2);

    SELECT COALESCE(SUM(Amount), 0)
    INTO TotalPaid
    FROM payments
    WHERE SubscriptionID = NEW.SubscriptionID
    AND PaymentID <> OLD.PaymentID;

    SELECT AgreedPrice
    INTO SubscriptionPrice
    FROM subscriptions
    WHERE SubscriptionID = NEW.SubscriptionID;

    IF TotalPaid + NEW.Amount > SubscriptionPrice THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds subscription price';
    END IF;

END$$

CREATE TRIGGER `trg_subscription_before_insert` BEFORE INSERT ON `subscriptions` FOR EACH ROW BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM membershipplans
        WHERE PlanID = NEW.PlanID
        AND IsAvailable = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Membership plan is not available';
    END IF;
END$$

CREATE TRIGGER `trg_subscription_before_update` BEFORE UPDATE ON `subscriptions` FOR EACH ROW BEGIN
    IF NEW.PlanID <> OLD.PlanID THEN
        IF NOT EXISTS (
            SELECT 1
            FROM membershipplans
            WHERE PlanID = NEW.PlanID
            AND IsAvailable = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Membership plan is not available';
        END IF;
    END IF;
END$$

CREATE TRIGGER `trg_subscription_integrity_update` BEFORE UPDATE ON `subscriptions` FOR EACH ROW BEGIN

    IF NEW.AgreedPrice < (
        SELECT COALESCE(SUM(Amount), 0)
        FROM payments
        WHERE SubscriptionID = OLD.SubscriptionID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Price cannot be below total payments';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM classbookings b
        JOIN fitnessclasses f
            ON b.ClassID = f.ClassID
        WHERE b.MemberID = OLD.MemberID
        AND b.BookingStatus = 'Confirmed'
        AND f.StartDateTime > CURRENT_TIMESTAMP
        AND OLD.Status <> 'Cancelled'
        AND DATE(f.StartDateTime) >= OLD.StartDate
        AND DATE(f.StartDateTime) < OLD.EndDate
        AND NOT (
            NEW.MemberID = OLD.MemberID
            AND NEW.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= NEW.StartDate
            AND DATE(f.StartDateTime) < NEW.EndDate
        )
        AND NOT EXISTS (
            SELECT 1
            FROM subscriptions s
            WHERE s.MemberID = OLD.MemberID
            AND s.SubscriptionID <> OLD.SubscriptionID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Update would invalidate a confirmed booking';
    END IF;

END$$

CREATE TRIGGER `trg_subscription_before_delete` BEFORE DELETE ON `subscriptions` FOR EACH ROW BEGIN

    IF EXISTS (
        SELECT 1
        FROM classbookings b
        JOIN fitnessclasses f
            ON b.ClassID = f.ClassID
        WHERE b.MemberID = OLD.MemberID
        AND b.BookingStatus = 'Confirmed'
        AND f.StartDateTime > CURRENT_TIMESTAMP
        AND OLD.Status <> 'Cancelled'
        AND DATE(f.StartDateTime) >= OLD.StartDate
        AND DATE(f.StartDateTime) < OLD.EndDate
        AND NOT EXISTS (
            SELECT 1
            FROM subscriptions s
            WHERE s.MemberID = OLD.MemberID
            AND s.SubscriptionID <> OLD.SubscriptionID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subscription is required for a confirmed booking';
    END IF;

END$$

DELIMITER ;
