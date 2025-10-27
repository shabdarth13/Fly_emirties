CREATE TABLE airlines (
    iata_code VARCHAR(10) PRIMARY KEY,
    airline_name VARCHAR(200)
);

SELECT COUNT (*) FROM airlines;
SELECT * FROM airlines LIMIT 10;


CREATE TABLE airports (
    iata_code VARCHAR(5) PRIMARY KEY,
    airport_name VARCHAR(200),
    city VARCHAR(100),
    state VARCHAR(50),
    country VARCHAR(50),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6)
);

SELECT COUNT (*) FROM airports;
SELECT * FROM airports LIMIT 10;


CREATE TABLE flights (
    year INT,
    month INT,
    day INT,
    day_of_week INT,
    airline VARCHAR(2),
    flight_number VARCHAR(10),
    tail_number VARCHAR(10),
    origin_airport VARCHAR(5),
    destination_airport VARCHAR(5),
    scheduled_departure INT,
    departure_time INT,
    departure_delay INT,
    taxi_out INT,
    wheels_off INT,
    scheduled_time INT,
    elapsed_time INT,
    air_time INT,
    distance INT,
    wheels_on INT,
    taxi_in INT,
    scheduled_arrival INT,
    arrival_time INT,
    arrival_delay INT,
    diverted BOOLEAN,
    cancelled BOOLEAN,
    cancellation_reason VARCHAR(1),
    air_system_delay INT,
    security_delay INT,
    airline_delay INT,
    late_aircraft_delay INT,
    weather_delay INT
);


SELECT COUNT (*) FROM flights;
SELECT * FROM flights LIMIT 10;



ALTER TABLE flights
ADD CONSTRAINT fk_airline FOREIGN KEY (airline) REFERENCES airlines(iata_code);

ALTER TABLE flights
ADD CONSTRAINT fk_origin FOREIGN KEY (origin_airport) REFERENCES airports(iata_code);

ALTER TABLE flights
ADD CONSTRAINT fk_destination FOREIGN KEY (destination_airport) REFERENCES airports(iata_code);



ALTER TABLE flights ADD COLUMN flight_date DATE;

UPDATE flights
SET flight_date = TO_DATE(year || '-' || month || '-' || day, 'YYYY-MM-DD');

SELECT flight_date, year, month, day
FROM flights
LIMIT 5;



ALTER TABLE flights ADD COLUMN scheduled_departure_time TIME;
ALTER TABLE flights ADD COLUMN scheduled_arrival_time TIME;

UPDATE flights
SET scheduled_departure_time = 
    TO_TIMESTAMP(LPAD(
        CASE WHEN scheduled_departure = 2400 THEN 0 ELSE scheduled_departure END::TEXT, 
        4, '0'), 
    'HH24MI')::TIME,
    
    scheduled_arrival_time = 
    TO_TIMESTAMP(LPAD(
        CASE WHEN scheduled_arrival = 2400 THEN 0 ELSE scheduled_arrival END::TEXT, 
        4, '0'), 
    'HH24MI')::TIME;



ALTER TABLE flights ADD COLUMN departure_period TEXT;

UPDATE flights
SET departure_period = CASE 
    WHEN scheduled_departure_time BETWEEN TIME '00:00' AND TIME '05:59' THEN 'Late Night'
    WHEN scheduled_departure_time BETWEEN TIME '06:00' AND TIME '11:59' THEN 'Morning'
    WHEN scheduled_departure_time BETWEEN TIME '12:00' AND TIME '17:59' THEN 'Afternoon'
    WHEN scheduled_departure_time BETWEEN TIME '18:00' AND TIME '23:59' THEN 'Evening'
    ELSE 'Unknown'
END;



ALTER TABLE flights ADD COLUMN is_delayed BOOLEAN;

UPDATE flights
SET is_delayed = arrival_delay > 15;



ALTER TABLE flights ADD COLUMN total_delay INT;

UPDATE flights
SET total_delay = COALESCE(air_system_delay, 0) + COALESCE(security_delay, 0) +
                  COALESCE(airline_delay, 0) + COALESCE(late_aircraft_delay, 0) + 
                  COALESCE(weather_delay, 0);



