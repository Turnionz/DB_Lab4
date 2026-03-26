SELECT COUNT(seat_status) AS Booked_seats
FROM Seat
WHERE seat_status = 'Заброньоване';

-- Wagons with minimal amount of free seats
WITH WagonSeatCounts AS (
    SELECT wagon_id, COUNT(seat_status) AS Free_seats
    FROM Seat
    WHERE seat_status = 'Вільне'
    GROUP BY wagon_id
)
SELECT wagon_id, Free_seats
FROM WagonSeatCounts
WHERE Free_seats = (SELECT MIN(Free_seats) FROM WagonSeatCounts);

-- Max time for traveling between stations
SELECT MAX(until_next_station_time) max_travel_between, t.trip_number
FROM Route_Stop rs
JOIN Trip t ON t.route_id = rs.route_id
GROUP BY t.trip_number;

-- Trip time for a route
SELECT SUM(stop_time + until_next_station_time) AS Trip_time, route_id
FROM Route_Stop
GROUP BY route_id;

-- Full proper ticket snippet
SELECT 
	ti.last_name || ' ' || ti.first_name AS "Full name", 
	tr.time_of_depart as "Time of depart",
	std.station_address as "Departing station", 
	sta.station_address as "Arrival station",
	t.train_number as "Train number",
	ti.wagon_number as "Wagon number",
	ti.seat_number as "Seat number"
FROM Ticket ti
JOIN Station sta ON sta.station_number = ti.arrival_station
JOIN Station std ON std.station_number = ti.departing_station
JOIN Trip tr ON tr.trip_number = ti.trip_number
JOIN Train t ON t.train_id = tr.train_id;

-- Right join for seats, if seat is not occupied then still shows but with no client attached aka NULL
SELECT
	ti.last_name || ' ' || ti.first_name AS "Full name", 
	w.wagon_number AS "Wagon number",
	s.seat_number AS "Seat number"
FROM Ticket ti
RIGHT JOIN (Seat s JOIN Wagon w ON w.wagon_id = s.wagon_id)
	ON ti.seat_number = s.seat_number 
	AND ti.wagon_number = w.wagon_number
ORDER BY w.wagon_number, s.seat_number;

-- Trip with longer travel time than average
SELECT 
    trip_number, 
    route_id, 
    (time_of_arrival - time_of_depart) AS trip_duration
FROM Trip
WHERE (time_of_arrival - time_of_depart) > (
    SELECT AVG(time_of_arrival - time_of_depart)
    FROM Trip
)
ORDER BY trip_duration DESC;

-- Low free seats in wagon
SELECT 
	t.train_number,
    w.wagon_number, 
    COUNT(s.seat_id) AS remaining_free_seats
FROM Seat s
JOIN Wagon w ON w.wagon_id = s.wagon_id
JOIN Train t ON t.train_id = w.train_id
WHERE s.seat_status = 'Вільне'
GROUP BY t.train_id, w.wagon_id
HAVING COUNT(s.seat_id) < 5
ORDER BY remaining_free_seats ASC;