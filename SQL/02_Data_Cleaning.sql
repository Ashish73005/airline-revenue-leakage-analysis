
USE airline_analytics;

-- 1. Verify all records loaded properly
SELECT 'Dim_Customers' AS Table_Name, COUNT(*) AS Total_Rows FROM Dim_Customers
UNION ALL
SELECT 'Dim_Flights', COUNT(*) FROM Dim_Flights
UNION ALL
SELECT 'Dim_Pricing_Rules', COUNT(*) FROM Dim_Pricing_Rules
UNION ALL
SELECT 'Bookings', COUNT(*) FROM Bookings;

-- 2. Fill NULL financial values with 0.00 (Disable Safe Updates temporarily)
SET SQL_SAFE_UPDATES = 0;

UPDATE Bookings 
SET Ancillary_Revenue = IFNULL(Ancillary_Revenue, 0.00),
    Refund_Amount = IFNULL(Refund_Amount, 0.00),
    Taxes_Fees = IFNULL(Taxes_Fees, 0.00);



-- 3. Remove duplicate tickets, retaining the latest booking date
DELETE FROM Bookings
WHERE Booking_ID IN (
    SELECT Booking_ID FROM (
        SELECT Booking_ID,
               ROW_NUMBER() OVER (PARTITION BY Ticket_ID ORDER BY Booking_Date DESC) as rn
        FROM Bookings
    ) duplicates
    WHERE rn > 1
);