ALTER TABLE flights ADD COLUMN flight_length TEXT;

UPDATE flights
SET flight_length = CASE
    WHEN distance < 500 THEN 'Short'
    WHEN distance BETWEEN 500 AND 1500 THEN 'Medium'
    ELSE 'Long'
END;




SELECT COUNT(*) AS total_flights
FROM flights;

SELECT COUNT(DISTINCT airline) AS total_airlines
FROM flights;

SELECT COUNT(DISTINCT origin_airport) + COUNT(DISTINCT destination_airport) AS total_airports
FROM flights;

SELECT COUNT(DISTINCT iata_code) AS total_airports
FROM airports;

SELECT 
    MIN(flight_date) AS earliest_flight,
    MAX(flight_date) AS latest_flight
FROM flights;

SELECT 
    ROUND(100.0 * COUNT(*) FILTER (WHERE is_delayed) / COUNT(*), 2) AS percent_delayed
FROM flights;

SELECT 
    ROUND(100.0 * COUNT(*) FILTER (WHERE cancelled = TRUE) / COUNT(*), 2) AS percent_cancelled
FROM flights;




SELECT 
    year,
    month,
    COUNT(*) AS total_flights
FROM flights
GROUP BY year, month
ORDER BY year, month;

SELECT 
    year,
    month,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay
FROM flights
WHERE cancelled = FALSE
GROUP BY year, month
ORDER BY year, month;

SELECT 
    year,
    month,
    COUNT(*) FILTER (WHERE cancelled = TRUE) AS cancelled_flights,
    COUNT(*) AS total_flights,
    ROUND(100.0 * COUNT(*) FILTER (WHERE cancelled = TRUE) / COUNT(*), 2) AS cancellation_rate
FROM flights
GROUP BY year, month
ORDER BY year, month;




SELECT 
    origin_airport,
    COUNT(*) AS total_departures
FROM flights
GROUP BY origin_airport
ORDER BY total_departures DESC
LIMIT 10;

SELECT 
    destination_airport,
    COUNT(*) AS total_arrivals
FROM flights
GROUP BY destination_airport
ORDER BY total_arrivals DESC
LIMIT 10;

SELECT 
    origin_airport,
    destination_airport,
    COUNT(*) AS total_flights
FROM flights
GROUP BY origin_airport, destination_airport
ORDER BY total_flights DESC
LIMIT 10;

SELECT 
    origin_airport,
    destination_airport,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) AS total_flights
FROM flights
WHERE cancelled = FALSE
GROUP BY origin_airport, destination_airport
HAVING COUNT(*) > 100
ORDER BY avg_arrival_delay DESC
LIMIT 10;



SELECT 
    a.airline_name,
    COUNT(*) AS total_flights
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY total_flights DESC;

SELECT 
    a.airline_name,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
WHERE f.cancelled = FALSE
GROUP BY a.airline_name
ORDER BY avg_arrival_delay DESC;

