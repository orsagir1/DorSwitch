-- DorSwitch Database with Stored Procedures
CREATE DATABASE IF NOT EXISTS DorSwitch;
USE DorSwitch;

-- Partner Table
CREATE TABLE Partner (
    PartnerID INT PRIMARY KEY,
    CompanyName VARCHAR(100),
    Street VARCHAR(100),
    HomeNumber VARCHAR(20),
    City VARCHAR(50),
    PhoneNumber VARCHAR(20),
    EmailAddress VARCHAR(100)
);

-- Client Table
CREATE TABLE Client (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    PartnerID INT,
    PrivateName VARCHAR(50),
    FamilyName VARCHAR(50),
    Street VARCHAR(100),
    HomeNumber VARCHAR(20),
    City VARCHAR(50),
    EmailAddress VARCHAR(100),
    PhoneNumber VARCHAR(20),
    FOREIGN KEY (PartnerID) REFERENCES Partner(PartnerID)
);

-- Connection Table
CREATE TABLE Connection (
    ConnectionNumber INT PRIMARY KEY,
    Street VARCHAR(100),
    HomeNumber VARCHAR(20),
    City VARCHAR(50)
);

-- Meter Table
CREATE TABLE Meter (
    MeterNo INT PRIMARY KEY,
    ConnectionNumber INT,
    FOREIGN KEY (ConnectionNumber) REFERENCES Connection(ConnectionNumber)
);

-- ClientConnections Table
CREATE TABLE ClientConnections (
    RecordID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    ConnectionNumber INT,
    MeterNo INT,
    PartnerID INT,
    IsActive BIT DEFAULT 1,
    ValidFrom DATE DEFAULT (CURDATE()),
    ValidTo DATE,
    FOREIGN KEY (CustomerID) REFERENCES Client(CustomerID),
    FOREIGN KEY (ConnectionNumber) REFERENCES Connection(ConnectionNumber),
    FOREIGN KEY (MeterNo) REFERENCES Meter(MeterNo),
    FOREIGN KEY (PartnerID) REFERENCES Partner(PartnerID)
);

-- Status Table
CREATE TABLE Status (
    StatusID INT PRIMARY KEY,
    StatusName VARCHAR(50),
    StatusOrder INT
);

-- RequestTypes Table
CREATE TABLE RequestTypes (
    RequestTypeID INT PRIMARY KEY,
    RequestTypeName VARCHAR(50) UNIQUE
);

-- Requests Table
CREATE TABLE Requests (
    RequestID INT PRIMARY KEY AUTO_INCREMENT,
    PartnerID INT,
    MeterNo INT,
    ConnectionNumber INT,
    CustomerID INT,
    StatusID INT DEFAULT 1,
    RequestTypeID INT,
    RequestDate DATE DEFAULT (CURDATE()),
    FOREIGN KEY (PartnerID) REFERENCES Partner(PartnerID),
    FOREIGN KEY (MeterNo) REFERENCES Meter(MeterNo),
    FOREIGN KEY (ConnectionNumber) REFERENCES Connection(ConnectionNumber),
    FOREIGN KEY (CustomerID) REFERENCES Client(CustomerID),
    FOREIGN KEY (StatusID) REFERENCES Status(StatusID),
    FOREIGN KEY (RequestTypeID) REFERENCES RequestTypes(RequestTypeID)
);

-- Insert Default Data
INSERT INTO RequestTypes (RequestTypeID, RequestTypeName) VALUES
  (1, 'Move'),
  (2, 'Disconnect'),
  (3, 'Reconnect'),
  (4, 'Status Inquiry'),
  (5, 'Data Update');

INSERT INTO Status (StatusID, StatusName, StatusOrder) VALUES
  (1, 'New', 1),
  (2, 'Approved', 2),
  (3, 'Rejected', 3),
  (4, 'Cancelled', 4),
  (5, 'Pending Pela Response', 5);

-- Stored Procedures

DELIMITER //

