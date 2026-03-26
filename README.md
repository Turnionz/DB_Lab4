# Зайцев Антон ІО-46 Лабороторна Робота №4 з дисципліни Організація Баз Даних
## Аналітичні SQL-запити (OLAP)

---

## Цілі

- Використовувати агрегатні функції, такі як ```COUNT```, ```SUM```, ```AVG```, ```MIN``` та ```MAX```, для обчислення зведеної статистики з ваших даних.
- Написати запити GROUP BY для групування рядків за одним або кількома стовпцями та обчислення агрегатів для кожної групи.
- Використовувати HAVING для фільтрації результатів згрупованих запитів на основі агрегованих умов.
- Виконувати операції ```JOIN``` (принаймні ```INNER JOIN``` та ```LEFT JOIN```), щоб об'єднати дані з кількох таблиць.
- Створювати об'єднані запити на агрегацію для кількох таблиць, які об'єднують таблиці та створюють згрупований, агрегований вивід.
- Інтерпретувати результати ваших запитів та пояснити, що робить кожен з них.

---

## Виконання лабороторної роботи

Всі комманди запитів

```sql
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
```

Результати (в порядку написання запитів):

![Booked seats amount](booked_seats.png)

![Wagons with min amount of free seats](wagons_with_min_free_seats.png)

![Max travel time between stations](max_travel_time_between_stations.png)

![Trip time for route](travel_time_of_route.png)

![Ticket snippet](ticket_snippet.png)

![Right join](right_join_for_seats.png)

![Trips with travel time longer than avg](trips_with_time_longer_than_avg.png)

![Low free seats amount in wagon](wagons_with_low_free_seats.png)