SELECT 
    a.airline_name,
    ROUND(100.0 * SUM(CASE WHEN f.cancelled THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY cancellation_rate DESC;

SELECT 
    a.airline_name,
    ROUND(100.0 * SUM(CASE WHEN f.arrival_delay > 15 THEN 1 ELSE 0 END) / COUNT(*), 2) AS percent_delayed
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
WHERE f.cancelled = FALSE
GROUP BY a.airline_name
ORDER BY percent_delayed DESC;



SELECT 
    month,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM flights
WHERE cancelled = FALSE
GROUP BY month
ORDER BY month;

SELECT 
    day_of_week,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM flights
WHERE cancelled = FALSE
GROUP BY day_of_week
ORDER BY day_of_week;

SELECT 
    departure_period,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM flights
WHERE cancelled = FALSE
GROUP BY departure_period
ORDER BY avg_arrival_delay DESC;

SELECT 
    a.airport_name,
    f.origin_airport,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airports a ON f.origin_airport = a.iata_code
WHERE f.cancelled = FALSE
GROUP BY a.airport_name, f.origin_airport
ORDER BY avg_arrival_delay DESC
LIMIT 10;

SELECT 
    a.airport_name,
    f.destination_airport,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airports a ON f.destination_airport = a.iata_code
WHERE f.cancelled = FALSE
GROUP BY a.airport_name, f.destination_airport
ORDER BY avg_arrival_delay DESC
LIMIT 10;





SELECT 
    ROUND(AVG(air_system_delay), 2) AS avg_air_system_delay,
    ROUND(AVG(security_delay), 2) AS avg_security_delay,
    ROUND(AVG(airline_delay), 2) AS avg_airline_delay,
    ROUND(AVG(late_aircraft_delay), 2) AS avg_late_aircraft_delay,
    ROUND(AVG(weather_delay), 2) AS avg_weather_delay
FROM flights
WHERE cancelled = FALSE AND arrival_delay > 0;

SELECT 
    SUM(COALESCE(air_system_delay, 0)) AS total_air_system_delay,
    SUM(COALESCE(security_delay, 0)) AS total_security_delay,
    SUM(COALESCE(airline_delay, 0)) AS total_airline_delay,
    SUM(COALESCE(late_aircraft_delay, 0)) AS total_late_aircraft_delay,
    SUM(COALESCE(weather_delay, 0)) AS total_weather_delay
FROM flights
WHERE cancelled = FALSE AND arrival_delay > 0;



SELECT 
    a.airline_name,
    COUNT(f.flight_number) AS total_flights,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay,
    SUM(CASE WHEN f.cancelled = TRUE THEN 1 ELSE 0 END) AS cancelled_flights,
    ROUND(100.0 * SUM(CASE WHEN f.cancelled = TRUE THEN 1 ELSE 0 END) / COUNT(f.flight_number), 2) AS cancellation_rate_percent
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY avg_arrival_delay;

SELECT 
    a.airline_name,
    COUNT(*) AS total_flights,
    SUM(CASE WHEN f.arrival_delay <= 15 THEN 1 ELSE 0 END) AS on_time_flights,
    ROUND(100.0 * SUM(CASE WHEN f.arrival_delay <= 15 THEN 1 ELSE 0 END) / COUNT(*), 2) AS on_time_percentage
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY on_time_percentage DESC;




SELECT 
    f.origin_airport,
    f.destination_airport,
    COUNT(*) AS total_flights
FROM flights f
GROUP BY f.origin_airport, f.destination_airport
ORDER BY total_flights DESC
LIMIT 10;

SELECT 
    f.origin_airport,
    f.destination_airport,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) AS total_flights
FROM flights f
WHERE f.arrival_delay IS NOT NULL
GROUP BY f.origin_airport, f.destination_airport
HAVING COUNT(*) > 100  -- Only consider routes with at least 100 flights
ORDER BY avg_arrival_delay DESC
LIMIT 10;

SELECT 
    f.origin_airport,
    f.destination_airport,
    SUM(f.total_delay) AS total_delay_minutes,
    COUNT(*) AS total_flights
FROM flights f
GROUP BY f.origin_airport, f.destination_airport
ORDER BY total_delay_minutes DESC
LIMIT 10;



SELECT 
    a.airport_name,
    a.city,
    a.state,
    COUNT(f.flight_number) AS departures
FROM flights f
JOIN airports a ON f.origin_airport = a.iata_code
GROUP BY a.airport_name, a.city, a.state
ORDER BY departures DESC
LIMIT 10;

SELECT 
    a.airport_name,
    a.city,
    a.state,
    COUNT(f.flight_number) AS arrivals
FROM flights f
JOIN airports a ON f.destination_airport = a.iata_code
GROUP BY a.airport_name, a.city, a.state
ORDER BY arrivals DESC
LIMIT 10;

SELECT 
    a.state,
    COUNT(*) AS total_departures
FROM flights f
JOIN airports a ON f.origin_airport = a.iata_code
GROUP BY a.state
ORDER BY total_departures DESC;



SELECT 
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    SUM(f.arrival_delay) AS total_arrival_delay
FROM flights f
JOIN airports a ON f.origin_airport = a.iata_code
WHERE f.arrival_delay IS NOT NULL
GROUP BY f.origin_airport, a.airport_name, a.city, a.state
ORDER BY total_arrival_delay DESC
LIMIT 10;

SELECT 
    f.destination_airport,
    a.airport_name,
    a.city,
    a.state,
    SUM(f.arrival_delay) AS total_arrival_delay
FROM flights f
JOIN airports a ON f.destination_airport = a.iata_code
WHERE f.arrival_delay IS NOT NULL
GROUP BY f.destination_airport, a.airport_name, a.city, a.state
ORDER BY total_arrival_delay DESC
LIMIT 10;

SELECT 
    f.destination_airport,
    a.airport_name,
    a.city,
    a.state,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airports a ON f.destination_airport = a.iata_code
WHERE f.arrival_delay IS NOT NULL
GROUP BY f.destination_airport, a.airport_name, a.city, a.state
ORDER BY avg_arrival_delay DESC
LIMIT 10;




SELECT 
    origin_airport,
    destination_airport,
    COUNT(*) AS total_flights
FROM flights
GROUP BY origin_airport, destination_airport
ORDER BY total_flights DESC
LIMIT 10;

SELECT 
    origin_airport,
    destination_airport,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) AS flight_count
