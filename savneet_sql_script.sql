
-- ================================================================
-- BLOOD DONATION & BLOOD BANK INVENTORY SYSTEM
-- COMPLETE CONSOLIDATED PROJECT
-- ================================================================

CREATE DATABASE IF NOT EXISTS savneet_blood_donation;
USE savneet_blood_donation;

CREATE TABLE IF NOT EXISTS Donor (
    Donor_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(15) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Address_Line VARCHAR(150) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Postal_Code VARCHAR(10) NOT NULL,
    Blood_Group VARCHAR(3) NOT NULL,
    Registration_Date DATE NOT NULL,
    Eligibility_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CHECK (Eligibility_Status IN ('Pending','Eligible','Ineligible','Deferred'))
);

CREATE TABLE IF NOT EXISTS Staff (
    Staff_ID INT PRIMARY KEY AUTO_INCREMENT,
    Full_Name VARCHAR(100) NOT NULL,
    Role VARCHAR(40) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Employment_Status VARCHAR(15) NOT NULL DEFAULT 'Active',
    Department VARCHAR(60) NOT NULL,
    CHECK (Employment_Status IN ('Active','Inactive'))
);

CREATE TABLE IF NOT EXISTS Blood_Component (
    Component_ID INT PRIMARY KEY AUTO_INCREMENT,
    Component_Name VARCHAR(60) NOT NULL UNIQUE,
    Description VARCHAR(200),
    Standard_Shelf_Life_Days INT NOT NULL,
    Storage_Temperature_Range VARCHAR(60) NOT NULL,
    Issue_Notes VARCHAR(200),
    CHECK (Standard_Shelf_Life_Days > 0)
);

CREATE TABLE IF NOT EXISTS Storage_Location (
    Storage_ID INT PRIMARY KEY AUTO_INCREMENT,
    Storage_Name VARCHAR(80) NOT NULL UNIQUE,
    Equipment_Type VARCHAR(60) NOT NULL,
    Temperature_Range VARCHAR(60) NOT NULL,
    Capacity_Units INT NOT NULL,
    Location_Status VARCHAR(15) NOT NULL DEFAULT 'Active',
    CHECK (Capacity_Units >= 0),
    CHECK (Location_Status IN ('Active','Inactive','Maintenance'))
);

CREATE TABLE IF NOT EXISTS Hospital_Requester (
    Requester_ID INT PRIMARY KEY AUTO_INCREMENT,
    Organization_Name VARCHAR(100) NOT NULL,
    Department_Name VARCHAR(80) NOT NULL,
    Contact_Person VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    Address_Line VARCHAR(150) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Postal_Code VARCHAR(10) NOT NULL,
    Authorization_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    CHECK (Authorization_Status IN ('Pending','Authorized','Suspended','Rejected'))
);

CREATE TABLE IF NOT EXISTS Donation (
    Donation_ID INT PRIMARY KEY AUTO_INCREMENT,
    Donor_ID INT NOT NULL,
    Donation_Date DATE NOT NULL,
    Donation_Time TIME NOT NULL,
    Donation_Type VARCHAR(30) NOT NULL,
    Donation_Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    Pre_Donation_Check VARCHAR(20) NOT NULL,
    Donation_Notes VARCHAR(200),
    FOREIGN KEY (Donor_ID) REFERENCES Donor(Donor_ID),
    CHECK (Donation_Status IN ('Scheduled','Completed','Cancelled','Deferred')),
    CHECK (Pre_Donation_Check IN ('Pending','Passed','Failed'))
);

