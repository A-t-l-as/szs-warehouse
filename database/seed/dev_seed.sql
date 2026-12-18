-- =====================================================================
--  TEST DATA (development only!)
--
--  This file is NOT a Flyway migration and does not live in
--  database/migration, so it never runs on its own. Run it by hand
--  with the script (from any folder in the project):
--
--    sudo ./build/scripts/dev/seed-db.sh
--
--  or directly, from the build/docker folder, while the containers run:
--
--    sudo docker compose exec -T db psql -U dev -d dev_db -v ON_ERROR_STOP=1 < ../../database/seed/dev_seed.sql
--
--  WARNING: the file first EMPTIES all application tables (TRUNCATE),
--  so it can be run many times and always gives the same data.
--  The flyway_schema_history table is not touched.
--
--  Test accounts (password for all of them: Password123!).
--  E-mails are stored in UPPER CASE, because AuthController calls
--  toUpperCase() on register and login. When logging in you can
--  type them in any case (e.g. lower case):
--    admin@szs.example.com              - Administrator
--    anna.manager@szs.example.com       - Manager
--    piotr.storekeeper@szs.example.com  - Storekeeper
--    ewa.storekeeper@szs.example.com    - Storekeeper
--    marek.mechanic@szs.example.com     - Mechanic
--    tomasz.mechanic@szs.example.com    - Mechanic
--
--  IDs are set by hand (OVERRIDING SYSTEM VALUE) so the data is
--  predictable - e.g. supplier 1 is always "Kowalski Auto Parts".
--  At the end of the file the ID counters are moved past the last row,
--  so later INSERTs from the application don't hit numbers already used.
-- =====================================================================

BEGIN;

TRUNCATE TABLE
  tokens,
  stocktake_items, stocktakes,
  purchase_order_items, purchase_orders,
  part_issue_items, part_issues,
  parts, suppliers,
  employees, departments
RESTART IDENTITY CASCADE;


-- ---------------------------------------------------------------------
--  DEPARTMENTS
-- ---------------------------------------------------------------------
INSERT INTO departments (department_id, name, description) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Warehouse',          'Receiving and issuing parts, stocktakes'),
  (2, 'Mechanical service', 'Vehicle repairs and inspections'),
  (3, 'Administration',     'System and staff management');


