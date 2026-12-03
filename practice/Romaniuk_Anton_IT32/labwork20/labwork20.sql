-- Завдання 1.
CREATE VIEW experienced_drivers AS
SELECT last_name, first_name, experience_years, license_category
FROM drivers
WHERE experience_years >= 10;

SELECT * FROM experienced_drivers;

-- Завдання 2.
SELECT COUNT(*) FROM experienced_drivers;
INSERT INTO drivers (last_name, first_name, experience_years, license_category)
VALUES ('Іваненко', 'Петро', 12, 'CE');
SELECT COUNT(*) FROM experienced_drivers;

-- Завдання 3.
INSERT INTO experienced_drivers (last_name, first_name, experience_years, license_category)
VALUES ('Ткачук', 'Андрій', 14, 'C');
SELECT id, last_name, first_name, experience_years, license_category
FROM drivers WHERE last_name = 'Ткачук';

-- Завдання 4.
CREATE MATERIALIZED VIEW experienced_drivers_mat AS
SELECT last_name, first_name, experience_years, license_category
FROM drivers
WHERE experience_years >= 10;

INSERT INTO drivers (last_name, first_name, experience_years, license_category)
VALUES ('Мельник', 'Ігор', 20, 'CE');
SELECT COUNT(*) FROM experienced_drivers;
SELECT COUNT(*) FROM experienced_drivers_mat;
REFRESH MATERIALIZED VIEW experienced_drivers_mat;
SELECT COUNT(*) FROM experienced_drivers_mat;

-- Завдання 5.
CREATE OR REPLACE VIEW experienced_drivers AS
SELECT last_name, first_name, experience_years, license_category, id
FROM drivers
WHERE experience_years >= 10;

SELECT * FROM experienced_drivers;

-- Завдання 6.
CREATE VIEW trip_details AS
SELECT t.id AS trip_id, d.last_name, t.trip_date, t.duration_min
FROM trips t
JOIN drivers d ON d.id = t.driver_id;

INSERT INTO trip_details (trip_id, last_name, trip_date, duration_min)
VALUES (100, 'Шевченко', '2026-09-20', 90);

CREATE OR REPLACE VIEW experienced_drivers AS
SELECT last_name, first_name, experience_years, license_category, id
FROM drivers
WHERE experience_years >= 10
WITH CHECK OPTION;

INSERT INTO experienced_drivers (last_name, first_name, experience_years, license_category)
VALUES ('Гнатюк', 'Василь', 11, 'D');
INSERT INTO experienced_drivers (last_name, first_name, experience_years, license_category)
VALUES ('Мирний', 'Олег', 3, 'B');