CREATE TABLE IF NOT EXISTS Blood_Unit (
    Unit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Donation_ID INT NOT NULL,
    Component_ID INT NOT NULL,
    Blood_Group VARCHAR(3) NOT NULL,
    Collection_Date DATE NOT NULL,
    Volume_ml INT NOT NULL,
    Expiry_Date DATE NOT NULL,
    Test_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    Inventory_Status VARCHAR(15) NOT NULL DEFAULT 'Quarantine',
    Storage_ID INT,
    FOREIGN KEY (Donation_ID) REFERENCES Donation(Donation_ID),
    FOREIGN KEY (Component_ID) REFERENCES Blood_Component(Component_ID),
    FOREIGN KEY (Storage_ID) REFERENCES Storage_Location(Storage_ID),
    CHECK (Volume_ml > 0),
    CHECK (Expiry_Date >= Collection_Date),
    CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CHECK (Test_Status IN ('Pending','Passed','Failed')),
    CHECK (Inventory_Status IN ('Quarantine','Available','Reserved','Issued','Discarded'))
);

CREATE TABLE IF NOT EXISTS Screening_Test (
    Test_ID INT PRIMARY KEY AUTO_INCREMENT,
    Unit_ID INT NOT NULL,
    Test_Type VARCHAR(60) NOT NULL,
    Test_Date DATE NOT NULL,
    Result VARCHAR(15) NOT NULL,
    Lab_Staff_ID INT NOT NULL,
    Remarks VARCHAR(200),
    FOREIGN KEY (Unit_ID) REFERENCES Blood_Unit(Unit_ID),
    FOREIGN KEY (Lab_Staff_ID) REFERENCES Staff(Staff_ID),
    CHECK (Result IN ('Pending','Negative','Positive','Inconclusive'))
);

