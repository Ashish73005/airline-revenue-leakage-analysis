
SET SQL_SAFE_UPDATES = 1;

USE airline_analytics;
SELECT 
    f.Flight_ID,
    f.Flight_Number,
    f.Origin,
    f.Destination,
    f.Total_Seats,
    COUNT(b.Ticket_ID) AS Passengers_Booked,
    ROUND((COUNT(b.Ticket_ID) / f.Total_Seats) * 100, 2) AS Load_Factor_Pct,
    SUM(b.Base_Fare + b.Taxes_Fees + b.Ancillary_Revenue - b.Refund_Amount) AS Net_Flight_Revenue
FROM Dim_Flights f
LEFT JOIN Bookings b ON f.Flight_ID = b.Flight_ID
GROUP BY f.Flight_ID, f.Flight_Number, f.Origin, f.Destination, f.Total_Seats;

WITH Booking_Lead_Times AS (
    SELECT 
        b.Booking_ID,
        b.Ticket_ID,
        b.Fare_Class,
        b.Base_Fare AS Actual_Fare,
        DATEDIFF(f.Departure_Time, b.Booking_Date) AS Lead_Days,
        (p.Expected_Base_Fare * p.Seasonality_Multiplier) AS Target_Fare
    FROM Bookings b
    JOIN Dim_Flights f ON b.Flight_ID = f.Flight_ID
    JOIN Dim_Pricing_Rules p ON b.Fare_Class = p.Fare_Class
)
SELECT 
    Booking_ID,
    Ticket_ID,
    Fare_Class,
    Lead_Days,
    Actual_Fare,
    Target_Fare,
    ROUND(Target_Fare - Actual_Fare, 2) AS Revenue_Leakage
FROM Booking_Lead_Times
WHERE Actual_Fare < Target_Fare;