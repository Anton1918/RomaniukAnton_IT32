# Завдання 1. Подання-фільтр

```sql
CREATE VIEW experienced_drivers AS
SELECT last_name, first_name, experience_years, license_category
FROM drivers
WHERE experience_years >= 10;
```

`SELECT * FROM experienced_drivers;` повертає 8 водіїв зі стажем від 10 років (Бондаренко, Ткаченко, Пасічник, Соколова, Онищенко, Мороз, Олійник, Кушнір).

Яку задачу розв'язує: зберігає під назвою типовий запит «досвідчені водії», наприклад для підбору водіїв на складні маршрути. Без подання умову `WHERE experience_years >= 10` довелося б переписувати щоразу. Подання саме даних не зберігає, це збережений запит.

# Завдання 2. Подання завжди актуальне

До `INSERT`: `COUNT(*)` подання = 8. Додано водія `Іваненко Петро, 12, CE` (стаж ≥ 10 відповідає умові `WHERE`). Після цього: `COUNT(*)` = **9**. Новий рядок з'явився в поданні без жодної додаткової команди, бо подання виконує свій запит до таблиці щоразу заново.

# Завдання 3. Запис через просте подання

Подання засноване на одній таблиці (`drivers`) без `JOIN` і агрегатів, тому `INSERT` через нього дозволений:

```sql
INSERT INTO experienced_drivers (last_name, first_name, experience_years, license_category)
VALUES ('Ткачук', 'Андрій', 14, 'C');
```

Окремий `SELECT` із `drivers` показує, що рядок потрапив у базову таблицю. Колонка `id`, якої немає в `SELECT` подання, отримала значення, згенероване самою колонкою `GENERATED ALWAYS AS IDENTITY` (тут `id = 23`). Для колонок поза `SELECT` береться значення за замовчуванням (`DEFAULT`), а не значення з умови `WHERE`. Інші колонки таблиці `NOT NULL`, тому вони мають бути в поданні.

# Завдання 4. Матеріалізоване подання і REFRESH

```sql
CREATE MATERIALIZED VIEW experienced_drivers_mat AS
SELECT last_name, first_name, experience_years, license_category
FROM drivers
WHERE experience_years >= 10;
```

Додано водія `Мельник Ігор, 20, CE`.

| Момент | `experienced_drivers` | `experienced_drivers_mat` |
|---|---|---|
| Після `INSERT` | 11 | 10 |
| Після `REFRESH MATERIALIZED VIEW` | 11 | 11 |

Матеріалізоване подання «підхопило» новий рядок лише після `REFRESH MATERIALIZED VIEW experienced_drivers_mat;`. До цього воно показувало знімок даних на момент створення.

# Завдання 5. CREATE OR REPLACE VIEW

```sql
CREATE OR REPLACE VIEW experienced_drivers AS
SELECT last_name, first_name, experience_years, license_category, id
FROM drivers
WHERE experience_years >= 10;
```

Нову колонку `id` додано в **кінець** списку (так вимагає `CREATE OR REPLACE`). `SELECT * FROM experienced_drivers;` показує колонку `id`, `DROP VIEW` не знадобився.

# Завдання 6. Які подання можна змінювати

Подання з `JOIN` фактової таблиці з виміром:

```sql
CREATE VIEW trip_details AS
SELECT t.id AS trip_id, d.last_name, t.trip_date, t.duration_min
FROM trips t JOIN drivers d ON d.id = t.driver_id;
```

Спроба `INSERT` через нього завершується помилкою:

```
ERROR:  cannot insert into view "trip_details"
DETAIL:  Views that do not select from a single table or view are not automatically updatable.
HINT:  To enable inserting into the view, provide an INSTEAD OF INSERT trigger or an unconditional ON INSERT DO INSTEAD rule.
```

Потім до подання з Завдання 1 додано `WITH CHECK OPTION` (через `CREATE OR REPLACE VIEW`) і виконано два `INSERT`:

- `Гнатюк Василь, 11, D` — пройшов, бо стаж 11 відповідає умові `experience_years >= 10`;
- `Мирний Олег, 3, B` — відхилено:

```
ERROR:  new row violates check option for view "experienced_drivers"
DETAIL:  Failing row contains (26, Мирний, Олег, 3, B).
```

Другий рядок не відповідає умові `WHERE`, тож після вставки він би зникнув із подання; `WITH CHECK OPTION` забороняє таку вставку. (Номер `26` у `DETAIL` залежить від лічильника; вставте значення зі свого pgAdmin.)

# Контрольні запитання

1. Подання — це збережений запит, тому окремого місця для даних не потребує: дані беруться з базових таблиць щоразу. Матеріалізоване подання зберігає готовий результат запиту (знімок), для цього потрібне місце.
2. Колонка поза `SELECT` подання не має значення з нього, тому для неї береться значення за замовчуванням (`DEFAULT`, тут identity) або `NULL`; умова `WHERE` значення не задає, вона лише фільтрує рядки при читанні.
3. Матеріалізоване подання з періодичним `REFRESH` доречне для важкого звіту, який не потрібно перераховувати щоразу, наприклад підсумок поїздок водіїв за добу, що оновлюється вночі.
4. Через подання з `JOIN` вставити не можна (помилка `cannot insert into view`, Завдання 6), а через подання з однієї таблиці без агрегатів можна (Завдання 3).
5. `WITH CHECK OPTION` перевіряє кожен новий або змінений рядок на відповідність умові `WHERE` подання. Він захищає від вставки рядка, який одразу «зникне» з подання.