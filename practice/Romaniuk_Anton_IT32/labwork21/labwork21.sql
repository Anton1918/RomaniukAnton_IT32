-- Завдання 1.
CREATE OR REPLACE FUNCTION experience_months(p_years INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN p_years * 12;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, last_name, experience_years, experience_months(experience_years) AS months
FROM drivers
ORDER BY id;

-- Завдання 2.
CREATE OR REPLACE FUNCTION experience_level(p_years INTEGER)
RETURNS TEXT AS $$
BEGIN
    IF p_years IS NULL THEN
        RETURN 'невідомо';
    ELSIF p_years < 3 THEN
        RETURN 'початківець';
    ELSIF p_years < 10 THEN
        RETURN 'досвідчений';
    ELSE
        RETURN 'ветеран';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, last_name, experience_years, experience_level(experience_years) AS level
FROM drivers
ORDER BY experience_years, id;

SELECT experience_level(2) AS v2, experience_level(3) AS v3,
       experience_level(9) AS v9, experience_level(10) AS v10,
       experience_level(NULL) AS vnull;

CREATE OR REPLACE FUNCTION drivers_by_category(p_category TEXT)
RETURNS TABLE(id INTEGER, last_name TEXT, first_name TEXT,
              experience_years INTEGER, license_category TEXT) AS $$
BEGIN
    RETURN QUERY
    SELECT d.id, d.last_name, d.first_name, d.experience_years, d.license_category
    FROM drivers d
    WHERE d.license_category = p_category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM drivers_by_category('CE');
SELECT * FROM drivers WHERE license_category = 'CE';

-- Завдання 4.
CREATE OR REPLACE FUNCTION bad_commit()
RETURNS INTEGER AS $$
BEGIN
    UPDATE drivers SET experience_years = experience_years WHERE id = 1;
    COMMIT;
    RETURN 1;
END;
$$ LANGUAGE plpgsql;

SELECT bad_commit();

DROP FUNCTION bad_commit();

-- Завдання 5.
SELECT id, last_name, experience_years
FROM drivers
WHERE experience_level(experience_years) = 'ветеран';

SELECT id, last_name, experience_years
FROM drivers
WHERE CASE WHEN experience_years >= 10 THEN 'ветеран' ELSE 'інший' END = 'ветеран';

-- Завдання 6.
CREATE OR REPLACE FUNCTION driver_stats_by_category()
RETURNS TABLE(license_category TEXT, drivers_count INTEGER, avg_experience REAL) AS $$
BEGIN
    RETURN QUERY
    SELECT d.license_category, COUNT(*), AVG(d.experience_years)
    FROM drivers d
    GROUP BY d.license_category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM driver_stats_by_category();

CREATE OR REPLACE FUNCTION driver_stats_by_category()
RETURNS TABLE(license_category TEXT, drivers_count INTEGER, avg_experience REAL) AS $$
BEGIN
    RETURN QUERY
    SELECT d.license_category, COUNT(*)::INTEGER, AVG(d.experience_years)::REAL
    FROM drivers d
    GROUP BY d.license_category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM driver_stats_by_category() ORDER BY license_category;

CREATE OR REPLACE FUNCTION driver_stats_by_category_big()
RETURNS TABLE(license_category TEXT, drivers_count BIGINT, avg_experience NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT d.license_category, COUNT(*), AVG(d.experience_years)
    FROM drivers d
    GROUP BY d.license_category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM driver_stats_by_category_big() ORDER BY license_category;