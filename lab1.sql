/* =====================================================================
   Лабораторна робота №1
   Створення БД, маніпулювання даними, вибірка даних
   Варіант 11 — ІС «Ресторан»
   СУБД: MySQL 8.0
   ===================================================================== */

DROP DATABASE IF EXISTS restaurant_variant11;
CREATE DATABASE restaurant_variant11
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE restaurant_variant11;


/* ---------------------------------------------------------------------
   1. СТРУКТУРА БД (3 НФ)
   Посаду винесено в окрему таблицю, щоб назва посади не дублювалась
   у кожному рядку працівника (інакше було б порушення 3 НФ).
   --------------------------------------------------------------------- */

CREATE TABLE restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    address       VARCHAR(255) NOT NULL
);

CREATE TABLE job_position (
    position_id INT AUTO_INCREMENT PRIMARY KEY,
    title       VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    position_id INT NOT NULL,
    full_name   VARCHAR(100) NOT NULL,
    FOREIGN KEY (position_id) REFERENCES job_position (position_id)
);

-- Розклад роботи: один працівник не може бути двічі записаний на один день
CREATE TABLE work_schedule (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT  NOT NULL,
    work_date   DATE NOT NULL,
    UNIQUE (employee_id, work_date),
    FOREIGN KEY (employee_id) REFERENCES employee (employee_id)
);

-- За кожним столиком закріплений один офіціант
CREATE TABLE dining_table (
    table_id     INT AUTO_INCREMENT PRIMARY KEY,
    table_number INT NOT NULL UNIQUE,
    waiter_id    INT NOT NULL,
    FOREIGN KEY (waiter_id) REFERENCES employee (employee_id)
);

CREATE TABLE dish_category (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    name          VARCHAR(50) NOT NULL,
    FOREIGN KEY (restaurant_id) REFERENCES restaurant (restaurant_id)
);

CREATE TABLE dish (
    dish_id     INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name        VARCHAR(100) NOT NULL,
    price       DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    FOREIGN KEY (category_id) REFERENCES dish_category (category_id)
);

