

-- SMART WASTE COLLECTION & RECYCLING SYSTEM


CREATE DATABASE IF NOT EXISTS smart_waste_db;
USE smart_waste_db;


-- PHASE 3: DATABASE TABLE IMPLEMENTATION
-- 14 NORMALIZED TABLES


SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS center_category_acceptance;
DROP TABLE IF EXISTS worker_assignment;
DROP TABLE IF EXISTS processing_batch;
DROP TABLE IF EXISTS waste_record;
DROP TABLE IF EXISTS collection_request;
DROP TABLE IF EXISTS collection_assignment;
DROP TABLE IF EXISTS route_stop;
DROP TABLE IF EXISTS recycling_center;
DROP TABLE IF EXISTS worker;
DROP TABLE IF EXISTS vehicle;
DROP TABLE IF EXISTS route;
DROP TABLE IF EXISTS waste_category;
DROP TABLE IF EXISTS household;
DROP TABLE IF EXISTS citizen;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. CITIZEN
CREATE TABLE citizen (
    CitizenID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(100) UNIQUE,
    RegistrationDate DATE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Active'
);

-- 2. HOUSEHOLD
CREATE TABLE household (
    HouseholdID INT PRIMARY KEY,
    Address VARCHAR(255) NOT NULL,
    Landmark VARCHAR(120),
    Zone VARCHAR(50) NOT NULL,
    WasteServiceType VARCHAR(40),
    ActiveStatus BOOLEAN DEFAULT TRUE
);

-- 3. WASTE CATEGORY
CREATE TABLE waste_category (
    WasteCategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(60) NOT NULL UNIQUE,
    Description VARCHAR(255),
    RecyclableFlag BOOLEAN DEFAULT FALSE,
    HandlingRequirement VARCHAR(255),
    ActiveStatus BOOLEAN DEFAULT TRUE
);

-- 4. ROUTE
CREATE TABLE route (
    RouteID INT PRIMARY KEY,
    RouteCode VARCHAR(30) UNIQUE NOT NULL,
    Zone VARCHAR(50) NOT NULL,
    StartPoint VARCHAR(120),
    EndPoint VARCHAR(120),
    PlannedDistance DECIMAL(8,2),
    PlannedDuration INT,
    RouteStatus VARCHAR(20) DEFAULT 'Active'
);

-- 5. VEHICLE
CREATE TABLE vehicle (
    VehicleID INT PRIMARY KEY,
    RegistrationNo VARCHAR(30) UNIQUE NOT NULL,
    VehicleType VARCHAR(50),
    Capacity DECIMAL(12,2) NOT NULL,
    FuelType VARCHAR(30),
    OperatingStatus VARCHAR(20) DEFAULT 'Available',
    AssignedZone VARCHAR(50)
);

-- 6. WORKER
CREATE TABLE worker (
    WorkerID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Phone VARCHAR(20),
    Role VARCHAR(50),
    JoiningDate DATE,
    EmploymentStatus VARCHAR(20) DEFAULT 'Active',
    SafetyCertificationStatus VARCHAR(30)
);

-- 7. RECYCLING CENTER
CREATE TABLE recycling_center (
    CenterID INT PRIMARY KEY,
    CenterName VARCHAR(100) NOT NULL,
    Address VARCHAR(255),
    CenterType VARCHAR(50),
    Capacity DECIMAL(12,2) NOT NULL,
    OperatingStatus VARCHAR(20) DEFAULT 'Active',
    ContactDetails VARCHAR(100)
);

-- 8. ROUTE STOP
CREATE TABLE route_stop (
    StopID INT PRIMARY KEY,
    RouteID INT NOT NULL,
    SequenceNo INT NOT NULL,
    Location VARCHAR(150),
    Landmark VARCHAR(120),
    ExpectedServiceTime TIME,
    StopType VARCHAR(30),
    ActiveStatus BOOLEAN DEFAULT TRUE,
    UNIQUE(RouteID, SequenceNo),
    UNIQUE(RouteID, StopID),
    FOREIGN KEY(RouteID) REFERENCES route(RouteID)
);

