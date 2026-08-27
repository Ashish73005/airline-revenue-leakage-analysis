-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS airline_analytics;
USE airline_analytics;

-- 2. Create Customers Dimension Table
CREATE TABLE Dim_Customers (
    Customer_ID VARCHAR(20) PRIMARY KEY,
    Loyalty_Tier VARCHAR(20),
    Signup_Date DATE
);

-- 3. Create Flights Dimension Table
CREATE TABLE Dim_Flights (
    Flight_ID VARCHAR(20) PRIMARY KEY,
    Flight_Number VARCHAR(10),
    Origin VARCHAR(3),
    Destination VARCHAR(3),
    Distance_Miles INT,
    Departure_Time DATETIME,
    Aircraft_Type VARCHAR(50),
    Total_Seats INT
);

-- 4. Create Pricing Rules Dimension Table
CREATE TABLE Dim_Pricing_Rules (
    Rule_ID VARCHAR(20) PRIMARY KEY,
    Fare_Class VARCHAR(20),
    Days_Before_Departure INT,
    Expected_Base_Fare DECIMAL(10, 2),
    Seasonality_Multiplier DECIMAL(3, 2)
);

-- 5. Create Bookings Fact Table
CREATE TABLE Fact_Bookings (
    Booking_ID VARCHAR(20),
    Ticket_ID VARCHAR(20),
    Flight_ID VARCHAR(20),
    Customer_ID VARCHAR(20),
    Booking_Date VARCHAR(50),
    Fare_Class VARCHAR(20),
    Base_Fare DECIMAL(10, 2),
    Taxes_Fees DECIMAL(10, 2),
    Ancillary_Revenue DECIMAL(10, 2),
    Total_Paid DECIMAL(10, 2),
    Refund_Amount DECIMAL(10, 2),
    Discount_Code VARCHAR(20)
);

USE airline_analytics;
SET SQL_SAFE_UPDATES = 0;

-- 2. Standardize text strings in Fact_Bookings
UPDATE Fact_Bookings 
SET Booking_Date = CASE 
    WHEN Booking_Date LIKE '%/%' THEN DATE_FORMAT(STR_TO_DATE(Booking_Date, '%c/%e/%Y %H:%i:%s'), '%Y-%m-%d')
    WHEN Booking_Date LIKE '%-%' THEN LEFT(Booking_Date, 10)
    ELSE Booking_Date 
END
-- Directly convert the column types
ALTER TABLE Fact_Bookings 
MODIFY COLUMN Booking_Date DATE;
SET SQL_SAFE_UPDATES = 1;

DESCRIBE Fact_Bookings Booking_Date;
RENAME TABLE Fact_Bookings TO Bookings;


ALTER TABLE Dim_Flights 
MODIFY COLUMN Departure_Time VARCHAR(50);
USE airline_analytics;
SET SQL_SAFE_UPDATES = 0;

-- 1. Standardize string dates to standard YYYY-MM-DD HH:MM:SS format
UPDATE Dim_Flights 
SET Departure_Time = CASE 
    -- 12-hour format with AM/PM (e.g., '1/1/2026 08:00:00 AM' or '2026-01-01 08:00:00 AM')
    WHEN Departure_Time LIKE '%AM%' OR Departure_Time LIKE '%PM%' THEN 
        CASE 
            WHEN Departure_Time LIKE '%/%' THEN 
                DATE_FORMAT(STR_TO_DATE(Departure_Time, '%c/%e/%Y %r'), '%Y-%m-%d %H:%i:%s')
            WHEN Departure_Time LIKE '%-%' AND Departure_Time NOT LIKE '20%' THEN 
                DATE_FORMAT(STR_TO_DATE(Departure_Time, '%c-%e-%Y %r'), '%Y-%m-%d %H:%i:%s')
            ELSE 
                DATE_FORMAT(STR_TO_DATE(Departure_Time, '%Y-%m-%d %r'), '%Y-%m-%d %H:%i:%s')
        END

    -- 24-hour format with slashes (e.g., '1/1/2026 14:00:00')
    WHEN Departure_Time LIKE '%/%' THEN 
        DATE_FORMAT(STR_TO_DATE(Departure_Time, '%c/%e/%Y %H:%i:%s'), '%Y-%m-%d %H:%i:%s')

    -- 24-hour format with non-ISO hyphens (e.g., '1-1-2026 14:00:00')
    WHEN Departure_Time LIKE '%-%' AND Departure_Time NOT LIKE '20%' THEN 
        DATE_FORMAT(STR_TO_DATE(Departure_Time, '%c-%e-%Y %H:%i:%s'), '%Y-%m-%d %H:%i:%s')

    -- Already standard 24-hour ISO string
    ELSE Departure_Time  
END;

-- 2. Verify no unparsed/NULL strings remain before altering table schema
SELECT Departure_Time 
FROM Dim_Flights 
WHERE STR_TO_DATE(Departure_Time, '%Y-%m-%d %H:%i:%s') IS NULL;

-- 3. Convert column type to DATETIME
ALTER TABLE Dim_Flights 
MODIFY COLUMN Departure_Time DATETIME;

SET SQL_SAFE_UPDATES = 1;





