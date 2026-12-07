-- Завдання 1.
CREATE OR REPLACE PROCEDURE assign_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_trip_date DATE,
    p_duration_min INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_distance REAL;
    v_experience INTEGER;
    v_trip_id INTEGER;
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL OR p_trip_date IS NULL THEN
        RAISE EXCEPTION 'Водій, маршрут і дата обов''язкові, отримано водій=%, маршрут=%, дата=%', p_driver_id, p_route_id, p_trip_date;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість рейсу має бути додатною, отримано %', p_duration_min;
    END IF;

    SELECT distance_km INTO v_distance FROM routes WHERE id = p_route_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Маршруту з id=% не існує', p_route_id;
    END IF;

    IF v_distance > 300 THEN
        SELECT experience_years INTO v_experience FROM drivers WHERE id = p_driver_id FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Водія з id=% не існує', p_driver_id;
        END IF;
        IF v_experience < 2 THEN
            RAISE EXCEPTION 'Водій id=% має стаж % р., на маршрут % км потрібен стаж від 2 років', p_driver_id, v_experience, v_distance;
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM trips WHERE driver_id = p_driver_id AND trip_date = p_trip_date) THEN
        RAISE EXCEPTION 'У водія id=% уже є рейс на %', p_driver_id, p_trip_date;
    END IF;

    INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
    VALUES (p_driver_id, p_route_id, p_trip_date, p_duration_min)
    RETURNING id INTO v_trip_id;

    RAISE NOTICE 'Рейс % призначено: водій id=%, маршрут id=% (% км), дата %', v_trip_id, p_driver_id, p_route_id, v_distance, p_trip_date;
END;
$$;

SELECT COUNT(*) AS trips_count FROM trips;
CALL assign_trip(4, 2, '2026-12-01', 320);
SELECT COUNT(*) AS trips_count FROM trips;

CALL assign_trip(21, 2, '2026-12-01', 320);
SELECT COUNT(*) AS trips_count FROM trips;

CALL assign_trip(1, 3, '2026-09-01', 100);
SELECT COUNT(*) AS trips_count FROM trips;

CALL assign_trip(1, 99, '2026-12-02', 100);
SELECT COUNT(*) AS trips_count FROM trips;

-- Завдання 2.
CALL assign_trip(999, 3, '2026-12-02', 90);

CREATE OR REPLACE PROCEDURE assign_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_trip_date DATE,
    p_duration_min INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_distance REAL;
    v_experience INTEGER;
    v_trip_id INTEGER;
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL OR p_trip_date IS NULL THEN
        RAISE EXCEPTION 'Водій, маршрут і дата обов''язкові, отримано водій=%, маршрут=%, дата=%', p_driver_id, p_route_id, p_trip_date;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість рейсу має бути додатною, отримано %', p_duration_min;
    END IF;

    SELECT distance_km INTO v_distance FROM routes WHERE id = p_route_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Маршруту з id=% не існує', p_route_id;
    END IF;

    IF v_distance > 300 THEN
        SELECT experience_years INTO v_experience FROM drivers WHERE id = p_driver_id FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Водія з id=% не існує', p_driver_id;
        END IF;
        IF v_experience < 2 THEN
            RAISE EXCEPTION 'Водій id=% має стаж % р., на маршрут % км потрібен стаж від 2 років', p_driver_id, v_experience, v_distance;
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM trips WHERE driver_id = p_driver_id AND trip_date = p_trip_date) THEN
        RAISE EXCEPTION 'У водія id=% уже є рейс на %', p_driver_id, p_trip_date;
    END IF;

    BEGIN
        INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
        VALUES (p_driver_id, p_route_id, p_trip_date, p_duration_min)
        RETURNING id INTO v_trip_id;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Водія з id=% не існує, рейс не призначено', p_driver_id;
    END;

    RAISE NOTICE 'Рейс % призначено: водій id=%, маршрут id=% (% км), дата %', v_trip_id, p_driver_id, p_route_id, v_distance, p_trip_date;
END;
$$;

CALL assign_trip(999, 3, '2026-12-02', 90);
SELECT COUNT(*) AS trips_count FROM trips;