-- 9. COLLECTION ASSIGNMENT
CREATE TABLE collection_assignment (
    AssignmentID INT PRIMARY KEY,
    RouteID INT NOT NULL,
    VehicleID INT NOT NULL,
    ScheduledDate DATE NOT NULL,
    Shift VARCHAR(30),
    Supervisor VARCHAR(100),
    StartTime DATETIME,
    EndTime DATETIME,
    AssignmentStatus VARCHAR(25) DEFAULT 'Planned',
    TotalCollectedQuantity DECIMAL(12,2) DEFAULT 0,
    UNIQUE(VehicleID, ScheduledDate, Shift),
    FOREIGN KEY(RouteID) REFERENCES route(RouteID),
    FOREIGN KEY(VehicleID) REFERENCES vehicle(VehicleID)
);

-- 10. COLLECTION REQUEST
CREATE TABLE collection_request (
    RequestID INT PRIMARY KEY,
    CitizenID INT NOT NULL,
    HouseholdID INT NOT NULL,
    RequestDate DATE NOT NULL,
    PreferredDate DATE,
    Priority VARCHAR(20) DEFAULT 'Normal',
    Status VARCHAR(20) DEFAULT 'Pending',
    Notes VARCHAR(500),
    RouteID INT,
    StopID INT,
    FOREIGN KEY(CitizenID) REFERENCES citizen(CitizenID),
    FOREIGN KEY(HouseholdID) REFERENCES household(HouseholdID),
    FOREIGN KEY(RouteID, StopID)
        REFERENCES route_stop(RouteID, StopID)
);

-- 11. WASTE RECORD
CREATE TABLE waste_record (
    WasteRecordID INT PRIMARY KEY,
    RequestID INT NOT NULL,
    WasteCategoryID INT NOT NULL,
    EstimatedQuantity DECIMAL(12,2) NOT NULL,
    ActualQuantity DECIMAL(12,2),
    Unit VARCHAR(20) DEFAULT 'kg',
    Source VARCHAR(50),
    SegregationStatus VARCHAR(30),
    RecordedDate DATE NOT NULL,
    AssignmentID INT,
    FOREIGN KEY(RequestID)
        REFERENCES collection_request(RequestID),
    FOREIGN KEY(WasteCategoryID)
        REFERENCES waste_category(WasteCategoryID),
    FOREIGN KEY(AssignmentID)
        REFERENCES collection_assignment(AssignmentID)
);

-- 12. PROCESSING BATCH
CREATE TABLE processing_batch (
    BatchID INT PRIMARY KEY,
    CenterID INT NOT NULL,
    WasteCategoryID INT NOT NULL,
    ReceivedQuantity DECIMAL(12,2) NOT NULL,
    AcceptedQuantity DECIMAL(12,2) DEFAULT 0,
    RejectedQuantity DECIMAL(12,2) DEFAULT 0,
    ReceivedDate DATE NOT NULL,
    ProcessingStatus VARCHAR(25) DEFAULT 'Pending',
    CompletionDate DATE,
    FOREIGN KEY(CenterID)
        REFERENCES recycling_center(CenterID),
    FOREIGN KEY(WasteCategoryID)
        REFERENCES waste_category(WasteCategoryID)
);

-- 13. WORKER ASSIGNMENT
CREATE TABLE worker_assignment (
    AssignmentID INT NOT NULL,
    WorkerID INT NOT NULL,
    RoleOnAssignment VARCHAR(50),
    AssignedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(AssignmentID, WorkerID),
    FOREIGN KEY(AssignmentID)
        REFERENCES collection_assignment(AssignmentID),
    FOREIGN KEY(WorkerID)
        REFERENCES worker(WorkerID)
);

-- 14. CENTER CATEGORY ACCEPTANCE
CREATE TABLE center_category_acceptance (
    CenterID INT NOT NULL,
    WasteCategoryID INT NOT NULL,
    ActiveFrom DATE NOT NULL,
    AcceptanceRule VARCHAR(255),
    MaxDailyQuantity DECIMAL(12,2),
    ActiveStatus BOOLEAN DEFAULT TRUE,
    PRIMARY KEY(CenterID, WasteCategoryID, ActiveFrom),
    FOREIGN KEY(CenterID)
        REFERENCES recycling_center(CenterID),
    FOREIGN KEY(WasteCategoryID)
        REFERENCES waste_category(WasteCategoryID)
);

-- PHASE 3: INSERT SAMPLE DATA