-- ---------------------------------------------------------------------
--  EMPLOYEES
--  role:   1=Storekeeper, 2=Mechanic, 3=Manager, 4=Administrator
--  status: 1=New, 2=Active, 3=Suspended, 4=Terminated
--  password_hash / password_salt = Argon2id of "Password123!" with the
--  same parameters as AuthService (t=2, m=65536 KB, p=1, 189 bytes).
--  If AuthService parameters change, these hashes must be regenerated.
-- ---------------------------------------------------------------------
INSERT INTO employees (
  employee_id, first_name, last_name, pesel, birth_date, address, phone, email,
  password_hash, password_salt, role, bank_account_number, department_id, job_title,
  hire_date, employment_fraction, termination_date, status
) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Adam', 'Nowak', '85031412347', '1985-03-14',
   '12 Polna St, 00-001 Warsaw', '+48 600 100 001', 'ADMIN@SZS.EXAMPLE.COM',
   'UOoGBEbEZn46Kx7N1KBpz/9DuQUy0NMTlMz/yjo+XD7bOKwEif9PVA3iq+SWqQtHloNbTovI4FUqFi6D/FiCWzJ9X0SnafvaPQlLuALwlw3j43DmJr+QfMM+qwozGk7s5SDNS/XljGA1vustBUXl63sgM4ZOh53hUET7iPvM1GmWVm70h6T2DggedGvE1Q8mUFq/c6DgtvMxWzVXnH1aFJGeQF8D4R8lXP/MK71C47f4HrKHbARiSf6pIxMW',
   '\x680cc533acad0238d8095bc8d8d7a9a2',
   4, 'PL61109010140000071219812874', 3, 'System administrator',
   '2020-01-02', 1.00, NULL, 2),

  (2, 'Anna', 'Wisniewska', '79110256784', '1979-11-02',
   '5/3 Lipowa St, 00-002 Warsaw', '+48 600 100 002', 'ANNA.MANAGER@SZS.EXAMPLE.COM',
   'izmzkbQMjILgY9wWtD2HuNkdJOy9hndVhoKt2mR8NTY9CsYERfGn8hoKcwejc6hX1NZ6knJCdxKZxzKeJHHhmb3QQdsF7s8oVWO8Pv/p3cGOoHYB+8fWJrulXB+IYAGViebjE72HCC+A5E7YNb7LS01Ik5Y8Eiqkuu2CL/GDgIsDCUfCprkEjNXbjXvQh2Y+xtXzOy6XRbtJdnsSQeOe1YCD4dz3kHKD7+JZwgX2owwL9rsONMAOt1sDZaMt',
   '\x731644c42f07bec281e2780696499833',
   3, 'PL27114020040000300201355387', 1, 'Warehouse manager',
   '2018-05-15', 1.00, NULL, 2),

  (3, 'Piotr', 'Zielinski', '92062143216', '1992-06-21',
   '8 Klonowa St, 00-003 Warsaw', '+48 600 100 003', 'PIOTR.STOREKEEPER@SZS.EXAMPLE.COM',
   'DVHYQl7cbirJWjsI5tSzXjRs8QnxXgR8wBPC0r2wNB6b6rxNZNh8IByf/xyDJ2zuhbCqAP3wqjHR/5+iLcbiRaV0YAaU+xMaOyxAfxdqJVTLk4taZnhLHEGyaqxBnzWDMeQM77I7d7e+pycE9Ut87Sd9g9XThQwmafjnBlnEp3fJtGGkLDdi/IhFXGJsJPYC0qz7b4Vyk2YdMEC/afOHL3ppCfCBVll608JuiQr4ainqk4dlkOMMwyG7mYHG',
   '\x9dd609a965747dbe435dc021303afc11',
   1, NULL, 1, 'Storekeeper',
   '2021-09-01', 1.00, NULL, 2),

  (4, 'Ewa', 'Kaminska', '01210924687', '2001-01-09',
   '21 Brzozowa St, 00-004 Warsaw', '+48 600 100 004', 'EWA.STOREKEEPER@SZS.EXAMPLE.COM',
   's9f9sTFsJpWEE/JegdqvZb24pXNHOoTctR5LoiMtOCwON6NDkeI2h42EwLBo0bc65jkPUXsETCh0Rbmu0ydtVdi0YFzb4U8AxkSTSmdPzhoZN6fGP+sen1aMUGjJ50O3wGuSSI8mLj6nuZ7LYAPf303a15k2M96sh3Oh+coPFQKHw3RUTM34GJFslyRF3qleWyOmINUlTBuLAPsZ457T1AtVXzmA7HdPgroxE9PnUc9Z10/uSnZHa36Xacfs',
   '\x5f21fe6b5ff73a7973a3a1c5e6468571',
   1, NULL, 1, 'Storekeeper',
   '2024-03-01', 0.50, NULL, 2),

  (5, 'Marek', 'Lewandowski', '88083013573', '1988-08-30',
   '3 Debowa St, 00-005 Warsaw', '+48 600 100 005', 'MAREK.MECHANIC@SZS.EXAMPLE.COM',
   '87Yxie2cJFgS/vlquwezodtRcooMdHOF3teGeGr2cYeRXAmj5gAQ12vXdTYCy+DZs9QeDVRR3gZXsksrkOfaUDXmkVJokA3EvX1/43/Po4eDPH6fCwxu94vmCemqfkpMjHkMdjKu8ZTQ0wk4D9BxZv9ZI3HZVBoHc+NOFEBFxDGL5MGEAZnBNGQ80w2YSqTKbmhpgm5I7AyiB0uuhwYQoXNrXaPEZrj3sXPOXaHb5BwwtBRJtGq+KgnlU5w1',
   '\x05be36e8555c03160d31e9d58abd42fd',
   2, NULL, 2, 'Car mechanic',
   '2019-02-11', 1.00, NULL, 2),

  (6, 'Tomasz', 'Wojcik', '95041797538', '1995-04-17',
   '14 Sosnowa St, 00-006 Warsaw', '+48 600 100 006', 'TOMASZ.MECHANIC@SZS.EXAMPLE.COM',
   'xXOCsorNzc0q1EruTcTdhdRwadH0BreVY7Cc9l9eCUqzehaCfqiT3cO8EhPMQpW/nruxsl1wvKyqr4GBXSbYfq6hqPZRX5MSBNh7C9kGElvTpj6Qr+TAlIyyDMcZ7REiM1B5/TfgNhr08g7S/rW1Wcfyz9R0lFQ1u5rsPQGK6GWcYKmY284+J+56f54pCccCkvVaOOCFUWE5JtU5boUnQbar2uDvnhRirYZwQ8/4S8pAg8eADfATtoQ4Vdhp',
   '\xea73e2b276527a23ebe3529b62e924d0',
   2, NULL, 2, 'Car mechanic',
   '2022-07-04', 1.00, NULL, 2);


