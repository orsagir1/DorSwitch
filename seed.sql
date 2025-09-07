-- Seed data for DorSwitch Management System
USE DorSwitch;

-- Insert Partners
INSERT INTO Partner (PartnerID, CompanyName, Street, HomeNumber, City, PhoneNumber, EmailAddress) VALUES
(1, 'Cellcom', 'Dizengoff St', '50', 'Tel Aviv', '03-1234567', 'info@cellcom.co.il'),
(2, 'Bezeq', 'Rothschild Blvd', '132', 'Tel Aviv', '03-2345678', 'contact@bezeq.co.il'),
(3, 'Partner', 'Herzl St', '25', 'Jerusalem', '02-3456789', 'support@partner.co.il'),
(4, 'Tapuz', 'Ben Gurion Ave', '88', 'Haifa', '04-4567890', 'hello@tapuz.co.il'),
(5, 'Apple', 'Rabin Square', '1', 'Tel Aviv', '03-5678901', 'service@apple.co.il');

-- Generate 1000 clients with sample data
DELIMITER //

CREATE PROCEDURE GenerateClients()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_PartnerID INT;
    DECLARE v_StatusID INT;
    DECLARE v_ConnectionNumber INT;
    DECLARE v_MeterNo INT;
    DECLARE v_CustomerID INT;
    DECLARE v_RequestDate DATE;
    
    WHILE i <= 1000 DO
        -- Random partner (1-5)
        SET v_PartnerID = FLOOR(1 + (RAND() * 5));
        
        -- Random status distribution: 30% New, 25% Pending, 20% Approved, 15% Rejected, 10% Cancelled
        SET v_StatusID = CASE 
            WHEN RAND() < 0.30 THEN 1  -- New
            WHEN RAND() < 0.55 THEN 5  -- Pending Pela Response
            WHEN RAND() < 0.75 THEN 2  -- Approved
            WHEN RAND() < 0.90 THEN 3  -- Rejected
            ELSE 4                     -- Cancelled
        END;
        
        SET v_ConnectionNumber = 1000 + i;
        SET v_MeterNo = 2000 + i;
        SET v_RequestDate = DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND() * 365) DAY);
        
        -- Insert client
        INSERT INTO Client (PartnerID, PrivateName, FamilyName, Street, HomeNumber, City, EmailAddress, PhoneNumber)
        VALUES (
            v_PartnerID,
            CONCAT('FirstName', i),
            CONCAT('LastName', i),
            CONCAT('Street', MOD(i, 50) + 1),
            CONCAT(MOD(i, 999) + 1),
            CASE MOD(i, 5)
                WHEN 0 THEN 'Tel Aviv'
                WHEN 1 THEN 'Jerusalem'
                WHEN 2 THEN 'Haifa'
                WHEN 3 THEN 'Beer Sheva'
                ELSE 'Netanya'
            END,
            CONCAT('client', i, '@email.com'),
            CONCAT('05', LPAD(FLOOR(RAND() * 99999999), 8, '0'))
        );
        
        SET v_CustomerID = LAST_INSERT_ID();
        
        -- Insert connection
        INSERT INTO Connection (ConnectionNumber, Street, HomeNumber, City)
        VALUES (
            v_ConnectionNumber,
            CONCAT('Street', MOD(i, 50) + 1),
            CONCAT(MOD(i, 999) + 1),
            CASE MOD(i, 5)
                WHEN 0 THEN 'Tel Aviv'
                WHEN 1 THEN 'Jerusalem'
                WHEN 2 THEN 'Haifa'
                WHEN 3 THEN 'Beer Sheva'
                ELSE 'Netanya'
            END
        );
        
        -- Insert meter
        INSERT INTO Meter (MeterNo, ConnectionNumber)
        VALUES (v_MeterNo, v_ConnectionNumber);
        
        -- Insert client connection
        INSERT INTO ClientConnections (CustomerID, ConnectionNumber, MeterNo, PartnerID, ValidFrom)
        VALUES (v_CustomerID, v_ConnectionNumber, v_MeterNo, v_PartnerID, v_RequestDate);
        
        -- Insert request
        INSERT INTO Requests (PartnerID, MeterNo, ConnectionNumber, CustomerID, StatusID, RequestTypeID, RequestDate)
        VALUES (v_PartnerID, v_MeterNo, v_ConnectionNumber, v_CustomerID, v_StatusID, 1, v_RequestDate);
        
        SET i = i + 1;
    END WHILE;
END //

DELIMITER ;

-- Execute the procedure to generate data
CALL GenerateClients();

-- Drop the temporary procedure
DROP PROCEDURE GenerateClients;

-- Display summary
SELECT 
    p.CompanyName,
    COUNT(c.CustomerID) as ClientCount
FROM Partner p
LEFT JOIN Client c ON p.PartnerID = c.PartnerID
GROUP BY p.PartnerID, p.CompanyName
ORDER BY p.PartnerID;

SELECT 
    s.StatusName,
    COUNT(r.RequestID) as RequestCount
FROM Status s
LEFT JOIN Requests r ON s.StatusID = r.StatusID
GROUP BY s.StatusID, s.StatusName
ORDER BY s.StatusID;