INSERT INTO citizen VALUES
(1,'Aarav','Sharma','9876500001','aarav@example.com','2026-01-10','Active'),
(2,'Meera','Kaur','9876500002','meera@example.com','2026-01-12','Active');

INSERT INTO household VALUES
(101,'House 12 Green Avenue','Near Park','North','Door-to-door',TRUE),
(102,'House 8 Model Town','Near School','South','Door-to-door',TRUE);

INSERT INTO waste_category VALUES
(201,'Plastic','Plastic waste',TRUE,'Keep clean',TRUE),
(202,'Organic','Food and garden waste',TRUE,'Use covered bin',TRUE),
(203,'Paper','Paper and cardboard',TRUE,'Keep dry',TRUE);

INSERT INTO route VALUES
(301,'R-NORTH-01','North','North Depot','Recycling Hub',12.5,60,'Active'),
(302,'R-SOUTH-01','South','South Depot','Recycling Hub',9.2,45,'Active');

INSERT INTO vehicle VALUES
(401,'PB-10-AB-1234','Compactor',2500,'Diesel','Available','North'),
(402,'PB-10-CD-5678','Mini Truck',1200,'Electric','Available','South');

INSERT INTO worker VALUES
(501,'Rohan','Singh','9876510001','Driver','2025-06-01','Active','Certified'),
(502,'Simran','Kaur','9876510002','Collector','2025-07-15','Active','Certified');

INSERT INTO recycling_center VALUES
(601,'Green Recycling Centre','Industrial Area North',
 'Recycling',10000,'Active','green@example.com');

INSERT INTO route_stop VALUES
(701,301,1,'Green Avenue','Near Park','09:00:00','Residential',TRUE),
(702,302,1,'Model Town','Near School','10:00:00','Residential',TRUE);

INSERT INTO collection_assignment VALUES
(801,301,401,'2026-12-20','Morning','Municipal Supervisor',
 NULL,NULL,'Planned',0);

INSERT INTO collection_request VALUES
(901,1,101,'2026-12-15','2026-12-20','High',
 'Pending','Household waste pickup',NULL,NULL),
(902,2,102,'2026-12-15','2026-12-21','Normal',
 'Pending','Dry recyclable waste',NULL,NULL);

INSERT INTO waste_record VALUES
(1001,901,201,12.50,NULL,'kg','Household','Segregated','2026-12-15',NULL),
(1002,902,203,8.00,NULL,'kg','Household','Segregated','2026-12-15',NULL);

INSERT INTO processing_batch VALUES
(1101,601,201,80,0,0,'2026-12-14','Pending',NULL),
(1102,601,203,50,0,0,'2026-12-14','Pending',NULL);

INSERT INTO worker_assignment
(AssignmentID,WorkerID,RoleOnAssignment) VALUES
(801,501,'Driver'),
(801,502,'Collector');

INSERT INTO center_category_acceptance VALUES
(601,201,'2026-01-01','Clean plastic only',500,TRUE),
(601,203,'2026-01-01','Dry paper only',300,TRUE);

-- ============================================================
-- PHASE 3: VERIFICATION QUERIES
-- ============================================================

SHOW TABLES;

SELECT * FROM citizen;
SELECT * FROM household;
SELECT * FROM collection_request;
SELECT * FROM waste_record;
SELECT * FROM waste_category;
SELECT * FROM route;
SELECT * FROM route_stop;
SELECT * FROM vehicle;
SELECT * FROM worker;
SELECT * FROM collection_assignment;
SELECT * FROM recycling_center;
SELECT * FROM processing_batch;
SELECT * FROM worker_assignment;
SELECT * FROM center_category_acceptance;

-- ============================================================
-- PHASE 4: STORED PROGRAMS
-- ============================================================

DROP PROCEDURE IF EXISTS sp_cursor_pending_requests;
DROP PROCEDURE IF EXISTS sp_cursor_batch_summary;
DROP PROCEDURE IF EXISTS sp_schedule_collection_request;
DROP PROCEDURE IF EXISTS sp_record_batch_results;

DROP FUNCTION IF EXISTS fn_request_estimated_quantity;
DROP FUNCTION IF EXISTS fn_center_remaining_capacity;

