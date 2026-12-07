-- Завдання 1.
CREATE TABLE driver_log (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    driver_id INTEGER,
    action TEXT,
    old_experience INTEGER,
    new_experience INTEGER,
    logged_at TIMESTAMP DEFAULT now()
);

-- Завдання 2.
CREATE OR REPLACE FUNCTION log_experience_change() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO driver_log (driver_id, action, old_experience, new_experience)
        VALUES (NEW.id, 'INSERT', NULL, NEW.experience_years);
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.experience_years IS DISTINCT FROM OLD.experience_years THEN
            INSERT INTO driver_log (driver_id, action, old_experience, new_experience)
            VALUES (NEW.id, 'UPDATE', OLD.experience_years, NEW.experience_years);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_experience
AFTER INSERT OR UPDATE ON drivers
FOR EACH ROW
EXECUTE FUNCTION log_experience_change();

INSERT INTO drivers (last_name, first_name, experience_years, license_category)
VALUES ('Логін', 'Тест', 5, 'B');
UPDATE drivers SET experience_years = 7 WHERE last_name = 'Логін';
SELECT * FROM driver_log ORDER BY id;

-- Завдання 3.
CREATE OR REPLACE FUNCTION check_driver_experience() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.experience_years < 0 OR NEW.experience_years > 60 THEN
        RAISE EXCEPTION 'Стаж водія має бути від 0 до 60 років, отримано % (водій %)', NEW.experience_years, NEW.last_name;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_experience
BEFORE INSERT OR UPDATE ON drivers
FOR EACH ROW
EXECUTE FUNCTION check_driver_experience();

-- Завдання 4.
UPDATE drivers SET experience_years = -3 WHERE last_name = 'Логін';
SELECT id, last_name, experience_years FROM drivers WHERE last_name = 'Логін';

-- Завдання 5.
SELECT COUNT(*) AS log_before FROM driver_log;

UPDATE drivers SET experience_years = 8 WHERE last_name = 'Логін';
UPDATE drivers SET experience_years = 61 WHERE last_name = 'Логін';

SELECT COUNT(*) AS log_after FROM driver_log;
SELECT id, driver_id, action, old_experience, new_experience, logged_at
FROM driver_log
WHERE driver_id = (SELECT id FROM drivers WHERE last_name = 'Логін')
ORDER BY id;
SELECT id, last_name, experience_years FROM drivers WHERE last_name = 'Логін';