CREATE TABLE IF NOT EXISTS Blood_Request (
    Request_ID INT PRIMARY KEY AUTO_INCREMENT,
    Requester_ID INT NOT NULL,
    Request_Date DATE NOT NULL,
    Required_Date DATE NOT NULL,
    Blood_Group_Required VARCHAR(3) NOT NULL,
    Component_ID INT NOT NULL,
    Quantity_Requested INT NOT NULL,
    Urgency VARCHAR(15) NOT NULL DEFAULT 'Routine',
    Request_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    Clinical_Notes VARCHAR(200),
    FOREIGN KEY (Requester_ID) REFERENCES Hospital_Requester(Requester_ID),
    FOREIGN KEY (Component_ID) REFERENCES Blood_Component(Component_ID),
    CHECK (Required_Date >= Request_Date),
    CHECK (Quantity_Requested > 0),
    CHECK (Blood_Group_Required IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CHECK (Urgency IN ('Routine','Urgent','Emergency')),
    CHECK (Request_Status IN ('Pending','Approved','Partially_Fulfilled','Fulfilled','Rejected','Cancelled'))
);

CREATE TABLE IF NOT EXISTS Issue_Transaction (
    Issue_ID INT PRIMARY KEY AUTO_INCREMENT,
    Request_ID INT NOT NULL,
    Issue_Date DATE NOT NULL,
    Issued_By_Staff_ID INT NOT NULL,
    Issue_Status VARCHAR(15) NOT NULL,
    Recipient_Reference VARCHAR(80) NOT NULL,
    Remarks VARCHAR(200),
    FOREIGN KEY (Request_ID) REFERENCES Blood_Request(Request_ID),
    FOREIGN KEY (Issued_By_Staff_ID) REFERENCES Staff(Staff_ID),
    CHECK (Issue_Status IN ('Pending','Completed','Cancelled'))
);

CREATE TABLE IF NOT EXISTS Request_Unit (
    Request_Unit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Request_ID INT NOT NULL,
    Unit_ID INT NOT NULL,
    Quantity_Issued INT NOT NULL DEFAULT 0,
    Allocation_Status VARCHAR(15) NOT NULL DEFAULT 'Reserved',
    Allocation_Date DATE NOT NULL,
    FOREIGN KEY (Request_ID) REFERENCES Blood_Request(Request_ID),
    FOREIGN KEY (Unit_ID) REFERENCES Blood_Unit(Unit_ID),
    CHECK (Quantity_Issued IN (0,1)),
    CHECK (Allocation_Status IN ('Reserved','Issued','Released')),
    UNIQUE (Request_ID, Unit_ID)
);


INSERT IGNORE INTO Donor
(Donor_ID, First_Name, Last_Name, Date_of_Birth, Gender, Phone, Email,
 Address_Line, City, State, Postal_Code, Blood_Group, Registration_Date, Eligibility_Status)
VALUES
(1, 'Aarav', 'Sharma', '2000-04-12', 'Male', '9876500001',
 'aarav.demo@example.com', '12 Model Town', 'Chandigarh', 'Punjab',
 '160001', 'A+', '2026-10-01', 'Eligible'),

(2, 'Meera', 'Kaur', '1999-08-20', 'Female', '9876500002',
 'meera.demo@example.com', '22 Green Avenue', 'Chandigarh', 'Punjab',
 '160002', 'O+', '2026-10-02', 'Eligible');


INSERT IGNORE INTO Staff
(Staff_ID, Full_Name, Role, Phone, Email, Employment_Status, Department)
VALUES
(1, 'Riya Verma', 'Lab Technician', '9876500011',
 'riya.staff@example.com', 'Active', 'Laboratory'),

(2, 'Karan Singh', 'Issue Officer', '9876500012',
 'karan.staff@example.com', 'Active', 'Blood Bank');


INSERT IGNORE INTO Blood_Component
(Component_ID, Component_Name, Description, Standard_Shelf_Life_Days,
 Storage_Temperature_Range, Issue_Notes)
VALUES
(1, 'Whole Blood', 'Whole blood component', 35, '2-6 C',
 'Check compatibility before issue'),

(2, 'Plasma', 'Separated plasma component', 365, '-18 C or below',
 'Keep frozen as required');


INSERT IGNORE INTO Storage_Location
(Storage_ID, Storage_Name, Equipment_Type, Temperature_Range,
 Capacity_Units, Location_Status)
VALUES
(1, 'Main Refrigerator', 'Blood Bank Refrigerator',
 '2-6 C', 100, 'Active');


INSERT IGNORE INTO Hospital_Requester
(Requester_ID, Organization_Name, Department_Name, Contact_Person,
 Phone, Email, Address_Line, City, State, Postal_Code, Authorization_Status)
VALUES
(1, 'Demo General Hospital', 'Emergency', 'Dr. Ananya',
 '9876500021', 'contact.demo@example.com', '5 Hospital Road',
 'Chandigarh', 'Punjab', '160003', 'Authorized');


INSERT IGNORE INTO Donation
(Donation_ID, Donor_ID, Donation_Date, Donation_Time, Donation_Type,
 Donation_Status, Pre_Donation_Check, Donation_Notes)
VALUES
(1, 1, '2026-12-01', '10:00:00', 'Whole Blood',
 'Completed', 'Passed', 'Fictional sample donation'),

(2, 2, '2026-12-02', '11:00:00', 'Whole Blood',
 'Completed', 'Passed', 'Fictional sample donation');


INSERT IGNORE INTO Blood_Unit
(Unit_ID, Donation_ID, Component_ID, Blood_Group, Collection_Date,
 Volume_ml, Expiry_Date, Test_Status, Inventory_Status, Storage_ID)
VALUES
(1, 1, 1, 'A+', '2026-12-01', 450, '2026-12-25',
 'Passed', 'Available', 1),

(2, 2, 1, 'O+', '2026-12-02', 450, '2027-01-05',
 'Passed', 'Quarantine', 1);


INSERT IGNORE INTO Screening_Test
(Test_ID, Unit_ID, Test_Type, Test_Date, Result, Lab_Staff_ID, Remarks)
VALUES
(1, 1, 'Infectious Disease Screening', '2026-12-02',
 'Negative', 1, 'Fictional sample result'),

(2, 2, 'Infectious Disease Screening', '2026-12-03',
 'Negative', 1, 'Fictional sample result');


INSERT IGNORE INTO Blood_Request
(Request_ID, Requester_ID, Request_Date, Required_Date,
 Blood_Group_Required, Component_ID, Quantity_Requested,
 Urgency, Request_Status, Clinical_Notes)
VALUES
(1, 1, '2026-12-10', '2026-12-20', 'A+', 1, 1,
 'Urgent', 'Pending', 'Fictional academic request');


INSERT IGNORE INTO Issue_Transaction
(Issue_ID, Request_ID, Issue_Date, Issued_By_Staff_ID,
 Issue_Status, Recipient_Reference, Remarks)
VALUES
(1, 1, '2026-12-11', 2, 'Pending',
 'DEMO-REC-001', 'Fictional academic transaction');


INSERT IGNORE INTO Request_Unit
(Request_Unit_ID, Request_ID, Unit_ID, Quantity_Issued,
 Allocation_Status, Allocation_Date)
VALUES
(1, 1, 1, 0, 'Reserved', '2026-12-11');

DROP PROCEDURE IF EXISTS sp_mark_unit_available;
DROP PROCEDURE IF EXISTS sp_change_request_status;
DROP PROCEDURE IF EXISTS cur_donor_donation_summary;
DROP PROCEDURE IF EXISTS cur_expiring_units_report;

DROP FUNCTION IF EXISTS fn_donor_age;
DROP FUNCTION IF EXISTS fn_available_unit_count;

DROP TRIGGER IF EXISTS trg_blood_unit_before_insert;
DROP TRIGGER IF EXISTS trg_blood_unit_before_update;

DELIMITER $$


-- ================================================================
-- 1. STORED PROCEDURE
-- Mark blood unit as available after checking conditions.
-- ================================================================

CREATE PROCEDURE sp_mark_unit_available(
    IN p_unit_id INT,
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_test_status VARCHAR(15);
    DECLARE v_expiry_date DATE;

    SELECT COUNT(*) INTO v_count
    FROM Blood_Unit
    WHERE Unit_ID = p_unit_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit does not exist';

    ELSE

        SELECT Test_Status, Expiry_Date
        INTO v_test_status, v_expiry_date
        FROM Blood_Unit
        WHERE Unit_ID = p_unit_id;

        IF v_test_status <> 'Passed' THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit has not passed screening';

        ELSEIF v_expiry_date < CURDATE() THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Expired unit cannot be made available';

        ELSE

            UPDATE Blood_Unit
            SET Inventory_Status = 'Available'
            WHERE Unit_ID = p_unit_id;

            SET p_message = 'Blood unit marked as Available';

        END IF;
    END IF;
END$$


-- ================================================================
-- 2. STORED PROCEDURE
-- Change blood request status after validation.
-- ================================================================

CREATE PROCEDURE sp_change_request_status(
    IN p_request_id INT,
    IN p_new_status VARCHAR(20),
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_auth_status VARCHAR(15);

    SELECT COUNT(*) INTO v_count
    FROM Blood_Request
    WHERE Request_ID = p_request_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood request does not exist';

    ELSEIF p_new_status NOT IN
       ('Pending', 'Approved', 'Partially_Fulfilled',
        'Fulfilled', 'Rejected', 'Cancelled') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid request status';

    ELSE

        SELECT h.Authorization_Status INTO v_auth_status
        FROM Blood_Request br
        JOIN Hospital_Requester h
          ON br.Requester_ID = h.Requester_ID
        WHERE br.Request_ID = p_request_id;

        IF p_new_status IN
           ('Approved', 'Partially_Fulfilled', 'Fulfilled')
           AND v_auth_status <> 'Authorized' THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Requester is not authorized';

        ELSE

            UPDATE Blood_Request
            SET Request_Status = p_new_status
            WHERE Request_ID = p_request_id;

            SET p_message = 'Blood request status updated successfully';

        END IF;
    END IF;
END$$


-- ================================================================
-- 3. CURSOR PROCEDURE
-- Donor donation summary.
-- ================================================================

CREATE PROCEDURE cur_donor_donation_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cursor_open INT DEFAULT 0;

    DECLARE v_donor_id INT;
    DECLARE v_first_name VARCHAR(50);
    DECLARE v_last_name VARCHAR(50);
    DECLARE v_total_donations INT;
    DECLARE v_completed_donations INT;

    DECLARE donor_cursor CURSOR FOR
        SELECT d.Donor_ID, d.First_Name, d.Last_Name,
               COUNT(do.Donation_ID),
               SUM(CASE WHEN do.Donation_Status = 'Completed'
                        THEN 1 ELSE 0 END)
        FROM Donor d
        LEFT JOIN Donation do ON d.Donor_ID = do.Donor_ID
        GROUP BY d.Donor_ID, d.First_Name, d.Last_Name
        ORDER BY d.Donor_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE donor_cursor;
        END IF;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS Donor_Donation_Report (
        Donor_ID INT,
        Donor_Name VARCHAR(110),
        Total_Donations INT,
        Completed_Donations INT
    );

    DELETE FROM Donor_Donation_Report;

    OPEN donor_cursor;
    SET v_cursor_open = 1;

    donor_loop: LOOP

        FETCH donor_cursor INTO
        v_donor_id, v_first_name, v_last_name,
        v_total_donations, v_completed_donations;

        IF v_done = 1 THEN
            LEAVE donor_loop;
        END IF;

        INSERT INTO Donor_Donation_Report
        VALUES (
            v_donor_id,
            CONCAT(v_first_name, ' ', v_last_name),
            v_total_donations,
            v_completed_donations
        );

    END LOOP;

    CLOSE donor_cursor;
    SET v_cursor_open = 0;

    SELECT *
    FROM Donor_Donation_Report
    ORDER BY Donor_ID;

END$$


-- ================================================================
-- 4. CURSOR PROCEDURE
-- Expiring blood units report.
-- ================================================================

CREATE PROCEDURE cur_expiring_units_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cursor_open INT DEFAULT 0;

    DECLARE v_unit_id INT;
    DECLARE v_blood_group VARCHAR(3);
    DECLARE v_expiry_date DATE;
    DECLARE v_inventory_status VARCHAR(15);

    DECLARE unit_cursor CURSOR FOR
        SELECT Unit_ID, Blood_Group, Expiry_Date, Inventory_Status
        FROM Blood_Unit
        WHERE Inventory_Status = 'Available'
          AND Expiry_Date BETWEEN CURDATE()
              AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
        ORDER BY Expiry_Date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE unit_cursor;
        END IF;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS Expiring_Unit_Report (
        Unit_ID INT,
        Blood_Group VARCHAR(3),
        Expiry_Date DATE,
        Inventory_Status VARCHAR(15)
    );

    DELETE FROM Expiring_Unit_Report;

    OPEN unit_cursor;
    SET v_cursor_open = 1;

    unit_loop: LOOP

        FETCH unit_cursor INTO
        v_unit_id, v_blood_group,
        v_expiry_date, v_inventory_status;

        IF v_done = 1 THEN
            LEAVE unit_loop;
        END IF;

        INSERT INTO Expiring_Unit_Report
        VALUES (
            v_unit_id,
            v_blood_group,
            v_expiry_date,
            v_inventory_status
        );

    END LOOP;

    CLOSE unit_cursor;
    SET v_cursor_open = 0;

    SELECT *
    FROM Expiring_Unit_Report
    ORDER BY Expiry_Date;

END$$


-- ================================================================
-- 5. FUNCTION
-- Calculate donor age.
-- ================================================================

CREATE FUNCTION fn_donor_age(p_date_of_birth DATE)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN

    IF p_date_of_birth IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Date of birth cannot be NULL';

    END IF;

    IF p_date_of_birth > CURDATE() THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Date of birth cannot be in the future';

    END IF;

    RETURN TIMESTAMPDIFF(YEAR, p_date_of_birth, CURDATE());

END$$


-- ================================================================
-- 6. FUNCTION
-- Count available blood units.
-- ================================================================

CREATE FUNCTION fn_available_unit_count(
    p_blood_group VARCHAR(3),
    p_component_id INT
)
RETURNS INT
READS SQL DATA
BEGIN

    DECLARE v_total INT DEFAULT 0;

    IF p_blood_group IS NULL OR p_component_id IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood group and component ID are required';

    END IF;

    IF p_blood_group NOT IN
       ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid blood group';

    END IF;

    SELECT COUNT(*) INTO v_total
    FROM Blood_Unit
    WHERE Blood_Group = p_blood_group
      AND Component_ID = p_component_id
      AND Test_Status = 'Passed'
      AND Inventory_Status = 'Available'
      AND Expiry_Date >= CURDATE();

    RETURN v_total;

END$$


-- ================================================================
-- 7. TRIGGER
-- Validate blood unit before insertion.
-- ================================================================

CREATE TRIGGER trg_blood_unit_before_insert
BEFORE INSERT ON Blood_Unit
FOR EACH ROW
BEGIN

    DECLARE v_donation_status VARCHAR(20);
    DECLARE v_pre_check VARCHAR(20);

    IF NEW.Volume_ml <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit volume must be positive';

    END IF;

    IF NEW.Expiry_Date < NEW.Collection_Date THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expiry date cannot be before collection date';

    END IF;

    SELECT Donation_Status, Pre_Donation_Check
    INTO v_donation_status, v_pre_check
    FROM Donation
    WHERE Donation_ID = NEW.Donation_ID;

    IF v_donation_status <> 'Completed'
       OR v_pre_check <> 'Passed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit requires a completed eligible donation';

    END IF;

END$$


-- ================================================================
-- 8. TRIGGER
-- Prevent Unit_ID changes and invalid Available status.
-- ================================================================

CREATE TRIGGER trg_blood_unit_before_update
BEFORE UPDATE ON Blood_Unit
FOR EACH ROW
BEGIN

    IF OLD.Unit_ID <> NEW.Unit_ID THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Unit ID cannot be changed';

    END IF;

    IF NEW.Inventory_Status = 'Available'
       AND (NEW.Test_Status <> 'Passed'
            OR NEW.Expiry_Date < CURDATE()) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only screened and unexpired units can be Available';

    END IF;

END$$

DELIMITER ;


-- ================================================================
-- VERIFICATION QUERIES
-- ================================================================

SHOW TABLES;

SELECT * FROM Donor;
SELECT * FROM Staff;
SELECT * FROM Blood_Component;
SELECT * FROM Storage_Location;
SELECT * FROM Hospital_Requester;
SELECT * FROM Donation;
SELECT * FROM Blood_Unit;
SELECT * FROM Screening_Test;
SELECT * FROM Blood_Request;
SELECT * FROM Issue_Transaction;
SELECT * FROM Request_Unit;


-- JOIN: Donations with donor names.

SELECT
    d.Donation_ID,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Donor_Name,
    d.Donation_Date,
    d.Donation_Status
FROM Donation d
JOIN Donor p ON d.Donor_ID = p.Donor_ID;


-- GROUP BY: Number of donations per donor.

SELECT
    p.Donor_ID,
    p.First_Name,
    p.Last_Name,
    COUNT(d.Donation_ID) AS Total_Donations
FROM Donor p
LEFT JOIN Donation d ON p.Donor_ID = d.Donor_ID
GROUP BY p.Donor_ID, p.First_Name, p.Last_Name;


-- GROUP BY: Blood units by inventory status.

SELECT
    Inventory_Status,
    COUNT(*) AS Total_Units
FROM Blood_Unit
GROUP BY Inventory_Status;




-- STORED PROCEDURE 1

SET @msg = '';
CALL sp_mark_unit_available(2, @msg);
SELECT @msg AS Message;


-- STORED PROCEDURE 2

SET @msg = '';
CALL sp_change_request_status(1, 'Approved', @msg);
SELECT @msg AS Message;

SELECT Request_ID, Request_Status
FROM Blood_Request
WHERE Request_ID = 1;


-- CURSOR PROCEDURE 1

CALL cur_donor_donation_summary();


-- CURSOR PROCEDURE 2

CALL cur_expiring_units_report();


-- FUNCTION 1

SELECT fn_donor_age('2000-01-15') AS Donor_Age;


-- FUNCTION 2

SELECT fn_available_unit_count('A+', 1) AS Available_Units;

-- ================================================================
-- END OF DBMS PROJECT
-- ================================================================