DROP TRIGGER IF EXISTS trg_validate_waste_record;
DROP TRIGGER IF EXISTS trg_check_waste_before_collected;

DELIMITER //

-- CURSOR 1: PENDING COLLECTION REQUESTS

CREATE PROCEDURE sp_cursor_pending_requests()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_request_id INT;
    DECLARE v_citizen_id INT;
    DECLARE v_date DATE;
    DECLARE v_priority VARCHAR(30);
    DECLARE v_count INT DEFAULT 0;

    DECLARE cur_requests CURSOR FOR
        SELECT RequestID,CitizenID,PreferredDate,Priority
        FROM collection_request
        WHERE Status='Pending'
        ORDER BY PreferredDate;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;

    CREATE TEMPORARY TABLE IF NOT EXISTS tmp_pending_report (
        RequestID INT,
        CitizenID INT,
        PreferredDate DATE,
        Priority VARCHAR(30)
    );

    TRUNCATE TABLE tmp_pending_report;

    OPEN cur_requests;

    request_loop: LOOP
        FETCH cur_requests
        INTO v_request_id,v_citizen_id,v_date,v_priority;

        IF v_done=1 THEN
            LEAVE request_loop;
        END IF;

        INSERT INTO tmp_pending_report
        VALUES(v_request_id,v_citizen_id,v_date,v_priority);

        SET v_count=v_count+1;
    END LOOP;

    CLOSE cur_requests;

    SELECT * FROM tmp_pending_report;
    SELECT v_count AS PendingRequestsReviewed;
END //


-- CURSOR 2: PROCESSING BATCH SUMMARY

CREATE PROCEDURE sp_cursor_batch_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_batch_id INT;
    DECLARE v_received DECIMAL(12,2);
    DECLARE v_accepted DECIMAL(12,2);
    DECLARE v_rejected DECIMAL(12,2);

    DECLARE total_received DECIMAL(14,2) DEFAULT 0;
    DECLARE total_accepted DECIMAL(14,2) DEFAULT 0;
    DECLARE total_rejected DECIMAL(14,2) DEFAULT 0;

    DECLARE cur_batches CURSOR FOR
        SELECT BatchID,ReceivedQuantity,AcceptedQuantity,RejectedQuantity
        FROM processing_batch
        ORDER BY ReceivedDate;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;

    OPEN cur_batches;

    batch_loop: LOOP
        FETCH cur_batches
        INTO v_batch_id,v_received,v_accepted,v_rejected;

        IF v_done=1 THEN
            LEAVE batch_loop;
        END IF;

        SET total_received=total_received+v_received;
        SET total_accepted=total_accepted+v_accepted;
        SET total_rejected=total_rejected+v_rejected;
    END LOOP;

    CLOSE cur_batches;

    SELECT total_received AS TotalReceived,
           total_accepted AS TotalAccepted,
           total_rejected AS TotalRejected;
END //


-- STORED PROCEDURE 1: SCHEDULE COLLECTION REQUEST