-- ---------------------------------------------------------------------
--  SUPPLIERS  (tax IDs have a valid check digit but are made up)
-- ---------------------------------------------------------------------
INSERT INTO suppliers (supplier_id, name, tax_id, address, phone, email) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Kowalski Auto Parts Ltd.',   '5261048379', '10 Przemyslowa St, 02-001 Warsaw',   '+48 22 111 22 33', 'orders@kowalski.example.com'),
  (2, 'Polmot Automotive Wholesale', '7792135600', '4 Fabryczna St, 60-001 Poznan',      '+48 61 222 33 44', 'office@polmot.example.com'),
  (3, 'Lubrix Oils and Greases',    '1180034170', '120 Krakowska Ave, 02-180 Warsaw',   '+48 22 333 44 55', 'sales@lubrix.example.com'),
  (4, 'Elektro-Car Wholesale',      '9510823461', '7 Okrezna St, 31-001 Krakow',        '+48 12 444 55 66', 'contact@elektrocar.example.com'),
  (5, 'Gumex Tyres and Wheels',     '6345021983', NULL,                                 NULL,               NULL);


-- ---------------------------------------------------------------------
--  PARTS
--  status: 1=Available, 2=Issued, 3=Needs restocking, 4=Archived
--  Parts 4, 9 and 12 are below the minimum level (status 3)
--  - useful for testing "needs reordering" alerts.
-- ---------------------------------------------------------------------
INSERT INTO parts (
  part_id, catalog_number, name, category, manufacturer, location,
  current_quantity, unit, minimum_level, purchase_price, sale_price,
  supplier_id, status
) OVERRIDING SYSTEM VALUE VALUES
  ( 1, 'OC 90',        'Oil filter',                         'Filters',             'Knecht',    'A-01-1', 24.00, 'pcs',  10.00,  18.50,  29.99, 1, 1),
  ( 2, 'LX 1780/3',    'Air filter',                         'Filters',             'Mahle',     'A-01-2', 15.00, 'pcs',   8.00,  32.00,  49.99, 1, 1),
  ( 3, 'CUK 2939',     'Cabin filter with activated carbon', 'Filters',             'Mann',      'A-01-3', 12.00, 'pcs',   6.00,  41.00,  64.99, 2, 1),
  ( 4, 'PE 816/3',     'Fuel filter',                        'Filters',             'Knecht',    'A-01-4',  3.00, 'pcs',   6.00,  55.00,  84.99, 1, 3),
  ( 5, '0 986 494 524','Front brake pads (set)',             'Brakes',              'Bosch',     'B-02-1',  8.00, 'set',   4.00, 119.00, 179.00, 2, 1),
  ( 6, '09.A425.11',   'Front brake disc',                   'Brakes',              'Brembo',    'B-02-2', 10.00, 'pcs',   4.00, 145.00, 219.00, 2, 1),
  ( 7, 'DOT4-1L',      'Brake fluid DOT 4',                  'Oils and fluids',     'ATE',       'C-03-1', 18.00, 'l',    10.00,  24.00,  39.99, 3, 1),
  ( 8, '5W30-C3-5L',   'Engine oil 5W-30 C3 (5 l)',          'Oils and fluids',     'Castrol',   'C-03-2', 14.00, 'pcs',   6.00, 139.00, 199.00, 3, 1),
  ( 9, 'G12-1L',       'Coolant G12++ concentrate',          'Oils and fluids',     'Febi',      'C-03-3',  2.50, 'l',     8.00,  21.00,  34.99, 3, 3),
  (10, 'FR7DC+',       'Spark plug',                         'Electrical',          'Bosch',     'D-04-1', 40.00, 'pcs',  16.00,  14.00,  24.99, 4, 1),
  (11, 'S4 005',       'Battery 60Ah 540A',                  'Electrical',          'Varta',     'D-04-2',  5.00, 'pcs',   2.00, 349.00, 469.00, 4, 1),
  (12, 'H7-12V-55W',   'H7 bulb 12V 55W',                    'Electrical',          'Osram',     'D-04-3',  4.00, 'pcs',  10.00,  12.50,  21.99, 4, 3),
  (13, '313 504',      'Front shock absorber',               'Suspension',          'Sachs',     'E-05-1',  6.00, 'pcs',   2.00, 210.00, 299.00, 2, 1),
  (14, 'TC 1234',      'Front left control arm',             'Suspension',          'Lemforder', 'E-05-2',  3.00, 'pcs',   1.00, 185.00, 259.00, 2, 1),
  (15, 'KABEL-1.5',    'Electrical wire 1.5 mm2',            'Consumables',         'Bitner',    'F-06-1', 85.50, 'm',    20.00,   1.20,   2.50, 4, 1),
  (16, 'OPASKI-200',   'Cable ties 200 mm (100 pcs)',        'Consumables',         'Hellermann','F-06-2',  9.00, 'pack',  3.00,  11.00,  17.99, 4, 1),
  (17, 'OC 205',       'Oil filter (discontinued model)',    'Filters',             'Knecht',    NULL,      0.00, 'pcs',   0.00,  16.00,  25.99, 1, 4);


