-- Завдання 1.
CREATE OR REPLACE PROCEDURE record_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_duration_min INTEGER,
    p_new_experience INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
    VALUES (p_driver_id, p_route_id, CURRENT_DATE, p_duration_min);

    UPDATE drivers
    SET experience_years = p_new_experience
    WHERE id = p_driver_id;
END;
$$;

SELECT id, last_name, experience_years FROM drivers WHERE id = 1;
SELECT COUNT(*) AS trips_count, MAX(id) AS max_trip_id FROM trips;

CALL record_trip(1, 2, 310, 9);

SELECT id, last_name, experience_years FROM drivers WHERE id = 1;   -- стаж 8 -> 9
SELECT COUNT(*) AS trips_count, MAX(id) AS max_trip_id FROM trips;  -- +1 поїздка
SELECT * FROM trips WHERE id = (SELECT MAX(id) FROM trips);

-- Завдання 2.
SELECT record_trip(1, 2, 310, 9);

CALL record_trip(1, 2, 310);

-- Завдання 3.
CREATE OR REPLACE PROCEDURE record_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_duration_min INTEGER,
    p_new_experience INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL THEN
        RAISE EXCEPTION 'Водій і маршрут обов''язкові, отримано водій=%, маршрут=%', p_driver_id, p_route_id;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість поїздки має бути додатною, отримано %', p_duration_min;
    END IF;
    IF p_new_experience IS NULL OR p_new_experience < 0 OR p_new_experience > 60 THEN
        RAISE EXCEPTION 'Стаж має бути від 0 до 60 років, отримано %', p_new_experience;
    END IF;

    INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
    VALUES (p_driver_id, p_route_id, CURRENT_DATE, p_duration_min);

    UPDATE drivers
    SET experience_years = p_new_experience
    WHERE id = p_driver_id;
END;
$$;

CALL record_trip(3, 1, 160, 13);
SELECT id, last_name, experience_years FROM drivers WHERE id = 3;
SELECT COUNT(*), MAX(id) FROM trips;

SELECT COUNT(*), MAX(id) FROM trips;
SELECT id, experience_years FROM drivers WHERE id = 3;
CALL record_trip(3, 1, -5, 14);
SELECT COUNT(*), MAX(id) FROM trips;
SELECT id, experience_years FROM drivers WHERE id = 3;

-- Завдання 4.
CREATE OR REPLACE PROCEDURE record_trip_ret(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_duration_min INTEGER,
    p_new_experience INTEGER,
    OUT p_new_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL THEN
        RAISE EXCEPTION 'Водій і маршрут обов''язкові, отримано водій=%, маршрут=%', p_driver_id, p_route_id;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість поїздки має бути додатною, отримано %', p_duration_min;
    END IF;
    IF p_new_experience IS NULL OR p_new_experience < 0 OR p_new_experience > 60 THEN
        RAISE EXCEPTION 'Стаж має бути від 0 до 60 років, отримано %', p_new_experience;
    END IF;

    INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
    VALUES (p_driver_id, p_route_id, CURRENT_DATE, p_duration_min)
    RETURNING id INTO p_new_id;

    UPDATE drivers
    SET experience_years = p_new_experience
    WHERE id = p_driver_id;
END;
$$;

CALL record_trip_ret(2, 5, 80, 6, NULL);
SELECT MAX(id) FROM trips;