CREATE PROCEDURE sp_schedule_collection_request(
    IN p_RequestID INT,
    IN p_RouteID INT,
    IN p_StopID INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_waste_count INT DEFAULT 0;
    DECLARE v_stop_count INT DEFAULT 0;
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        GET DIAGNOSTICS CONDITION 1 @error_message=MESSAGE_TEXT;
        SET p_message=LEFT(@error_message,255);
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_waste_count
    FROM waste_record
    WHERE RequestID=p_RequestID;

    IF v_waste_count=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Request must have a waste record';
    END IF;

    SELECT COUNT(*) INTO v_stop_count
    FROM route_stop
    WHERE StopID=p_StopID
      AND RouteID=p_RouteID
      AND ActiveStatus=TRUE;

    IF v_stop_count=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid route or stop';
    END IF;

    SELECT Status INTO v_status
    FROM collection_request
    WHERE RequestID=p_RequestID
    FOR UPDATE;

    IF v_status<>'Pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Only pending requests can be scheduled';
    END IF;

    UPDATE collection_request
    SET RouteID=p_RouteID,
        StopID=p_StopID,
        Status='Scheduled'
    WHERE RequestID=p_RequestID;

    COMMIT;

    SET p_message='Collection request scheduled successfully';
END //


-- STORED PROCEDURE 2: RECORD PROCESSING BATCH RESULTS

CREATE PROCEDURE sp_record_batch_results(
    IN p_BatchID INT,
    IN p_AcceptedQuantity DECIMAL(12,2),
    IN p_RejectedQuantity DECIMAL(12,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_received DECIMAL(12,2);
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        GET DIAGNOSTICS CONDITION 1 @error_message=MESSAGE_TEXT;
        SET p_message=LEFT(@error_message,255);
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM processing_batch
    WHERE BatchID=p_BatchID;

    IF v_count=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Batch does not exist';
    END IF;

    SELECT ReceivedQuantity INTO v_received
    FROM processing_batch
    WHERE BatchID=p_BatchID
    FOR UPDATE;

    IF p_AcceptedQuantity<0 OR p_RejectedQuantity<0
       OR p_AcceptedQuantity IS NULL
       OR p_RejectedQuantity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Invalid processing quantities';
    END IF;

    IF p_AcceptedQuantity+p_RejectedQuantity>v_received THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Processed quantity exceeds received quantity';
    END IF;

    UPDATE processing_batch
    SET AcceptedQuantity=p_AcceptedQuantity,
        RejectedQuantity=p_RejectedQuantity,
        ProcessingStatus='Completed',
        CompletionDate=CURRENT_DATE
    WHERE BatchID=p_BatchID;

    COMMIT;

    SET p_message='Processing batch updated successfully';
END //


-- FUNCTION 1: ESTIMATED WASTE QUANTITY

CREATE FUNCTION fn_request_estimated_quantity(
    p_RequestID INT
)
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(14,2);

    SELECT COALESCE(SUM(EstimatedQuantity),0)
    INTO v_total
    FROM waste_record
    WHERE RequestID=p_RequestID;

    RETURN v_total;
END //


-- FUNCTION 2: REMAINING CENTER CAPACITY

CREATE FUNCTION fn_center_remaining_capacity(
    p_CenterID INT
)
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
    DECLARE v_capacity DECIMAL(14,2) DEFAULT 0;
    DECLARE v_received DECIMAL(14,2) DEFAULT 0;

    SELECT COALESCE(MAX(Capacity),0)
    INTO v_capacity
    FROM recycling_center
    WHERE CenterID=p_CenterID;

    SELECT COALESCE(SUM(ReceivedQuantity),0)
    INTO v_received
    FROM processing_batch
    WHERE CenterID=p_CenterID;

    RETURN GREATEST(v_capacity-v_received,0);
END //


-- TRIGGER 1: VALIDATE WASTE RECORD

CREATE TRIGGER trg_validate_waste_record
BEFORE INSERT ON waste_record
FOR EACH ROW
BEGIN
    IF NEW.EstimatedQuantity<0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Estimated quantity cannot be negative';
    END IF;

    IF NEW.ActualQuantity<0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Actual quantity cannot be negative';
    END IF;
END //


-- TRIGGER 2: VALIDATE COLLECTION STATUS

CREATE TRIGGER trg_check_waste_before_collected
BEFORE UPDATE ON collection_request
FOR EACH ROW
BEGIN
    DECLARE v_count INT DEFAULT 0;

    IF NEW.Status='Collected' AND OLD.Status<>'Collected' THEN

        SELECT COUNT(*) INTO v_count
        FROM waste_record
        WHERE RequestID=OLD.RequestID;

        IF v_count=0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Waste record required before collection';
        END IF;

    END IF;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: TEST THE STORED PROGRAMS
-- ============================================================

CALL sp_cursor_pending_requests();

CALL sp_cursor_batch_summary();

SET @msg='';

CALL sp_schedule_collection_request(
    901,301,701,@msg
);

SELECT @msg AS SchedulingResult;

SET @msg='';

CALL sp_record_batch_results(
    1101,70.00,10.00,@msg
);

SELECT @msg AS BatchUpdateResult;

SELECT fn_request_estimated_quantity(901)
AS EstimatedWaste;

SELECT fn_center_remaining_capacity(601)
AS RemainingCapacity;

-- FINAL DATABASE VERIFICATION

SHOW TABLES;

SELECT * FROM collection_request;
SELECT * FROM waste_record;
SELECT * FROM processing_batch;

-- END OF COMPLETE DBMS PROJECT