-- ---------------------------------------------------------------------
--  PART ISSUES
--  issue_type: 1=For a service order (requires service_order_id), 2=For the shop
--  status:     1=Requested/being picked, 2=Partially issued, 3=Issued, 4=Cancelled
--  With status 2 and 3 both storekeeper and recipient must be set.
-- ---------------------------------------------------------------------
INSERT INTO part_issues (
  issue_id, service_order_id, recipient_employee_id, storekeeper_id,
  issued_at, issue_type, status, notes
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1001, 5, 3, '2026-12-01 09:15', 1, 3, 'Periodic inspection - VW Golf, WX 12345'),
  (2, 1002, 6, 4, '2026-12-03 13:40', 1, 3, 'Brake pads and discs replacement - Skoda Octavia'),
  (3, NULL, 2, 3, '2026-12-08 11:05', 2, 3, 'Shop sale - retail customer'),
  (4, 1005, 5, 3, '2026-12-11 08:30', 1, 2, 'Some items are waiting for delivery'),
  (5, 1007, NULL, NULL, '2026-12-14 15:20', 1, 1, 'Being picked'),
  (6, 1004, 6, 4, '2026-12-05 10:00', 1, 4, 'Cancelled - customer withdrew from the repair');

INSERT INTO part_issue_items (issue_item_id, issue_id, part_id, quantity) OVERRIDING SYSTEM VALUE VALUES
  ( 1, 1,  1, 1.00),
  ( 2, 1,  2, 1.00),
  ( 3, 1,  3, 1.00),
  ( 4, 1,  8, 1.00),
  ( 5, 2,  5, 1.00),
  ( 6, 2,  6, 2.00),
  ( 7, 2,  7, 1.00),
  ( 8, 3, 12, 2.00),
  ( 9, 3, 16, 1.00),
  (10, 4, 13, 2.00),
  (11, 4,  9, 1.50),
  (12, 5, 10, 4.00),
  (13, 5, 11, 1.00),
  (14, 6, 14, 1.00);