-- Тип події: індивідуальне замовлення, весілля, корпоратив тощо
CREATE TABLE event_type (
    event_type_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE customer_order (
    order_id      INT AUTO_INCREMENT PRIMARY KEY,
    table_id      INT  NOT NULL,
    waiter_id     INT  NOT NULL,
    event_type_id INT  NOT NULL,
    order_date    DATE NOT NULL,
    FOREIGN KEY (table_id)      REFERENCES dining_table (table_id),
    FOREIGN KEY (waiter_id)     REFERENCES employee (employee_id),
    FOREIGN KEY (event_type_id) REFERENCES event_type (event_type_id)
);

-- Ціну зберігаємо в позиції замовлення: меню може змінитись,
-- а стара вартість у вже виданому замовленні має лишитись незмінною
CREATE TABLE order_item (
    item_id  INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    dish_id  INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price    DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES customer_order (order_id),
    FOREIGN KEY (dish_id)  REFERENCES dish (dish_id)
);

-- Чек: один на замовлення
CREATE TABLE receipt (
    receipt_id       INT AUTO_INCREMENT PRIMARY KEY,
    order_id         INT NOT NULL UNIQUE,
    total            DECIMAL(10, 2) NOT NULL,
    discount_percent TINYINT NOT NULL DEFAULT 0,
    FOREIGN KEY (order_id) REFERENCES customer_order (order_id)
);


/* ---------------------------------------------------------------------
   2. ІМПОРТ ДАНИХ
   --------------------------------------------------------------------- */

INSERT INTO restaurant (name, address) VALUES
    ('Центральний', 'м. Чернівці, вул. Головна, 42');

INSERT INTO job_position (title) VALUES
    ('Офіціант'),
    ('Адміністратор'),
    ('Кухар');

INSERT INTO employee (position_id, full_name) VALUES
    (1, 'Коваленко О.В.'),
    (1, 'Мельник І.П.'),
    (1, 'Шевчук Д.М.'),
    (1, 'Бондаренко С.Л.'),
    (2, 'Ткачук В.А.'),
    (3, 'Лисенко Т.Г.');

/* Офіціанти працюють через день: перша зміна (Коваленко, Шевчук) —
   25, 27, 29 листопада і 1 грудня; друга (Мельник, Бондаренко) —
   26, 28 і 30 листопада. 25.11.2026 — середа. */
INSERT INTO work_schedule (employee_id, work_date) VALUES
    (1, '2026-11-25'), (3, '2026-11-25'),
    (2, '2026-11-26'), (4, '2026-11-26'),
    (1, '2026-11-27'), (3, '2026-11-27'),
    (2, '2026-11-28'), (4, '2026-11-28'),
    (1, '2026-11-29'), (3, '2026-11-29'),
    (2, '2026-11-30'), (4, '2026-11-30'),
    (1, '2026-12-01'), (3, '2026-12-01');

INSERT INTO dining_table (table_number, waiter_id) VALUES
    (1, 1),
    (2, 1),
    (3, 2),
    (4, 2),
    (5, 3),
    (6, 4);

INSERT INTO dish_category (restaurant_id, name) VALUES
    (1, 'Закуски'),
    (1, 'Салати'),
    (1, 'Гарячі страви'),
    (1, 'Гарніри'),
    (1, 'Десерти'),
    (1, 'Бенкетні страви'),
    (1, 'Напої');

INSERT INTO dish (category_id, name, price) VALUES
    (1, 'Сирна тарілка',        140),
    (1, 'Брускета з томатами',   85),
    (2, 'Цезар з куркою',       165),
    (2, 'Грецький салат',       120),
    (3, 'Борщ український',      42),
    (3, 'Котлета по-київськи',  155),
    (3, 'Деруни зі сметаною',    45),
    (4, 'Картопля фрі',          60),
    (4, 'Рис з овочами',         50),
    (5, 'Наполеон',              95),
    (5, 'Тірамісу',             110),
    (6, 'Качка з яблуками',     320),
    (7, 'Лимонад',               45),
    (7, 'Компот',                30);

INSERT INTO event_type (name) VALUES
    ('Індивідуальне замовлення'),
    ('Весілля'),
    ('Корпоратив'),
    ('День народження'),
    ('Ювілей');

INSERT INTO customer_order (table_id, waiter_id, event_type_id, order_date) VALUES
    (1, 1, 1, '2026-11-25'),   -- 1: звичайне замовлення
    (2, 1, 1, '2026-11-25'),   -- 2: звичайне замовлення
    (5, 3, 3, '2026-11-25'),   -- 3: корпоратив
    (3, 2, 2, '2026-11-26'),   -- 4: весілля
    (6, 4, 4, '2026-11-26'),   -- 5: день народження
    (1, 1, 1, '2026-11-27'),   -- 6: звичайне замовлення
    (4, 2, 1, '2026-11-28');   -- 7: звичайне замовлення

INSERT INTO order_item (order_id, dish_id, quantity, price) VALUES
    (1,  3, 3, 165),   -- Цезар з куркою
    (1, 13, 2,  45),   -- Лимонад
    (2,  5, 2,  42),   -- Борщ
    (2,  6, 2, 155),   -- Котлета по-київськи
    (2, 10, 1,  95),   -- Наполеон
    (3,  4, 4, 120),   -- Грецький салат
    (3,  8, 4,  60),   -- Картопля фрі
    (3, 13, 4,  45),   -- Лимонад
    (3, 11, 4, 110),   -- Тірамісу
    (4, 12, 8, 320),   -- Качка з яблуками
    (4,  1, 4, 140),   -- Сирна тарілка
    (4, 10, 6,  95),   -- Наполеон
    (5,  3, 2, 165),   -- Цезар з куркою
    (5,  6, 2, 155),   -- Котлета по-київськи
    (5, 11, 2, 110),   -- Тірамісу
    (6,  5, 1,  42),   -- Борщ
    (6,  7, 1,  45),   -- Деруни
    (6, 14, 2,  30),   -- Компот
    (7,  5, 3,  42);   -- Борщ

-- Чеки формуємо автоматично з позицій замовлення
INSERT INTO receipt (order_id, total)
SELECT order_id, SUM(quantity * price)
FROM order_item
GROUP BY order_id;


/* ---------------------------------------------------------------------
   3. ОНОВЛЕННЯ ТА ВИДАЛЕННЯ ДАНИХ
   --------------------------------------------------------------------- */

-- Подорожчав інгредієнт — піднімаємо ціну салату.
-- У старих замовленнях ціна не зміниться, бо вона збережена в order_item.
UPDATE dish
SET price = 175
WHERE name = 'Цезар з куркою';

-- Бондаренко захворів: прибираємо його зміну на 28.11
DELETE FROM work_schedule
WHERE employee_id = 4
  AND work_date = '2026-11-28';


/* ---------------------------------------------------------------------
   4. ЗАПИТИ ЗГІДНО З ВАРІАНТОМ 11 (п'ять із 11.1, п'ять із 11.2,
      п'ять із 11.3)
   Параметри запитів задаються змінними.
   --------------------------------------------------------------------- */

SET @report_date = '2026-11-25';
SET @day_of_work = '2026-11-26';
SET @table_to_check = 3;

-- ===== Варіант 11.1 =====

-- 1.1.1 Прізвища офіціантів, які обслуговують столики з номерами від 3 до 5
SELECT DISTINCT e.full_name
FROM employee e
JOIN dining_table t ON t.waiter_id = e.employee_id
WHERE t.table_number BETWEEN 3 AND 5;

-- 1.1.2 Кількість страв, виданих на кожен столик
SELECT t.table_number,
       COALESCE(SUM(oi.quantity), 0) AS dishes_served
FROM dining_table t
LEFT JOIN customer_order o ON o.table_id = t.table_id
LEFT JOIN order_item oi    ON oi.order_id = o.order_id
GROUP BY t.table_number
ORDER BY t.table_number;

-- 1.1.3 Загальна сума виконаних замовлень на задану дату
SELECT o.order_date,
       SUM(r.total) AS total_sum
FROM customer_order o
JOIN receipt r ON r.order_id = o.order_id
WHERE o.order_date = @report_date
GROUP BY o.order_date;

-- 1.1.4 Повна інформація про офіціантів, які обслуговуватимуть весілля
SELECT DISTINCT e.employee_id, e.full_name, p.title AS position
FROM employee e
JOIN job_position p   ON p.position_id = e.position_id
JOIN customer_order o ON o.waiter_id = e.employee_id
JOIN event_type ev    ON ev.event_type_id = o.event_type_id
WHERE ev.name = 'Весілля';

-- 1.1.5 Страви, які замовляли більше двох разів за кожним столиком
SELECT t.table_number,
       d.name AS dish,
       SUM(oi.quantity) AS times_ordered
FROM dining_table t
JOIN customer_order o ON o.table_id = t.table_id
JOIN order_item oi    ON oi.order_id = o.order_id
JOIN dish d           ON d.dish_id = oi.dish_id
GROUP BY t.table_number, d.dish_id, d.name
HAVING SUM(oi.quantity) > 2
ORDER BY t.table_number, times_ordered DESC;


-- ===== Варіант 11.2 =====

-- 1.2.1 Прізвища офіціантів, які працюють у середу
SELECT DISTINCT e.full_name
FROM employee e
JOIN job_position p  ON p.position_id = e.position_id
JOIN work_schedule w ON w.employee_id = e.employee_id
WHERE p.title = 'Офіціант'
  AND DAYOFWEEK(w.work_date) = 4;      -- 1 = неділя, 4 = середа

-- 1.2.2 Скільки страв пропонує ресторан у кожній категорії
SELECT c.name AS category,
       COUNT(d.dish_id) AS dishes_count
FROM dish_category c
LEFT JOIN dish d ON d.category_id = c.category_id
GROUP BY c.category_id, c.name;

-- 1.2.3 Офіціанти та повна інформація про столики й страви,
--       які вони подали у визначений день
SELECT e.full_name AS waiter,
       t.table_id, t.table_number,
       d.name AS dish, c.name AS category,
       oi.quantity, oi.price
FROM customer_order o
JOIN employee e       ON e.employee_id = o.waiter_id
JOIN dining_table t   ON t.table_id = o.table_id
JOIN order_item oi    ON oi.order_id = o.order_id
JOIN dish d           ON d.dish_id = oi.dish_id
JOIN dish_category c  ON c.category_id = d.category_id
WHERE o.order_date = @day_of_work
ORDER BY e.full_name, t.table_number;

-- 1.2.4 Максимальна сума замовлення для певного столика
SELECT t.table_number,
       MAX(r.total) AS max_order_sum
FROM dining_table t
JOIN customer_order o ON o.table_id = t.table_id
JOIN receipt r        ON r.order_id = o.order_id
WHERE t.table_number = @table_to_check
GROUP BY t.table_number;

-- 1.2.5 Додаємо замовлення на святкування ювілею на визначену дату.
--       Столик №2 і його офіціант (Коваленко) підставляються автоматично;
--       1 грудня Коваленко працює за розкладом.
INSERT INTO customer_order (table_id, waiter_id, event_type_id, order_date)
SELECT t.table_id, t.waiter_id, ev.event_type_id, '2026-12-01'
FROM dining_table t
CROSS JOIN event_type ev
WHERE t.table_number = 2
  AND ev.name = 'Ювілей';


-- ===== Варіант 11.3 =====

-- 1.3.1 Усі гарячі страви, які коштують не більше 45 грн
SELECT d.dish_id, d.name, d.price
FROM dish d
JOIN dish_category c ON c.category_id = d.category_id
WHERE c.name = 'Гарячі страви'
  AND d.price <= 45;

-- 1.3.2 Назви страв, які замовляли більше двох разів за один день
--       (рахуємо окремо по кожній даті)
SELECT o.order_date,
       d.name AS dish,
       SUM(oi.quantity) AS times_ordered
FROM customer_order o
JOIN order_item oi ON oi.order_id = o.order_id
JOIN dish d        ON d.dish_id = oi.dish_id
GROUP BY o.order_date, d.dish_id, d.name
HAVING SUM(oi.quantity) > 2
ORDER BY o.order_date, times_ordered DESC;

-- 1.3.3 Столики, за якими у визначений день не замовляли жодного десерта
SELECT t.table_number
FROM dining_table t
WHERE NOT EXISTS (
    SELECT 1
    FROM customer_order o
    JOIN order_item oi   ON oi.order_id = o.order_id
    JOIN dish d          ON d.dish_id = oi.dish_id
    JOIN dish_category c ON c.category_id = d.category_id
    WHERE o.table_id = t.table_id
      AND o.order_date = @report_date
      AND c.name = 'Десерти'
);

-- 1.3.4 Рейтинг найпопулярніших страв закладу
SELECT d.name AS dish,
       SUM(oi.quantity) AS total_ordered
FROM dish d
JOIN order_item oi ON oi.dish_id = d.dish_id
GROUP BY d.dish_id, d.name
ORDER BY total_ordered DESC, d.name;

-- 1.3.5 Знижка 15% на чеки від 500 грн і більше.
--       Умова discount_percent = 0 не дає застосувати знижку двічі.
UPDATE receipt
SET total = ROUND(total * 0.85, 2),
    discount_percent = 15
WHERE total >= 500
  AND discount_percent = 0;

SELECT order_id, total, discount_percent FROM receipt ORDER BY order_id;