-- SP1: Create New Client and Request
CREATE PROCEDURE sp_CreateClientAndRequest(
    IN p_PartnerID INT,
    IN p_FirstName VARCHAR(50),
    IN p_LastName VARCHAR(50),
    IN p_Street VARCHAR(100),
    IN p_HomeNumber VARCHAR(20),
    IN p_City VARCHAR(50),
    IN p_Email VARCHAR(100),
    IN p_PhoneNumber VARCHAR(20),
    IN p_MeterNo INT,
    IN p_ConnectionNumber INT
)
BEGIN
    DECLARE v_CustomerID INT;
    DECLARE v_RequestID INT;
    
    -- Insert new client with all address fields
    INSERT INTO Client (PartnerID, PrivateName, FamilyName, Street, HomeNumber, City, EmailAddress, PhoneNumber)
    VALUES (p_PartnerID, p_FirstName, p_LastName, p_Street, p_HomeNumber, p_City, p_Email, p_PhoneNumber);
    
    SET v_CustomerID = LAST_INSERT_ID();
    
    -- Insert connection if it doesn't exist
    INSERT IGNORE INTO Connection (ConnectionNumber, Street, HomeNumber, City)
    VALUES (p_ConnectionNumber, p_Street, p_HomeNumber, p_City);
    
    -- Insert meter if it doesn't exist
    INSERT IGNORE INTO Meter (MeterNo, ConnectionNumber)
    VALUES (p_MeterNo, p_ConnectionNumber);
    
    -- Insert client connection record
    INSERT INTO ClientConnections (CustomerID, ConnectionNumber, MeterNo, PartnerID)
    VALUES (v_CustomerID, p_ConnectionNumber, p_MeterNo, p_PartnerID);
    
    -- Insert new request with default status 'New' and RequestTypeID = 1
    INSERT INTO Requests (PartnerID, MeterNo, ConnectionNumber, CustomerID, StatusID, RequestTypeID)
    VALUES (p_PartnerID, p_MeterNo, p_ConnectionNumber, v_CustomerID, 1, 1);
    
    SET v_RequestID = LAST_INSERT_ID();
    
    SELECT v_RequestID as RequestID, v_CustomerID as CustomerID;
END //

-- SP2: Get Request by Meter/Connection
CREATE PROCEDURE sp_GetRequestsByMeterConnection(
    IN p_MeterNo INT,
    IN p_ConnectionNumber INT
)
BEGIN
    SELECT 
        r.MeterNo,
        r.ConnectionNumber,
        r.RequestDate,
        s.StatusName
    FROM Requests r
    JOIN Status s ON r.StatusID = s.StatusID
    WHERE (p_MeterNo IS NULL OR r.MeterNo = p_MeterNo)
      AND (p_ConnectionNumber IS NULL OR r.ConnectionNumber = p_ConnectionNumber);
END //

-- SP3: Get Client Status Report
CREATE PROCEDURE sp_GetClientStatusReport(
    IN p_DateFrom DATE,
    IN p_DateTo DATE,
    IN p_StatusName VARCHAR(50)
)
BEGIN
    SELECT 
        r.ConnectionNumber,
        r.CustomerID,
        r.RequestDate,
        c.PrivateName,
        c.FamilyName,
        c.CustomerID,
        c.PhoneNumber,
        c.EmailAddress
    FROM Requests r
    JOIN Client c ON r.CustomerID = c.CustomerID
    JOIN Status s ON r.StatusID = s.StatusID
    WHERE r.RequestDate BETWEEN p_DateFrom AND p_DateTo
      AND (p_StatusName IS NULL OR s.StatusName = p_StatusName);
END //

-- SP4: Get Request for Status Update
CREATE PROCEDURE sp_GetRequestForUpdate(
    IN p_RequestID INT
)
BEGIN
    SELECT 
        r.RequestID,
        r.MeterNo,
        s.StatusName,
        r.StatusID
    FROM Requests r
    JOIN Status s ON r.StatusID = s.StatusID
    WHERE r.RequestID = p_RequestID;
END //

-- SP5: Update Request Status
CREATE PROCEDURE sp_UpdateRequestStatus(
    IN p_RequestID INT,
    IN p_StatusID INT
)
BEGIN
    UPDATE Requests 
    SET StatusID = p_StatusID 
    WHERE RequestID = p_RequestID;
    
    SELECT 
        r.RequestID,
        r.MeterNo,
        s.StatusName
    FROM Requests r
    JOIN Status s ON r.StatusID = s.StatusID
    WHERE r.RequestID = p_RequestID;
END //

-- SP6: Get All Status Options
CREATE PROCEDURE sp_GetAllStatuses()
BEGIN
    SELECT StatusID, StatusName FROM Status ORDER BY StatusOrder;
END //

-- SP7: Get All Request Types
CREATE PROCEDURE sp_GetAllRequestTypes()
BEGIN
    SELECT RequestTypeID, RequestTypeName FROM RequestTypes;
END //

-- SP8: Partner Login
CREATE PROCEDURE sp_PartnerLogin(
    IN p_CompanyName VARCHAR(100)
)
BEGIN
    SELECT PartnerID, CompanyName FROM Partner WHERE CompanyName = p_CompanyName;
END //

-- SP9: Create New Request (Original)
CREATE PROCEDURE sp_CreateRequest(
    IN p_PartnerID INT,
    IN p_MeterNo INT,
    IN p_ConnectionNumber INT,
    IN p_CustomerID INT,
    IN p_RequestTypeID INT
)
BEGIN
    INSERT INTO Requests (PartnerID, MeterNo, ConnectionNumber, CustomerID, RequestTypeID)
    VALUES (p_PartnerID, p_MeterNo, p_ConnectionNumber, p_CustomerID, p_RequestTypeID);
    SELECT LAST_INSERT_ID() as RequestID;
END //

DELIMITER ;