-- ---------------------------------------------------------------------
--  PURCHASE ORDERS
--  status: 1=Submitted, 2=Approved, 3=Partially received,
--          4=Completed, 5=Rejected/cancelled
--  item priority: 1=Low, 2=Normal, 3=Urgent
-- ---------------------------------------------------------------------
INSERT INTO purchase_orders (
  order_id, supplier_id, employee_id, requested_at, expected_delivery_date, status
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1, 2, '2026-11-20 10:00', '2026-11-27', 4),
  (2, 3, 3, '2026-12-09 12:30', '2026-12-16', 2),
  (3, 4, 3, '2026-12-12 09:00', '2026-12-19', 1),
  (4, 2, 2, '2026-12-02 14:00', '2026-12-10', 3),
  (5, 5, 4, '2026-11-25 08:45', NULL,         5);

INSERT INTO purchase_order_items (order_item_id, order_id, part_id, quantity, priority) OVERRIDING SYSTEM VALUE VALUES
  ( 1, 1,  1, 20.00, 2),
  ( 2, 1,  2, 10.00, 2),
  ( 3, 2,  9, 10.00, 3),
  ( 4, 2,  7, 10.00, 2),
  ( 5, 3, 12, 20.00, 3),
  ( 6, 3, 10, 16.00, 1),
  ( 7, 4,  5,  6.00, 2),
  ( 8, 4, 13,  4.00, 2),
  ( 9, 5, 11,  2.00, 1);


-- ---------------------------------------------------------------------
--  STOCKTAKES
--  scope:  1=Full, 2=Partial
--  status: 1=Draft, 2=Approved (requires approver_id)
--  difference MUST equal counted_quantity - system_quantity (CHECK).
-- ---------------------------------------------------------------------
INSERT INTO stocktakes (stocktake_id, stocktake_date, scope, approver_id, status) OVERRIDING SYSTEM VALUE VALUES
  (1, '2026-11-30', 1, 2,    2),
  (2, '2026-12-14', 2, NULL, 1);

INSERT INTO stocktake_items (
  stocktake_item_id, stocktake_id, part_id,
  system_quantity, counted_quantity, difference, explanation
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1,  1, 25.00, 25.00,  0.00, NULL),
  (2, 1,  5,  9.00,  9.00,  0.00, NULL),
  (3, 1, 10, 42.00, 40.00, -2.00, 'Two spark plugs damaged while unpacking'),
  (4, 1, 15, 90.00, 85.50, -4.50, 'Unrecorded workshop usage'),
  (5, 1, 16,  9.00, 10.00,  1.00, 'Pack found on another shelf'),
  (6, 2,  7, 18.00, 18.00,  0.00, NULL),
  (7, 2,  8, 14.00, 13.00, -1.00, NULL);


-- ---------------------------------------------------------------------
--  Move the ID counters past the last inserted row.
--  Without this, the first INSERT from the application would get id = 1
--  and fail on a duplicate primary key.
-- ---------------------------------------------------------------------
SELECT setval(pg_get_serial_sequence('departments',          'department_id'),     (SELECT max(department_id)     FROM departments));
SELECT setval(pg_get_serial_sequence('employees',            'employee_id'),       (SELECT max(employee_id)       FROM employees));
SELECT setval(pg_get_serial_sequence('suppliers',            'supplier_id'),       (SELECT max(supplier_id)       FROM suppliers));
SELECT setval(pg_get_serial_sequence('parts',                'part_id'),           (SELECT max(part_id)           FROM parts));
SELECT setval(pg_get_serial_sequence('part_issues',          'issue_id'),          (SELECT max(issue_id)          FROM part_issues));
SELECT setval(pg_get_serial_sequence('part_issue_items',     'issue_item_id'),     (SELECT max(issue_item_id)     FROM part_issue_items));
SELECT setval(pg_get_serial_sequence('purchase_orders',      'order_id'),          (SELECT max(order_id)          FROM purchase_orders));
SELECT setval(pg_get_serial_sequence('purchase_order_items', 'order_item_id'),     (SELECT max(order_item_id)     FROM purchase_order_items));
SELECT setval(pg_get_serial_sequence('stocktakes',           'stocktake_id'),      (SELECT max(stocktake_id)      FROM stocktakes));
SELECT setval(pg_get_serial_sequence('stocktake_items',      'stocktake_item_id'), (SELECT max(stocktake_item_id) FROM stocktake_items));

COMMIT;