-- Завдання 3.
CREATE OR REPLACE PROCEDURE raise_experience_batch(p_step INTEGER, p_limit INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, experience_years FROM drivers ORDER BY id LOOP
        v_new := r.experience_years + p_step;
        IF v_new > p_limit THEN
            RAISE EXCEPTION 'Стаж водія id=% після збільшення (%) перевищує межу %', r.id, v_new, p_limit;
        END IF;
        UPDATE drivers SET experience_years = v_new WHERE id = r.id;
        COMMIT;
    END LOOP;
    RAISE NOTICE 'Стаж збільшено на % для всіх водіїв', p_step;
END;
$$;

SELECT id, experience_years FROM drivers WHERE id <= 8 ORDER BY id;
CALL raise_experience_batch(1, 14);
SELECT id, experience_years FROM drivers WHERE id <= 8 ORDER BY id;

-- Завдання 4(а).
UPDATE drivers SET experience_years = experience_years - 1 WHERE id BETWEEN 1 AND 7;
BEGIN;
CALL raise_experience_batch(1, 14);
ROLLBACK;
SELECT id, experience_years FROM drivers WHERE id <= 8 ORDER BY id;

-- Завдання 4(б).
CREATE OR REPLACE PROCEDURE assign_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_trip_date DATE,
    p_duration_min INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_distance REAL;
    v_experience INTEGER;
    v_trip_id INTEGER;
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL OR p_trip_date IS NULL THEN
        RAISE EXCEPTION 'Водій, маршрут і дата обов''язкові, отримано водій=%, маршрут=%, дата=%', p_driver_id, p_route_id, p_trip_date;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість рейсу має бути додатною, отримано %', p_duration_min;
    END IF;

    SELECT distance_km INTO v_distance FROM routes WHERE id = p_route_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Маршруту з id=% не існує', p_route_id;
    END IF;

    IF v_distance > 300 THEN
        SELECT experience_years INTO v_experience FROM drivers WHERE id = p_driver_id FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Водія з id=% не існує', p_driver_id;
        END IF;
        IF v_experience < 2 THEN
            RAISE EXCEPTION 'Водій id=% має стаж % р., на маршрут % км потрібен стаж від 2 років', p_driver_id, v_experience, v_distance;
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM trips WHERE driver_id = p_driver_id AND trip_date = p_trip_date) THEN
        RAISE EXCEPTION 'У водія id=% уже є рейс на %', p_driver_id, p_trip_date;
    END IF;

    BEGIN
        INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
        VALUES (p_driver_id, p_route_id, p_trip_date, p_duration_min)
        RETURNING id INTO v_trip_id;
        COMMIT;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Водія з id=% не існує, рейс не призначено', p_driver_id;
    END;

    RAISE NOTICE 'Рейс % призначено: водій id=%, маршрут id=% (% км), дата %', v_trip_id, p_driver_id, p_route_id, v_distance, p_trip_date;
END;
$$;

CALL assign_trip(5, 3, '2026-12-03', 100);
SELECT COUNT(*) FROM trips WHERE driver_id = 5 AND trip_date = '2026-12-03';

CREATE OR REPLACE PROCEDURE assign_trip(
    p_driver_id INTEGER,
    p_route_id INTEGER,
    p_trip_date DATE,
    p_duration_min INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_distance REAL;
    v_experience INTEGER;
    v_trip_id INTEGER;
BEGIN
    IF p_driver_id IS NULL OR p_route_id IS NULL OR p_trip_date IS NULL THEN
        RAISE EXCEPTION 'Водій, маршрут і дата обов''язкові, отримано водій=%, маршрут=%, дата=%', p_driver_id, p_route_id, p_trip_date;
    END IF;
    IF p_duration_min IS NULL OR p_duration_min <= 0 THEN
        RAISE EXCEPTION 'Тривалість рейсу має бути додатною, отримано %', p_duration_min;
    END IF;

    SELECT distance_km INTO v_distance FROM routes WHERE id = p_route_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Маршруту з id=% не існує', p_route_id;
    END IF;

    IF v_distance > 300 THEN
        SELECT experience_years INTO v_experience FROM drivers WHERE id = p_driver_id FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Водія з id=% не існує', p_driver_id;
        END IF;
        IF v_experience < 2 THEN
            RAISE EXCEPTION 'Водій id=% має стаж % р., на маршрут % км потрібен стаж від 2 років', p_driver_id, v_experience, v_distance;
        END IF;
    END IF;

    IF EXISTS (SELECT 1 FROM trips WHERE driver_id = p_driver_id AND trip_date = p_trip_date) THEN
        RAISE EXCEPTION 'У водія id=% уже є рейс на %', p_driver_id, p_trip_date;
    END IF;

    BEGIN
        INSERT INTO trips (driver_id, route_id, trip_date, duration_min)
        VALUES (p_driver_id, p_route_id, p_trip_date, p_duration_min)
        RETURNING id INTO v_trip_id;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Водія з id=% не існує, рейс не призначено', p_driver_id;
    END;

    RAISE NOTICE 'Рейс % призначено: водій id=%, маршрут id=% (% км), дата %', v_trip_id, p_driver_id, p_route_id, v_distance, p_trip_date;
END;
$$;

CALL assign_trip(5, 3, '2026-12-03', 100);

-- Завдання 5
CREATE OR REPLACE PROCEDURE raise_experience_batch(p_step INTEGER, p_limit INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, experience_years FROM drivers ORDER BY id LOOP
        v_new := r.experience_years + p_step;
        IF v_new > p_limit THEN
            RAISE EXCEPTION 'Стаж водія id=% після збільшення (%) перевищує межу %', r.id, v_new, p_limit;
        END IF;
        UPDATE drivers SET experience_years = v_new WHERE id = r.id;
    END LOOP;
    RAISE NOTICE 'Стаж збільшено на % для всіх водіїв', p_step;
END;
$$;

SELECT id, experience_years FROM drivers WHERE id <= 8 ORDER BY id;
CALL raise_experience_batch(1, 14);
SELECT id, experience_years FROM drivers WHERE id <= 8 ORDER BY id;