FROM flights
WHERE arrival_delay IS NOT NULL
GROUP BY origin_airport, destination_airport
HAVING COUNT(*) > 100 -- optional filter for significance
ORDER BY avg_arrival_delay DESC
LIMIT 10;

SELECT 
    origin_airport,
    destination_airport,
    MAX(distance) AS route_distance
FROM flights
GROUP BY origin_airport, destination_airport
ORDER BY route_distance DESC
LIMIT 10;



SELECT 
    a.state,
    COUNT(*) AS total_flights
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
GROUP BY a.state
ORDER BY total_flights DESC
LIMIT 10;

SELECT 
    a.state,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
WHERE f.arrival_delay IS NOT NULL
GROUP BY a.state
ORDER BY avg_arrival_delay DESC
LIMIT 10;

SELECT 
    a.state,
    ROUND(100.0 * SUM(CASE WHEN f.cancelled THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
GROUP BY a.state
ORDER BY cancellation_rate DESC
LIMIT 10;



SELECT 
    a.city,
    COUNT(*) AS total_flights
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
GROUP BY a.city
ORDER BY total_flights DESC
LIMIT 10;

SELECT 
    a.city,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
WHERE f.arrival_delay IS NOT NULL
GROUP BY a.city
HAVING COUNT(*) > 1000 -- (optional: filter for busy airports)
ORDER BY avg_arrival_delay DESC
LIMIT 10;

SELECT 
    a.city,
    ROUND(100.0 * SUM(CASE WHEN f.cancelled THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate
FROM flights f
JOIN airports a
    ON f.origin_airport = a.iata_code
GROUP BY a.city
HAVING COUNT(*) > 1000 -- (optional)
ORDER BY cancellation_rate DESC
LIMIT 10;



SELECT 
    a.airline_name,
    SUM(f.weather_delay) AS total_weather_delay
FROM flights f
JOIN airlines a
    ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY total_weather_delay DESC;

SELECT 
    month,
    ROUND(AVG(weather_delay), 2) AS avg_weather_delay
FROM flights
WHERE weather_delay IS NOT NULL AND weather_delay > 0
GROUP BY month
ORDER BY month;

SELECT 
    ROUND(100.0 * COUNT(*) FILTER (WHERE weather_delay > 0) / COUNT(*), 2) AS percent_weather_delayed
FROM flights;



SELECT 
    a.airline_name,
    SUM(f.security_delay) AS total_security_delay
FROM flights f
JOIN airlines a
    ON f.airline = a.iata_code
GROUP BY a.airline_name
ORDER BY total_security_delay DESC;

SELECT 
    ap.airport_name,
    SUM(f.air_system_delay) AS total_air_system_delay
FROM flights f
JOIN airports ap
    ON f.origin_airport = ap.iata_code
GROUP BY ap.airport_name
ORDER BY total_air_system_delay DESC
LIMIT 10;

SELECT 
    day_of_week,
    ROUND(AVG(security_delay), 2) AS avg_security_delay
FROM flights
WHERE security_delay IS NOT NULL AND security_delay > 0
GROUP BY day_of_week
ORDER BY day_of_week;

SELECT 
    ROUND(100.0 * COUNT(*) FILTER (WHERE air_system_delay > 0) / COUNT(*), 2) AS percent_air_system_delayed
FROM flights;




SELECT 
    cancellation_reason,
    COUNT(*) AS total_cancellations
FROM flights
WHERE cancelled = TRUE
GROUP BY cancellation_reason
ORDER BY total_cancellations DESC;

SELECT 
    a.airline_name,
    COUNT(*) AS cancelled_flights
FROM flights f
JOIN airlines a
    ON f.airline = a.iata_code
WHERE f.cancelled = TRUE
GROUP BY a.airline_name
ORDER BY cancelled_flights DESC;

SELECT 
    day_of_week,
    ROUND(100.0 * COUNT(*) FILTER (WHERE cancelled = TRUE) / COUNT(*), 2) AS cancellation_rate
FROM flights
GROUP BY day_of_week
ORDER BY day_of_week;

SELECT 
    ap.airport_name,
    COUNT(*) AS cancelled_departures
FROM flights f
JOIN airports ap
    ON f.origin_airport = ap.iata_code
WHERE f.cancelled = TRUE
GROUP BY ap.airport_name
ORDER BY cancelled_departures DESC
LIMIT 10;



SELECT 
    COUNT(*) AS total_diversions
FROM flights
WHERE diverted = TRUE;

SELECT 
    a.airline_name,
    COUNT(*) AS diverted_flights
FROM flights f
JOIN airlines a
    ON f.airline = a.iata_code
WHERE f.diverted = TRUE
GROUP BY a.airline_name
ORDER BY diverted_flights DESC;

SELECT 
    month,
    COUNT(*) AS diverted_flights
FROM flights
WHERE diverted = TRUE
GROUP BY month
ORDER BY month;

SELECT 
    ap.airport_name,
    COUNT(*) AS diversions
FROM flights f
JOIN airports ap
    ON f.origin_airport = ap.iata_code
WHERE f.diverted = TRUE
GROUP BY ap.airport_name
ORDER BY diversions DESC
LIMIT 10;




SELECT 
    f.origin_airport,
    a.airport_name,
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE f.departure_delay <= 15) AS on_time_departures,
    ROUND(
        COUNT(*) FILTER (WHERE f.departure_delay <= 15) * 100.0 / COUNT(*), 
        2
    ) AS on_time_percentage
FROM 
    flights f
JOIN 
    airports a ON f.origin_airport = a.iata_code
GROUP BY 
    f.origin_airport, a.airport_name
ORDER BY 
    on_time_percentage DESC
LIMIT 10;




SELECT 
    month,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM 
    flights
WHERE 
    cancelled = FALSE
GROUP BY 
    month
ORDER BY 
    month;



SELECT 
    origin_airport,
    destination_airport,
    COUNT(*) AS flight_count
FROM 
    flights
GROUP BY 
    origin_airport, destination_airport
ORDER BY 
    flight_count DESC
LIMIT 10;



SELECT 
    cancellation_reason,
    COUNT(*) AS cancelled_flights
FROM 
    flights
WHERE 
    cancelled = TRUE
GROUP BY 
    cancellation_reason
ORDER BY 
    cancelled_flights DESC;


SELECT 
    f.airline,
    a.airline_name,
    COUNT(*) AS total_cancellations
FROM 
    flights f
JOIN 
    airlines a ON f.airline = a.iata_code
WHERE 
    cancelled = TRUE
GROUP BY 
    f.airline, a.airline_name
ORDER BY 
    total_cancellations DESC;



SELECT 
    day_of_week,
    COUNT(*) AS total_cancellations
FROM 
    flights
WHERE 
    cancelled = TRUE
GROUP BY 
    day_of_week
ORDER BY 
    total_cancellations DESC;



SELECT 
    airline,
    flight_date,
    COUNT(*) AS total_flights
FROM 
    flights
GROUP BY 
    airline, flight_date
ORDER BY 
    airline, flight_date;



SELECT 
    flight_date,
    COUNT(*) AS total_flights
FROM 
    flights
GROUP BY 
    flight_date
ORDER BY 
    total_flights DESC
LIMIT 10;


SELECT 
    cancellation_reason,
    COUNT(*) AS cancelled_flights
FROM 
    flights
WHERE 
    cancelled = TRUE
GROUP BY 
    cancellation_reason
ORDER BY 
    cancelled_flights DESC;


SELECT 
    airline,
    COUNT(*) AS total_flights,
    SUM(CASE WHEN weather_delay > 0 THEN 1 ELSE 0 END) AS weather_delayed_flights,
    ROUND(100.0 * SUM(CASE WHEN weather_delay > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS weather_delay_percent
FROM 
    flights
GROUP BY 
    airline
ORDER BY 
    weather_delay_percent DESC;


SELECT 
    airline,
    COUNT(*) AS total_flights,
    SUM(CASE WHEN air_system_delay > 0 THEN 1 ELSE 0 END) AS air_system_delayed_flights,
    ROUND(100.0 * SUM(CASE WHEN air_system_delay > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS air_system_delay_percent
FROM 
    flights
GROUP BY 
    airline
ORDER BY 
    air_system_delay_percent DESC;



SELECT 
    departure_period,
    COUNT(*) AS total_flights,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM flights), 2) AS percentage
FROM 
    flights
GROUP BY 
    departure_period
ORDER BY 
    percentage DESC;


SELECT 
    cancellation_reason,
    COUNT(*) AS total_cancelled,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM flights WHERE cancelled = TRUE), 2) AS percentage
FROM 
    flights
WHERE 
    cancelled = TRUE
GROUP BY 
    cancellation_reason
ORDER BY 
    total_cancelled DESC;


SELECT 
    SUM(air_system_delay) AS air_system_total,
    SUM(security_delay) AS security_total,
    SUM(airline_delay) AS airline_total,
    SUM(late_aircraft_delay) AS late_aircraft_total,
    SUM(weather_delay) AS weather_total
FROM 
    flights;



SELECT 
    origin_airport,
    COUNT(*) AS total_flights,
    SUM(departure_delay) AS total_departure_delay,
    SUM(arrival_delay) AS total_arrival_delay,
    SUM(departure_delay + arrival_delay) AS total_delay
FROM 
    flights
GROUP BY 
    origin_airport
ORDER BY 
    total_delay DESC
LIMIT 10;


SELECT 
    origin_airport,
    COUNT(*) AS total_flights,
    SUM(departure_delay) AS total_departure_delay,
    SUM(arrival_delay) AS total_arrival_delay,
    SUM(departure_delay + arrival_delay) AS total_delay
FROM 
    flights
GROUP BY 
    origin_airport
HAVING 
    COUNT(*) > 1000  -- filter out rarely used airports
ORDER BY 
    total_delay ASC
LIMIT 10;



SELECT 
    origin_airport,
    destination_airport,
    COUNT(*) AS total_flights
FROM flights
GROUP BY origin_airport, destination_airport
ORDER BY total_flights DESC
LIMIT 10;


SELECT 
    origin_airport,
    destination_airport,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) AS total_flights
FROM flights
GROUP BY origin_airport, destination_airport
HAVING COUNT(*) > 100
ORDER BY avg_arrival_delay ASC
LIMIT 10;


SELECT 
    flight_date,
    airline,
    flight_number,
    origin_airport,
    destination_airport,
    arrival_delay,
    total_delay,
    departure_delay
FROM flights
ORDER BY total_delay DESC
LIMIT 10;


SELECT 
    month,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay
FROM 
    flights
WHERE 
    cancelled = FALSE
GROUP BY 
    month
ORDER BY 
    month;


SELECT 
    origin.airport_name AS origin_airport,
    destination.airport_name AS destination_airport,
    COUNT(*) AS total_flights
FROM 
    flights f
JOIN 
    airports origin ON f.origin_airport = origin.iata_code
JOIN 
    airports destination ON f.destination_airport = destination.iata_code
GROUP BY 
    origin.airport_name, destination.airport_name
ORDER BY 
    total_flights DESC
LIMIT 10;


SELECT 
    origin.airport_name AS origin_airport,
    destination.airport_name AS destination_airport,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM 
    flights f
JOIN 
    airports origin ON f.origin_airport = origin.iata_code
JOIN 
    airports destination ON f.destination_airport = destination.iata_code
WHERE 
    arrival_delay IS NOT NULL AND arrival_delay > 0
GROUP BY 
    origin.airport_name, destination.airport_name
ORDER BY 
    avg_arrival_delay DESC
LIMIT 10;



SELECT 
    origin.airport_name AS origin_airport,
    destination.airport_name AS destination_airport,
    COUNT(*) AS cancellation_count
FROM 
    flights f
JOIN 
    airports origin ON f.origin_airport = origin.iata_code
JOIN 
    airports destination ON f.destination_airport = destination.iata_code
WHERE 
    cancelled = TRUE
GROUP BY 
    origin.airport_name, destination.airport_name
ORDER BY 
    cancellation_count DESC
LIMIT 10;


SELECT 
    day_of_week,
    COUNT(*) AS total_flights
FROM 
    flights
GROUP BY 
    day_of_week
ORDER BY 
    day_of_week;



SELECT 
    month,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM 
    flights
WHERE 
    arrival_delay IS NOT NULL
GROUP BY 
    month
ORDER BY 
    month;


SELECT 
    flight_length,
    COUNT(*) AS total_flights
FROM 
    flights
GROUP BY 
    flight_length
ORDER BY 
    total_flights DESC;


SELECT 
    cancellation_reason,
    COUNT(*) AS total_cancelled
FROM 
    flights
WHERE 
    cancelled = TRUE
GROUP BY 
    cancellation_reason
ORDER BY 
    total_cancelled DESC;


SELECT 
    ROUND(AVG(air_system_delay), 2) AS avg_air_system_delay,
    ROUND(AVG(security_delay), 2) AS avg_security_delay,
    ROUND(AVG(airline_delay), 2) AS avg_airline_delay,
    ROUND(AVG(late_aircraft_delay), 2) AS avg_late_aircraft_delay,
    ROUND(AVG(weather_delay), 2) AS avg_weather_delay
FROM flights
WHERE arrival_delay IS NOT NULL;


SELECT flight_number, airline, origin_airport, destination_airport,
       arrival_delay
FROM flights
ORDER BY arrival_delay DESC
LIMIT 5;


SELECT 
    month,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay
FROM flights
GROUP BY month
ORDER BY month;



SELECT 
    day_of_week,
    COUNT(*) AS cancelled_flights
FROM flights
WHERE cancelled = TRUE
GROUP BY day_of_week
ORDER BY day_of_week;



SELECT 
    f.airline,
    a.airline_name,
    COUNT(*) AS diversions
FROM flights f
JOIN airlines a ON f.airline = a.iata_code
WHERE diverted = TRUE
GROUP BY f.airline, a.airline_name
ORDER BY diversions DESC
LIMIT 5;


CREATE OR REPLACE VIEW flight_summary AS
SELECT 
    airline,
    COUNT(*) AS total_flights,
    SUM(cancelled::INT) AS total_cancelled,
    SUM(diverted::INT) AS total_diverted,
    ROUND(AVG(arrival_delay), 2) AS avg_arrival_delay,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay,
    ROUND(AVG(total_delay), 2) AS avg_total_delay
FROM flights
GROUP BY airline;











