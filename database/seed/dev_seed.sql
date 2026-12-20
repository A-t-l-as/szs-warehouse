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
--  Size: 15 suppliers, 213 parts, 66 part issues, 45 purchase orders,
--  3 stocktakes - enough to test filtering and paging (e.g. ?limit=50).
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


-- =====================================================================
--  EXTRA GENERATED DATA
--  Generated by a script (fixed random seed, so always the same rows).
--  Rows above (ids 1-17 for parts etc.) are hand-written and unchanged.
-- =====================================================================

-- ---------------------------------------------------------------------
--  MORE SUPPLIERS (6-15)
-- ---------------------------------------------------------------------
INSERT INTO suppliers (supplier_id, name, tax_id, address, phone, email) OVERRIDING SYSTEM VALUE VALUES
  (6, 'AutoHurt Nowak Ltd.', '5213486124', '22 Kolejowa St, 01-217 Warsaw', '+48 22 555 66 77', 'biuro@autohurt.example.com'),
  (7, 'Central Parts Partner Lodz', '7251023344', '15 Wroclawska St, 90-001 Lodz', '+48 42 600 70 80', 'lodz@centralparts.example.com'),
  (8, 'Brake Center Kraus', '6762248210', '3 Zakopianska St, 30-418 Krakow', '+48 12 300 40 50', 'orders@brakecenter.example.com'),
  (9, 'Moto-Profil Gdansk', '5842701935', '88 Grunwaldzka Ave, 80-244 Gdansk', '+48 58 700 11 22', 'gdansk@motoprofil.example.com'),
  (10, 'Filter Direct Poznan', '1132456789', '9 Ostrowska St, 61-001 Poznan', '+48 61 444 22 11', 'direct@filterdirect.example.com'),
  (11, 'Electro-Parts Wroclaw', '8971903453', '41 Legnicka St, 54-203 Wroclaw', '+48 71 333 22 11', 'sklep@electroparts.example.com'),
  (12, 'Suspension Pro', '9542716030', '2 Chorzowska St, 40-101 Katowice', '+48 32 222 33 44', 'pro@suspension.example.com'),
  (13, 'Exhaust Systems Lublin', '9462519379', '17 Melgiewska St, 20-209 Lublin', '+48 81 555 44 33', 'office@exhaust.example.com'),
  (14, 'Oil Depot Szczecin', '8513071245', '5 Gdanska St, 70-661 Szczecin', '+48 91 777 66 55', 'depot@oildepot.example.com'),
  (15, 'Budget Parts Online', NULL, NULL, NULL, 'shop@budgetparts.example.com');


-- ---------------------------------------------------------------------
--  MORE PARTS (18-213) - generated, realistic but made up
-- ---------------------------------------------------------------------
INSERT INTO parts (
  part_id, catalog_number, name, category, manufacturer, location,
  current_quantity, unit, minimum_level, purchase_price, sale_price,
  supplier_id, status
) OVERRIDING SYSTEM VALUE VALUES
  (18, 'BOS-65343', 'Oil filter - Skoda Octavia III', 'Filters', 'Bosch', 'A-01-1', 30.00, 'pcs', 6.00, 22.90, 34.99, 10, 1),
  (19, 'BOS-59937', 'Oil filter - Renault Clio IV', 'Filters', 'Bosch', 'A-01-2', 3.00, 'pcs', 2.00, 17.84, 25.99, 2, 1),
  (20, 'KNE-50328', 'Oil filter - Kia Ceed II', 'Filters', 'Knecht', 'A-01-3', 16.00, 'pcs', 5.00, 21.84, 29.99, 10, 1),
  (21, 'BOS-60958', 'Oil filter - Hyundai i30 III', 'Filters', 'Bosch', 'A-01-4', 15.00, 'pcs', 6.00, 15.22, 20.99, 10, 1),
  (22, 'MAN-48650', 'Oil filter - Peugeot 308 II', 'Filters', 'Mann', 'A-01-5', 7.00, 'pcs', 2.00, 25.26, 36.99, 10, 1),
  (23, 'FIL-56763', 'Oil filter - Audi A4 B9', 'Filters', 'Filtron', 'A-01-6', 9.00, 'pcs', 6.00, 15.45, 23.99, 2, 1),
  (24, 'FIL-30428', 'Air filter - Kia Ceed II', 'Filters', 'Filtron', 'A-01-7', 24.00, 'pcs', 6.00, 57.42, 82.99, 10, 1),
  (25, 'MAN-62609', 'Air filter - Hyundai i30 III', 'Filters', 'Mann', 'A-01-8', 6.00, 'pcs', 8.00, 58.70, 85.99, 1, 3),
  (26, 'MAN-89382', 'Air filter - Audi A4 B9', 'Filters', 'Mann', 'A-01-9', 9.00, 'pcs', 2.00, 55.95, 86.99, 2, 1),
  (27, 'FIL-88785', 'Air filter - BMW 3 F30', 'Filters', 'Filtron', 'A-01-10', 18.00, 'pcs', 6.00, 57.53, 91.99, 10, 1),
  (28, 'MAH-57762', 'Air filter - Opel Astra K', 'Filters', 'Mahle', 'A-01-11', 17.00, 'pcs', 5.00, 52.99, 76.99, 10, 1),
  (29, 'MAN-61060', 'Air filter - Peugeot 308 II', 'Filters', 'Mann', 'A-01-12', 12.00, 'pcs', 3.00, 54.11, 69.99, 2, 1),
  (30, 'FIL-39019', 'Cabin filter - Kia Ceed II', 'Filters', 'Filtron', 'A-02-1', 12.00, 'pcs', 10.00, 37.89, 58.99, 2, 1),
  (31, 'MAH-34925', 'Cabin filter - Audi A4 B9', 'Filters', 'Mahle', 'A-02-2', 40.00, 'pcs', 8.00, 52.09, 68.99, 2, 1),
  (32, 'FIL-35926', 'Cabin filter - Renault Clio IV', 'Filters', 'Filtron', 'A-02-3', 25.00, 'pcs', 5.00, 53.85, 83.99, 1, 1),
  (33, 'FIL-13080', 'Cabin filter - Ford Focus III', 'Filters', 'Filtron', 'A-02-4', 0.00, 'pcs', 5.00, 23.38, 35.99, 2, 3),
  (34, 'KNE-33484', 'Cabin filter - Opel Astra K', 'Filters', 'Knecht', 'A-02-5', 5.00, 'pcs', 2.00, 40.32, 63.99, 2, 1),
  (35, 'KNE-21284', 'Cabin filter - Hyundai i30 III', 'Filters', 'Knecht', 'A-02-6', 15.00, 'pcs', 4.00, 21.56, 31.99, 10, 1),
  (36, 'MAN-55759', 'Fuel filter - VW Golf VII', 'Filters', 'Mann', 'A-02-7', 13.00, 'pcs', 8.00, 67.34, 106.99, 2, 1),
  (37, 'MAN-20468', 'Fuel filter - Renault Clio IV', 'Filters', 'Mann', 'A-02-8', 16.00, 'pcs', 4.00, 78.09, 122.99, 1, 1),
  (38, 'BOS-46484', 'Fuel filter - Hyundai i30 III', 'Filters', 'Bosch', 'A-02-9', 6.00, 'pcs', 5.00, 55.68, 87.99, 1, 1),
  (39, 'MAH-16908', 'Fuel filter - Audi A4 B9', 'Filters', 'Mahle', 'A-02-10', 28.00, 'pcs', 8.00, 36.41, 52.99, 1, 1),
  (40, 'FIL-57833', 'Fuel filter - Toyota Corolla E21', 'Filters', 'Filtron', 'A-02-11', 6.00, 'pcs', 3.00, 66.44, 101.99, 2, 1),
  (41, 'BOS-5476', 'Fuel filter - Opel Astra K', 'Filters', 'Bosch', 'A-02-12', 6.00, 'pcs', 8.00, 60.23, 82.99, 2, 3),
  (42, 'BRE-68744', 'Front brake pads (set) - Ford Focus III', 'Brakes', 'Brembo', 'B-01-1', 6.00, 'set', 3.00, 182.42, 284.99, 8, 1),
  (43, 'BRE-11309', 'Front brake pads (set) - Fiat Tipo', 'Brakes', 'Brembo', 'B-01-2', 17.00, 'set', 4.00, 175.96, 238.99, 2, 1),
  (44, 'ATE-38705', 'Front brake pads (set) - Toyota Corolla E21', 'Brakes', 'ATE', 'B-01-3', 18.00, 'set', 5.00, 114.34, 154.99, 8, 1),
  (45, 'ATE-36891', 'Front brake pads (set) - VW Golf VII', 'Brakes', 'ATE', 'B-01-4', 10.00, 'set', 2.00, 132.35, 190.99, 2, 1),
  (46, 'BOS-72442', 'Front brake pads (set) - Kia Ceed II', 'Brakes', 'Bosch', 'B-01-5', 18.00, 'set', 5.00, 120.07, 189.99, 2, 1),
  (47, 'BRE-29382', 'Front brake pads (set) - Peugeot 308 II', 'Brakes', 'Brembo', 'B-01-6', 23.00, 'set', 6.00, 135.75, 182.99, 2, 1),
  (48, 'TRW-58154', 'Rear brake pads (set) - Skoda Octavia III', 'Brakes', 'TRW', 'B-01-7', 3.00, 'set', 2.00, 99.49, 145.99, 6, 1),
  (49, 'BRE-67404', 'Rear brake pads (set) - Hyundai i30 III', 'Brakes', 'Brembo', 'B-01-8', 14.00, 'set', 8.00, 145.30, 221.99, 2, 1),
  (50, 'TRW-9241', 'Rear brake pads (set) - Opel Astra K', 'Brakes', 'TRW', 'B-01-9', 12.00, 'set', 4.00, 134.69, 177.99, 8, 1),
  (51, 'BOS-8511', 'Rear brake pads (set) - Kia Ceed II', 'Brakes', 'Bosch', 'B-01-10', 4.00, 'set', 4.00, 165.31, 259.99, 8, 1),
  (52, 'BOS-42284', 'Rear brake pads (set) - Ford Focus III', 'Brakes', 'Bosch', 'B-01-11', 30.00, 'set', 8.00, 72.53, 96.99, 2, 1),
  (53, 'ATE-80663', 'Rear brake pads (set) - Fiat Tipo', 'Brakes', 'ATE', 'B-01-12', 7.00, 'set', 2.00, 138.83, 209.99, 6, 1),
  (54, 'TRW-8553', 'Front brake disc - Ford Focus III', 'Brakes', 'TRW', 'B-02-1', 16.00, 'pcs', 5.00, 253.09, 398.99, 6, 1),
  (55, 'ATE-39920', 'Front brake disc - Hyundai i30 III', 'Brakes', 'ATE', 'B-02-2', 15.00, 'pcs', 8.00, 169.10, 236.99, 2, 1),
  (56, 'ATE-95591', 'Front brake disc - Audi A4 B9', 'Brakes', 'ATE', 'B-02-3', 5.00, 'pcs', 4.00, 232.98, 303.99, 8, 1),
  (57, 'BOS-85920', 'Front brake disc - BMW 3 F30', 'Brakes', 'Bosch', 'B-02-4', 12.00, 'pcs', 3.00, 239.98, 319.99, 2, 1),
  (58, 'TRW-56179', 'Front brake disc - Skoda Octavia III', 'Brakes', 'TRW', 'B-02-5', 12.00, 'pcs', 5.00, 199.20, 266.99, 2, 1),
  (59, 'BRE-34419', 'Front brake disc - Renault Clio IV', 'Brakes', 'Brembo', 'B-02-6', 33.00, 'pcs', 8.00, 148.53, 193.99, 2, 1),
  (60, 'ATE-73480', 'Rear brake disc - Toyota Corolla E21', 'Brakes', 'ATE', 'B-02-7', 19.00, 'pcs', 8.00, 134.85, 187.99, 8, 1),
  (61, 'BOS-69216', 'Rear brake disc - Ford Focus III', 'Brakes', 'Bosch', 'B-02-8', 50.00, 'pcs', 10.00, 237.24, 366.99, 6, 1),
  (62, 'TRW-90016', 'Rear brake disc - VW Golf VII', 'Brakes', 'TRW', 'B-02-9', 6.00, 'pcs', 3.00, 201.84, 262.99, 2, 1),
  (63, 'FER-31475', 'Rear brake disc - Hyundai i30 III', 'Brakes', 'Ferodo', 'B-02-10', 16.00, 'pcs', 5.00, 247.63, 388.99, 2, 1),
  (64, 'FER-72931', 'Rear brake disc - Opel Astra K', 'Brakes', 'Ferodo', 'B-02-11', 18.00, 'pcs', 4.00, 148.43, 201.99, 8, 1),
  (65, 'ATE-1696', 'Rear brake disc - Audi A4 B9', 'Brakes', 'ATE', 'B-02-12', 39.00, 'pcs', 8.00, 188.70, 255.99, 6, 1),
  (66, 'TRW-70915', 'Brake hose - Renault Clio IV', 'Brakes', 'TRW', 'B-03-1', 9.00, 'pcs', 8.00, 44.14, 60.99, 8, 1),
  (67, 'BRE-85416', 'Brake hose - Kia Ceed II', 'Brakes', 'Brembo', 'B-03-2', 21.00, 'pcs', 5.00, 45.38, 66.99, 6, 1),
  (68, 'BRE-41687', 'Brake hose - BMW 3 F30', 'Brakes', 'Brembo', 'B-03-3', 13.00, 'pcs', 5.00, 28.67, 37.99, 6, 1),
  (69, 'BOS-71931', 'Brake hose - VW Golf VII', 'Brakes', 'Bosch', 'B-03-4', 7.00, 'pcs', 3.00, 45.75, 69.99, 6, 1),
  (70, 'TRW-56397', 'Brake hose - Toyota Corolla E21', 'Brakes', 'TRW', 'B-03-5', 38.00, 'pcs', 8.00, 29.69, 41.99, 8, 1),
  (71, 'TRW-22487', 'Brake hose - Fiat Tipo', 'Brakes', 'TRW', 'B-03-6', 5.00, 'pcs', 3.00, 30.98, 44.99, 6, 1),
  (72, 'LEM-43767', 'Front shock absorber - VW Golf VII', 'Suspension', 'Lemforder', 'E-01-1', 9.00, 'pcs', 6.00, 216.21, 290.99, 12, 1),
  (73, 'BIL-85875', 'Front shock absorber - Skoda Octavia III', 'Suspension', 'Bilstein', 'E-01-2', 14.00, 'pcs', 5.00, 387.23, 587.99, 2, 1),
  (74, 'SAC-90592', 'Front shock absorber - Kia Ceed II', 'Suspension', 'Sachs', 'E-01-3', 17.00, 'pcs', 6.00, 283.34, 410.99, 12, 1),
  (75, 'BIL-35773', 'Front shock absorber - Peugeot 308 II', 'Suspension', 'Bilstein', 'E-01-4', 6.00, 'pcs', 2.00, 249.73, 329.99, 7, 1),
  (76, 'MON-53831', 'Front shock absorber - Renault Clio IV', 'Suspension', 'Monroe', 'E-01-5', 19.00, 'pcs', 4.00, 244.50, 354.99, 2, 1),
  (77, 'LEM-46888', 'Front shock absorber - Hyundai i30 III', 'Suspension', 'Lemforder', 'E-01-6', 32.00, 'pcs', 10.00, 211.09, 303.99, 2, 1),
  (78, 'KYB-35924', 'Rear shock absorber - BMW 3 F30', 'Suspension', 'KYB', 'E-01-7', 14.00, 'pcs', 4.00, 299.31, 427.99, 7, 1),
  (79, 'BIL-74570', 'Rear shock absorber - Hyundai i30 III', 'Suspension', 'Bilstein', 'E-01-8', 5.00, 'pcs', 3.00, 163.43, 242.99, 12, 1),
  (80, 'SAC-94908', 'Rear shock absorber - Peugeot 308 II', 'Suspension', 'Sachs', 'E-01-9', 22.00, 'pcs', 5.00, 197.50, 283.99, 12, 1),
  (81, 'LEM-88507', 'Rear shock absorber - Ford Focus III', 'Suspension', 'Lemforder', 'E-01-10', 50.00, 'pcs', 10.00, 224.22, 297.99, 7, 1),
  (82, 'KYB-95953', 'Rear shock absorber - Toyota Corolla E21', 'Suspension', 'KYB', 'E-01-11', 3.00, 'pcs', 4.00, 178.28, 250.99, 7, 3),
  (83, 'MON-81178', 'Rear shock absorber - Kia Ceed II', 'Suspension', 'Monroe', 'E-01-12', 13.00, 'pcs', 3.00, 191.42, 288.99, 2, 1),
  (84, 'MON-60917', 'Stabilizer link - BMW 3 F30', 'Suspension', 'Monroe', 'E-02-1', 10.00, 'pcs', 4.00, 31.65, 48.99, 7, 1),
  (85, 'KYB-2493', 'Stabilizer link - Audi A4 B9', 'Suspension', 'KYB', 'E-02-2', 23.00, 'pcs', 6.00, 59.26, 83.99, 12, 1),
  (86, 'SAC-93473', 'Stabilizer link - Fiat Tipo', 'Suspension', 'Sachs', 'E-02-3', 10.00, 'pcs', 5.00, 43.15, 58.99, 2, 1),
  (87, 'LEM-15163', 'Stabilizer link - Renault Clio IV', 'Suspension', 'Lemforder', 'E-02-4', 16.00, 'pcs', 8.00, 56.22, 84.99, 2, 1),
  (88, 'SAC-62704', 'Stabilizer link - VW Golf VII', 'Suspension', 'Sachs', 'E-02-5', 13.00, 'pcs', 6.00, 76.65, 100.99, 12, 1),
  (89, 'LEM-33781', 'Stabilizer link - Hyundai i30 III', 'Suspension', 'Lemforder', 'E-02-6', 14.00, 'pcs', 4.00, 44.11, 64.99, 12, 1),
  (90, 'LEM-40854', 'Tie rod end - VW Golf VII', 'Suspension', 'Lemforder', 'E-02-7', 16.00, 'pcs', 4.00, 85.19, 122.99, 12, 1),
  (91, 'MON-90398', 'Tie rod end - Fiat Tipo', 'Suspension', 'Monroe', 'E-02-8', 10.00, 'pcs', 2.00, 38.25, 53.99, 7, 1),
  (92, 'KYB-79096', 'Tie rod end - Audi A4 B9', 'Suspension', 'KYB', 'E-02-9', 43.00, 'pcs', 10.00, 93.86, 138.99, 12, 1),
  (93, 'LEM-23852', 'Tie rod end - Toyota Corolla E21', 'Suspension', 'Lemforder', 'E-02-10', 2.00, 'pcs', 3.00, 54.08, 75.99, 12, 3),
  (94, 'LEM-4784', 'Tie rod end - Peugeot 308 II', 'Suspension', 'Lemforder', 'E-02-11', 5.00, 'pcs', 2.00, 66.23, 93.99, 7, 1),
  (95, 'BIL-36478', 'Tie rod end - Ford Focus III', 'Suspension', 'Bilstein', 'E-02-12', 1.00, 'pcs', 6.00, 47.58, 68.99, 2, 3),
  (96, 'BIL-21068', 'Coil spring - Peugeot 308 II', 'Suspension', 'Bilstein', 'E-03-1', 14.00, 'pcs', 3.00, 163.83, 238.99, 7, 1),
  (97, 'MON-5525', 'Coil spring - Audi A4 B9', 'Suspension', 'Monroe', 'E-03-2', 5.00, 'pcs', 6.00, 185.68, 285.99, 2, 3),
  (98, 'LEM-17775', 'Coil spring - Toyota Corolla E21', 'Suspension', 'Lemforder', 'E-03-3', 15.00, 'pcs', 4.00, 202.92, 274.99, 12, 1),
  (99, 'BIL-85046', 'Coil spring - Kia Ceed II', 'Suspension', 'Bilstein', 'E-03-4', 9.00, 'pcs', 3.00, 112.39, 147.99, 2, 1),
  (100, 'KYB-72138', 'Coil spring - Renault Clio IV', 'Suspension', 'KYB', 'E-03-5', 15.00, 'pcs', 4.00, 199.49, 316.99, 12, 1),
  (101, 'SAC-62713', 'Coil spring - Hyundai i30 III', 'Suspension', 'Sachs', 'E-03-6', 0.00, 'pcs', 4.00, 171.65, 243.99, 12, 3),
  (102, 'BOS-27140', 'Spark plug - VW Golf VII', 'Electrical', 'Bosch', 'D-01-1', 8.00, 'pcs', 2.00, 28.61, 44.99, 4, 1),
  (103, 'NGK-56308', 'Spark plug - Peugeot 308 II', 'Electrical', 'NGK', 'D-01-2', 11.00, 'pcs', 3.00, 19.41, 30.99, 4, 1),
  (104, 'VAL-74271', 'Spark plug - Skoda Octavia III', 'Electrical', 'Valeo', 'D-01-3', 18.00, 'pcs', 4.00, 40.25, 60.99, 11, 1),
  (105, 'BER-47391', 'Spark plug - Renault Clio IV', 'Electrical', 'Beru', 'D-01-4', 13.00, 'pcs', 8.00, 15.03, 23.99, 11, 1),
  (106, 'BER-4997', 'Spark plug - Opel Astra K', 'Electrical', 'Beru', 'D-01-5', 18.00, 'pcs', 5.00, 15.80, 21.99, 4, 1),
  (107, 'BER-53206', 'Spark plug - Toyota Corolla E21', 'Electrical', 'Beru', 'D-01-6', 33.00, 'pcs', 10.00, 33.39, 52.99, 4, 1),
  (108, 'DEN-60771', 'Glow plug - VW Golf VII', 'Electrical', 'Denso', 'D-01-7', 8.00, 'pcs', 3.00, 89.16, 118.99, 11, 1),
  (109, 'VAL-61422', 'Glow plug - Audi A4 B9', 'Electrical', 'Valeo', 'D-01-8', 6.00, 'pcs', 4.00, 86.19, 128.99, 4, 1),
  (110, 'VAL-37191', 'Glow plug - Kia Ceed II', 'Electrical', 'Valeo', 'D-01-9', 16.00, 'pcs', 10.00, 65.04, 99.99, 11, 1),
  (111, 'DEN-15260', 'Glow plug - Fiat Tipo', 'Electrical', 'Denso', 'D-01-10', 24.00, 'pcs', 6.00, 39.43, 51.99, 4, 1),
  (112, 'VAL-4484', 'Glow plug - Opel Astra K', 'Electrical', 'Valeo', 'D-01-11', 5.00, 'pcs', 3.00, 68.73, 99.99, 11, 1),
  (113, 'BOS-7054', 'Glow plug - BMW 3 F30', 'Electrical', 'Bosch', NULL, 0.00, 'pcs', 0.00, 40.05, 57.99, 11, 4),
  (114, 'DEN-91499', 'Alternator - Peugeot 308 II', 'Electrical', 'Denso', 'D-01-12', 18.00, 'pcs', 4.00, 910.98, 1312.99, 4, 1),
  (115, 'NGK-33665', 'Alternator - Skoda Octavia III', 'Electrical', 'NGK', 'D-02-1', 19.00, 'pcs', 4.00, 852.67, 1328.99, 11, 1),
  (116, 'BER-64286', 'Alternator - Hyundai i30 III', 'Electrical', 'Beru', 'D-02-2', 18.00, 'pcs', 6.00, 1022.74, 1564.99, 4, 1),
  (117, 'BER-62003', 'Alternator - Kia Ceed II', 'Electrical', 'Beru', NULL, 0.00, 'pcs', 0.00, 1074.11, 1466.99, 4, 4),
  (118, 'NGK-47329', 'Alternator - Fiat Tipo', 'Electrical', 'NGK', 'D-02-3', 4.00, 'pcs', 4.00, 854.88, 1244.99, 11, 1),
  (119, 'BER-73700', 'Alternator - Renault Clio IV', 'Electrical', 'Beru', 'D-02-4', 6.00, 'pcs', 4.00, 1460.20, 1951.99, 4, 1),
  (120, 'VAL-69776', 'Starter motor - Toyota Corolla E21', 'Electrical', 'Valeo', 'D-02-5', 4.00, 'pcs', 2.00, 1282.32, 1760.99, 11, 1),
  (121, 'DEN-16163', 'Starter motor - Audi A4 B9', 'Electrical', 'Denso', 'D-02-6', 10.00, 'pcs', 2.00, 613.41, 827.99, 11, 1),
  (122, 'VAL-83638', 'Starter motor - BMW 3 F30', 'Electrical', 'Valeo', 'D-02-7', 40.00, 'pcs', 8.00, 816.75, 1277.99, 4, 1),
  (123, 'BOS-86441', 'Starter motor - Skoda Octavia III', 'Electrical', 'Bosch', 'D-02-8', 4.00, 'pcs', 2.00, 1037.82, 1650.99, 4, 1),
  (124, 'BOS-10346', 'Starter motor - Kia Ceed II', 'Electrical', 'Bosch', 'D-02-9', 4.00, 'pcs', 8.00, 703.45, 974.99, 11, 3),
  (125, 'BER-71997', 'Starter motor - Hyundai i30 III', 'Electrical', 'Beru', 'D-02-10', 7.00, 'pcs', 6.00, 960.59, 1397.99, 4, 1),
  (126, 'NGK-23488', 'Ignition coil - Renault Clio IV', 'Electrical', 'NGK', 'D-02-11', 4.00, 'pcs', 2.00, 112.72, 159.99, 4, 1),
  (127, 'NGK-62356', 'Ignition coil - Ford Focus III', 'Electrical', 'NGK', 'D-02-12', 9.00, 'pcs', 4.00, 210.65, 305.99, 4, 1),
  (128, 'BOS-68740', 'Ignition coil - Kia Ceed II', 'Electrical', 'Bosch', 'D-03-1', 12.00, 'pcs', 3.00, 171.98, 261.99, 4, 1),
  (129, 'NGK-73104', 'Ignition coil - BMW 3 F30', 'Electrical', 'NGK', 'D-03-2', 41.00, 'pcs', 10.00, 266.70, 358.99, 11, 1),
  (130, 'BOS-88927', 'Ignition coil - Audi A4 B9', 'Electrical', 'Bosch', 'D-03-3', 34.00, 'pcs', 8.00, 110.27, 155.99, 4, 1),
  (131, 'BER-86234', 'Ignition coil - VW Golf VII', 'Electrical', 'Beru', 'D-03-4', 9.00, 'pcs', 8.00, 202.22, 283.99, 11, 1),
  (132, 'ELR-2374', 'Timing belt kit - Opel Astra K', 'Engine', 'Elring', 'G-01-1', 11.00, 'set', 3.00, 467.79, 747.99, 7, 1),
  (133, 'GAT-88095', 'Timing belt kit - Ford Focus III', 'Engine', 'Gates', 'G-01-2', 12.00, 'set', 5.00, 615.70, 832.99, 6, 1),
  (134, 'INA-17668', 'Timing belt kit - Skoda Octavia III', 'Engine', 'INA', 'G-01-3', 12.00, 'set', 8.00, 481.14, 697.99, 1, 1),
  (135, 'GAT-80759', 'Timing belt kit - BMW 3 F30', 'Engine', 'Gates', NULL, 0.00, 'set', 0.00, 446.81, 600.99, 7, 4),
  (136, 'SKF-30808', 'Timing belt kit - Fiat Tipo', 'Engine', 'SKF', 'G-01-4', 8.00, 'set', 5.00, 383.89, 570.99, 1, 1),
  (137, 'SKF-96409', 'Timing belt kit - Toyota Corolla E21', 'Engine', 'SKF', 'G-01-5', 18.00, 'set', 4.00, 568.17, 882.99, 6, 1),
  (138, 'SKF-39596', 'Water pump - Opel Astra K', 'Engine', 'SKF', 'G-01-6', 14.00, 'pcs', 3.00, 168.47, 246.99, 1, 1),
  (139, 'INA-51483', 'Water pump - Peugeot 308 II', 'Engine', 'INA', 'G-01-7', 6.00, 'pcs', 3.00, 382.94, 573.99, 1, 1),
  (140, 'CON-72162', 'Water pump - Audi A4 B9', 'Engine', 'Contitech', 'G-01-8', 7.00, 'pcs', 3.00, 233.87, 341.99, 7, 1),
  (141, 'ELR-40586', 'Water pump - BMW 3 F30', 'Engine', 'Elring', 'G-01-9', 21.00, 'pcs', 5.00, 334.21, 468.99, 6, 1),
  (142, 'GAT-77082', 'Water pump - Hyundai i30 III', 'Engine', 'Gates', 'G-01-10', 13.00, 'pcs', 3.00, 313.93, 426.99, 7, 1),
  (143, 'CON-97717', 'Water pump - Toyota Corolla E21', 'Engine', 'Contitech', 'G-01-11', 4.00, 'pcs', 8.00, 416.29, 620.99, 6, 3),
  (144, 'INA-38430', 'Thermostat - VW Golf VII', 'Engine', 'INA', 'G-01-12', 22.00, 'pcs', 6.00, 138.48, 205.99, 1, 1),
  (145, 'ELR-2769', 'Thermostat - Hyundai i30 III', 'Engine', 'Elring', 'G-02-1', 24.00, 'pcs', 10.00, 78.27, 124.99, 7, 1),
  (146, 'INA-74297', 'Thermostat - Kia Ceed II', 'Engine', 'INA', 'G-02-2', 11.00, 'pcs', 4.00, 85.78, 127.99, 7, 1),
  (147, 'ELR-31949', 'Thermostat - Renault Clio IV', 'Engine', 'Elring', NULL, 0.00, 'pcs', 0.00, 78.84, 119.99, 6, 4),
  (148, 'CON-25839', 'Thermostat - Opel Astra K', 'Engine', 'Contitech', 'G-02-3', 8.00, 'pcs', 10.00, 91.60, 129.99, 1, 3),
  (149, 'SKF-60947', 'Thermostat - BMW 3 F30', 'Engine', 'SKF', 'G-02-4', 3.00, 'pcs', 2.00, 96.81, 153.99, 1, 1),
  (150, 'SKF-61414', 'V-ribbed belt - Hyundai i30 III', 'Engine', 'SKF', 'G-02-5', 4.00, 'pcs', 2.00, 83.85, 110.99, 6, 1),
  (151, 'INA-64663', 'V-ribbed belt - Renault Clio IV', 'Engine', 'INA', 'G-02-6', 11.00, 'pcs', 3.00, 68.62, 105.99, 1, 1),
  (152, 'SKF-14048', 'V-ribbed belt - Kia Ceed II', 'Engine', 'SKF', 'G-02-7', 1.00, 'pcs', 3.00, 40.87, 53.99, 7, 3),
  (153, 'ELR-9220', 'V-ribbed belt - Skoda Octavia III', 'Engine', 'Elring', 'G-02-8', 8.00, 'pcs', 2.00, 75.22, 100.99, 6, 1),
  (154, 'INA-54431', 'V-ribbed belt - BMW 3 F30', 'Engine', 'INA', 'G-02-9', 0.00, 'pcs', 8.00, 33.68, 48.99, 6, 3),
  (155, 'CON-15283', 'V-ribbed belt - Peugeot 308 II', 'Engine', 'Contitech', 'G-02-10', 19.00, 'pcs', 6.00, 68.42, 93.99, 6, 1),
  (156, 'INA-76742', 'Valve cover gasket - Renault Clio IV', 'Engine', 'INA', 'G-02-11', 1.00, 'pcs', 10.00, 87.11, 122.99, 1, 3),
  (157, 'ELR-98208', 'Valve cover gasket - Toyota Corolla E21', 'Engine', 'Elring', 'G-02-12', 24.00, 'pcs', 10.00, 58.94, 91.99, 6, 1),
  (158, 'ELR-70119', 'Valve cover gasket - VW Golf VII', 'Engine', 'Elring', 'G-03-1', 6.00, 'pcs', 2.00, 48.60, 68.99, 7, 1),
  (159, 'INA-22362', 'Valve cover gasket - Fiat Tipo', 'Engine', 'INA', 'G-03-2', 18.00, 'pcs', 4.00, 66.01, 102.99, 6, 1),
  (160, 'SKF-1253', 'Valve cover gasket - Opel Astra K', 'Engine', 'SKF', 'G-03-3', 5.00, 'pcs', 2.00, 58.17, 79.99, 7, 1),
  (161, 'CON-87639', 'Valve cover gasket - Kia Ceed II', 'Engine', 'Contitech', 'G-03-4', 15.00, 'pcs', 8.00, 79.62, 119.99, 7, 1),
  (162, 'NGK-2893', 'Rear muffler - Renault Clio IV', 'Exhaust', 'NGK', 'H-01-1', 15.00, 'pcs', 4.00, 384.03, 550.99, 13, 1),
  (163, 'NGK-55179', 'Rear muffler - BMW 3 F30', 'Exhaust', 'NGK', 'H-01-2', 33.00, 'pcs', 10.00, 378.58, 581.99, 13, 1),
  (164, 'POL-16224', 'Rear muffler - Fiat Tipo', 'Exhaust', 'Polmostrow', 'H-01-3', 5.00, 'pcs', 4.00, 342.86, 534.99, 13, 1),
  (165, 'NGK-1292', 'Rear muffler - Audi A4 B9', 'Exhaust', 'NGK', 'H-01-4', 26.00, 'pcs', 10.00, 250.64, 347.99, 13, 1),
  (166, 'BOS-60786', 'Rear muffler - Hyundai i30 III', 'Exhaust', 'Bosal', 'H-01-5', 10.00, 'pcs', 2.00, 195.57, 267.99, 13, 1),
  (167, 'WAL-14749', 'Rear muffler - Peugeot 308 II', 'Exhaust', 'Walker', 'H-01-6', 7.00, 'pcs', 5.00, 258.05, 343.99, 13, 1),
  (168, 'WAL-38627', 'Rear muffler - VW Golf VII', 'Exhaust', 'Walker', 'H-01-7', 11.00, 'pcs', 10.00, 189.93, 271.99, 13, 1),
  (169, 'NGK-94830', 'Lambda sensor - BMW 3 F30', 'Exhaust', 'NGK', 'H-01-8', 18.00, 'pcs', 6.00, 245.59, 387.99, 13, 1),
  (170, 'WAL-84356', 'Lambda sensor - Renault Clio IV', 'Exhaust', 'Walker', 'H-01-9', 50.00, 'pcs', 10.00, 305.08, 448.99, 13, 1),
  (171, 'BOS-36355', 'Lambda sensor - Kia Ceed II', 'Exhaust', 'Bosal', 'H-01-10', 3.00, 'pcs', 10.00, 251.98, 386.99, 13, 3),
  (172, 'POL-14507', 'Lambda sensor - Audi A4 B9', 'Exhaust', 'Polmostrow', 'H-01-11', 11.00, 'pcs', 10.00, 225.78, 303.99, 13, 1),
  (173, 'BOS-49109', 'Lambda sensor - Ford Focus III', 'Exhaust', 'Bosal', 'H-01-12', 2.00, 'pcs', 2.00, 283.56, 398.99, 13, 1),
  (174, 'WAL-72239', 'Lambda sensor - VW Golf VII', 'Exhaust', 'Walker', 'H-02-1', 0.00, 'pcs', 4.00, 336.79, 456.99, 13, 3),
  (175, 'WAL-20617', 'Lambda sensor - Hyundai i30 III', 'Exhaust', 'Walker', 'H-02-2', 20.00, 'pcs', 10.00, 308.47, 432.99, 13, 1),
  (176, 'POL-82685', 'Exhaust clamp - Ford Focus III', 'Exhaust', 'Polmostrow', 'H-02-3', 8.00, 'pcs', 4.00, 14.78, 22.99, 13, 1),
  (177, 'NGK-84249', 'Exhaust clamp - Kia Ceed II', 'Exhaust', 'NGK', 'H-02-4', 10.00, 'pcs', 3.00, 34.73, 48.99, 13, 1),
  (178, 'WAL-28240', 'Exhaust clamp - Opel Astra K', 'Exhaust', 'Walker', 'H-02-5', 16.00, 'pcs', 10.00, 13.80, 19.99, 13, 1),
  (179, 'NGK-38217', 'Exhaust clamp - Skoda Octavia III', 'Exhaust', 'NGK', 'H-02-6', 2.00, 'pcs', 5.00, 16.46, 24.99, 13, 3),
  (180, 'NGK-39153', 'Exhaust clamp - BMW 3 F30', 'Exhaust', 'NGK', 'H-02-7', 1.00, 'pcs', 10.00, 34.28, 51.99, 13, 3),
  (181, 'POL-42309', 'Exhaust clamp - Toyota Corolla E21', 'Exhaust', 'Polmostrow', NULL, 0.00, 'pcs', 0.00, 31.90, 47.99, 13, 4),
  (182, 'BOS-54991', 'Exhaust clamp - Hyundai i30 III', 'Exhaust', 'Bosal', 'H-02-8', 20.00, 'pcs', 4.00, 25.65, 35.99, 13, 1),
  (183, 'ORL-90808', 'Engine oil 5W-30 (5 l)', 'Oils and fluids', 'Orlen Oil', 'C-01-1', 9.00, 'pcs', 2.00, 163.25, 241.99, 14, 1),
  (184, 'TOT-34293', 'Engine oil 5W-30 (5 l)', 'Oils and fluids', 'Total', 'C-01-2', 44.00, 'pcs', 10.00, 124.98, 186.99, 14, 1),
  (185, 'MOT-57804', 'Engine oil 5W-40 (5 l)', 'Oils and fluids', 'Motul', 'C-01-3', 0.00, 'pcs', 10.00, 173.81, 253.99, 14, 3),
  (186, 'TOT-53879', 'Engine oil 5W-40 (5 l)', 'Oils and fluids', 'Total', 'C-01-4', 10.00, 'pcs', 3.00, 161.43, 211.99, 3, 1),
  (187, 'CAS-28211', 'Engine oil 0W-20 (4 l)', 'Oils and fluids', 'Castrol', 'C-01-5', 13.00, 'pcs', 3.00, 226.17, 311.99, 14, 1),
  (188, 'MOB-70143', 'Engine oil 0W-20 (4 l)', 'Oils and fluids', 'Mobil', NULL, 0.00, 'pcs', 0.00, 181.41, 272.99, 3, 4),
  (189, 'TOT-92904', 'Engine oil 10W-40 (5 l)', 'Oils and fluids', 'Total', 'C-01-6', 3.00, 'pcs', 8.00, 90.36, 141.99, 14, 3),
  (190, 'MOT-73902', 'Engine oil 10W-40 (5 l)', 'Oils and fluids', 'Motul', 'C-01-7', 17.00, 'pcs', 4.00, 90.76, 137.99, 14, 1),
  (191, 'TOT-35313', 'Gear oil 75W-90 (1 l)', 'Oils and fluids', 'Total', 'C-01-8', 48.50, 'l', 10.00, 38.13, 53.99, 3, 1),
  (192, 'MOB-25461', 'Gear oil 75W-90 (1 l)', 'Oils and fluids', 'Mobil', 'C-01-9', 22.50, 'l', 10.00, 60.60, 92.99, 3, 1),
  (193, 'CAS-62146', 'ATF transmission fluid (1 l)', 'Oils and fluids', 'Castrol', 'C-01-10', 24.50, 'l', 5.00, 47.03, 70.99, 14, 1),
  (194, 'TOT-83680', 'ATF transmission fluid (1 l)', 'Oils and fluids', 'Total', 'C-01-11', 57.00, 'l', 20.00, 77.82, 120.99, 3, 1),
  (195, 'CAS-69854', 'Coolant G13 concentrate (1 l)', 'Oils and fluids', 'Castrol', 'C-01-12', 14.50, 'l', 10.00, 37.00, 56.99, 14, 1),
  (196, 'MOT-93497', 'Coolant G13 concentrate (1 l)', 'Oils and fluids', 'Motul', 'C-02-1', 13.00, 'l', 5.00, 35.41, 49.99, 14, 1),
  (197, 'CAS-35768', 'Windscreen washer fluid winter (5 l)', 'Oils and fluids', 'Castrol', 'C-02-2', 13.00, 'pcs', 6.00, 22.20, 30.99, 3, 1),
  (198, 'MOT-64054', 'Windscreen washer fluid winter (5 l)', 'Oils and fluids', 'Motul', 'C-02-3', 7.00, 'pcs', 3.00, 18.23, 24.99, 14, 1),
  (199, 'MOB-35851', 'Brake fluid DOT 5.1 (0.5 l)', 'Oils and fluids', 'Mobil', 'C-02-4', 2.00, 'pcs', 8.00, 44.68, 67.99, 14, 3),
  (200, 'MOT-84193', 'Power steering fluid (1 l)', 'Oils and fluids', 'Motul', 'C-02-6', 6.50, 'l', 5.00, 52.16, 67.99, 3, 1),
  (201, 'SHE-7668', 'Power steering fluid (1 l)', 'Oils and fluids', 'Shell', 'C-02-7', 8.50, 'l', 5.00, 30.63, 39.99, 3, 1),
  (202, 'HEL-6084', 'Cable ties 300 mm (100 pcs)', 'Consumables', 'Hellermann', 'F-01-1', 24.00, 'pack', 10.00, 22.27, 32.99, 4, 1),
  (203, 'BIT-63580', 'Blade fuse set (100 pcs)', 'Consumables', 'Bitner', 'F-01-2', 42.00, 'pack', 10.00, 34.06, 45.99, 15, 1),
  (204, 'HEL-11173', 'Heat shrink tubing set', 'Consumables', 'Hellermann', 'F-01-3', 17.00, 'pack', 5.00, 33.88, 50.99, 15, 1),
  (205, 'BIT-4727', 'Electrical tape 19 mm', 'Consumables', 'Bitner', 'F-01-4', 0.00, 'pcs', 2.00, 5.53, 7.99, 4, 3),
  (206, 'LIQ-83558', 'Copper grease 100 g', 'Consumables', 'Liqui Moly', 'F-01-5', 2.00, 'pcs', 2.00, 22.68, 35.99, 4, 1),
  (207, 'LIQ-59079', 'Brake cleaner 500 ml', 'Consumables', 'Liqui Moly', 'F-01-6', 15.00, 'pcs', 3.00, 12.03, 15.99, 4, 1),
  (208, 'VOR-78539', 'Nitrile gloves L (100 pcs)', 'Consumables', 'Vorel', 'F-01-7', 21.00, 'pack', 10.00, 42.52, 61.99, 4, 1),
  (209, 'VOR-68002', 'Shop towels roll', 'Consumables', 'Vorel', 'F-01-8', 3.00, 'pcs', 3.00, 52.85, 69.99, 4, 1),
  (210, 'LOC-63196', 'Thread locker medium 10 ml', 'Consumables', 'Loctite', 'F-01-9', 20.00, 'pcs', 6.00, 19.59, 25.99, 11, 1),
  (211, 'WD--94147', 'Penetrating oil 400 ml', 'Consumables', 'WD-40', 'F-01-10', 24.00, 'pcs', 6.00, 26.25, 39.99, 4, 1),
  (212, 'VOR-26774', 'Hose clamp set', 'Consumables', 'Vorel', 'F-01-11', 6.00, 'pack', 20.00, 29.24, 42.99, 11, 3),
  (213, 'BIT-17122', 'Electrical wire 2.5 mm2', 'Consumables', 'Bitner', 'F-01-12', 16.50, 'm', 10.00, 2.12, 2.99, 15, 1);


-- ---------------------------------------------------------------------
--  MORE PART ISSUES (7-66) and their items
-- ---------------------------------------------------------------------
INSERT INTO part_issues (
  issue_id, service_order_id, recipient_employee_id, storekeeper_id,
  issued_at, issue_type, status, notes
) OVERRIDING SYSTEM VALUE VALUES
  (7, 1008, 5, 4, '2026-11-17 16:10', 1, 3, NULL),
  (8, 1009, 6, 3, '2026-11-10 08:45', 1, 4, 'Cancelled - customer withdrew from the repair'),
  (9, 1010, 5, 4, '2026-10-26 12:10', 1, 3, NULL),
  (10, NULL, NULL, NULL, '2026-10-22 17:00', 2, 1, 'Being picked'),
  (11, 1011, 5, 4, '2026-10-20 08:30', 1, 3, NULL),
  (12, 1012, NULL, NULL, '2026-12-16 13:00', 1, 1, 'Being picked'),
  (13, NULL, 3, 4, '2026-10-30 10:40', 2, 3, 'Shop sale - retail customer'),
  (14, 1013, 6, 3, '2026-11-29 14:00', 1, 3, NULL),
  (15, 1014, 5, 4, '2026-11-21 08:50', 1, 3, NULL),
  (16, 1015, 6, 3, '2026-11-20 13:40', 1, 3, NULL),
  (17, NULL, 2, 4, '2026-10-07 14:20', 2, 3, 'Shop sale - retail customer'),
  (18, 1016, 6, 4, '2026-10-22 12:20', 1, 3, NULL),
  (19, 1017, 5, 3, '2026-10-03 09:40', 1, 3, NULL),
  (20, 1018, 5, 4, '2026-11-14 08:15', 1, 1, 'Being picked'),
  (21, NULL, 2, 4, '2026-12-08 10:30', 2, 2, 'Some items are waiting for delivery'),
  (22, NULL, 2, 3, '2026-12-07 10:20', 2, 3, 'Shop sale - retail customer'),
  (23, 1019, 6, 3, '2026-10-24 10:20', 1, 2, 'Some items are waiting for delivery'),
  (24, NULL, 3, 4, '2026-10-02 13:30', 2, 3, 'Shop sale - retail customer'),
  (25, 1020, NULL, NULL, '2026-11-04 09:15', 1, 1, 'Being picked'),
  (26, 1021, 5, 4, '2026-12-18 11:45', 1, 2, 'Some items are waiting for delivery'),
  (27, 1022, 5, 4, '2026-11-03 11:20', 1, 3, NULL),
  (28, NULL, 2, 4, '2026-11-06 14:30', 2, 3, 'Shop sale - retail customer'),
  (29, 1023, 5, 4, '2026-11-01 10:45', 1, 3, NULL),
  (30, 1024, 5, 3, '2026-11-22 12:00', 1, 3, NULL),
  (31, 1025, 6, 3, '2026-12-13 13:20', 1, 4, 'Cancelled - customer withdrew from the repair'),
  (32, 1026, 5, 3, '2026-12-12 16:50', 1, 3, NULL),
  (33, NULL, 3, 3, '2026-11-24 17:15', 2, 3, 'Shop sale - retail customer'),
  (34, NULL, 3, 4, '2026-11-04 11:10', 2, 2, 'Some items are waiting for delivery'),
  (35, 1027, 5, 4, '2026-11-30 15:50', 1, 3, NULL),
  (36, 1028, 5, 3, '2026-12-17 14:50', 1, 1, 'Being picked'),
  (37, NULL, 2, 4, '2026-11-25 14:45', 2, 3, 'Shop sale - retail customer'),
  (38, NULL, 3, 3, '2026-10-25 09:15', 2, 3, 'Shop sale - retail customer'),
  (39, 1029, 6, 4, '2026-11-17 10:15', 1, 3, NULL),
  (40, 1030, 5, 4, '2026-12-02 14:20', 1, 3, NULL),
  (41, 1031, 6, 4, '2026-12-18 12:45', 1, 2, 'Some items are waiting for delivery'),
  (42, 1032, 5, 3, '2026-11-04 16:40', 1, 3, NULL),
  (43, 1033, 5, 3, '2026-10-09 13:45', 1, 2, 'Some items are waiting for delivery'),
  (44, 1034, 6, 4, '2026-11-23 09:00', 1, 3, NULL),
  (45, 1035, 5, 3, '2026-12-02 13:20', 1, 3, NULL),
  (46, NULL, NULL, NULL, '2026-10-05 17:15', 2, 1, 'Being picked'),
  (47, 1036, 6, 4, '2026-12-02 11:20', 1, 3, NULL),
  (48, 1037, 5, 4, '2026-11-11 12:15', 1, 3, NULL),
  (49, NULL, 2, 4, '2026-11-16 16:40', 2, 2, 'Some items are waiting for delivery'),
  (50, 1038, 6, 4, '2026-10-10 16:45', 1, 3, NULL),
  (51, 1039, 5, 4, '2026-12-03 13:00', 1, 3, NULL),
  (52, 1040, 6, 3, '2026-11-01 09:50', 1, 1, 'Being picked'),
  (53, 1041, 6, 3, '2026-12-06 14:10', 1, 3, NULL),
  (54, 1042, 6, 4, '2026-11-10 14:20', 1, 3, NULL),
  (55, NULL, 3, 4, '2026-11-26 16:10', 2, 3, 'Shop sale - retail customer'),
  (56, 1043, 5, 3, '2026-12-10 13:15', 1, 3, NULL),
  (57, 1044, 6, 4, '2026-12-08 09:50', 1, 3, NULL),
  (58, 1045, 6, 3, '2026-11-28 16:40', 1, 3, NULL),
  (59, 1046, 6, 3, '2026-11-22 15:00', 1, 3, NULL),
  (60, 1047, 5, 4, '2026-11-03 12:50', 1, 3, NULL),
  (61, NULL, 2, 4, '2026-10-12 15:15', 2, 3, 'Shop sale - retail customer'),
  (62, 1048, 5, 3, '2026-12-04 13:30', 1, 3, NULL),
  (63, 1049, 6, 4, '2026-10-25 10:50', 1, 3, NULL),
  (64, 1050, 6, 4, '2026-10-28 13:10', 1, 3, NULL),
  (65, NULL, 2, 3, '2026-12-01 09:30', 2, 3, 'Shop sale - retail customer'),
  (66, 1051, 6, 4, '2026-12-10 15:50', 1, 3, NULL);

INSERT INTO part_issue_items (issue_item_id, issue_id, part_id, quantity) OVERRIDING SYSTEM VALUE VALUES
  (15, 7, 23, 1.00),
  (16, 7, 194, 1.50),
  (17, 7, 123, 1.00),
  (18, 7, 141, 2.00),
  (19, 8, 149, 1.00),
  (20, 8, 126, 1.00),
  (21, 8, 12, 2.00),
  (22, 8, 154, 2.00),
  (23, 9, 75, 2.00),
  (24, 9, 2, 1.00),
  (25, 9, 124, 2.00),
  (26, 10, 204, 1.00),
  (27, 10, 208, 1.00),
  (28, 11, 11, 4.00),
  (29, 12, 48, 1.00),
  (30, 12, 139, 1.00),
  (31, 12, 159, 1.00),
  (32, 13, 189, 2.00),
  (33, 13, 141, 1.00),
  (34, 14, 42, 2.00),
  (35, 14, 66, 1.00),
  (36, 15, 175, 1.00),
  (37, 15, 103, 1.00),
  (38, 15, 70, 2.00),
  (39, 15, 84, 1.00),
  (40, 16, 211, 4.00),
  (41, 17, 189, 1.00),
  (42, 18, 27, 4.00),
  (43, 18, 174, 2.00),
  (44, 18, 164, 2.00),
  (45, 19, 183, 1.00),
  (46, 19, 24, 1.00),
  (47, 20, 39, 1.00),
  (48, 21, 167, 1.00),
  (49, 22, 15, 1.00),
  (50, 22, 51, 4.00),
  (51, 22, 211, 1.00),
  (52, 23, 14, 2.00),
  (53, 23, 13, 2.00),
  (54, 23, 158, 1.00),
  (55, 23, 139, 1.00),
  (56, 24, 197, 1.00),
  (57, 24, 56, 2.00),
  (58, 24, 83, 2.00),
  (59, 25, 123, 4.00),
  (60, 25, 122, 2.00),
  (61, 25, 28, 1.00),
  (62, 25, 88, 1.00),
  (63, 26, 111, 2.00),
  (64, 26, 137, 1.00),
  (65, 26, 20, 1.00),
  (66, 26, 168, 2.00),
  (67, 27, 139, 2.00),
  (68, 27, 45, 2.00),
  (69, 27, 20, 1.00),
  (70, 27, 182, 1.00),
  (71, 28, 24, 2.00),
  (72, 28, 98, 2.00),
  (73, 29, 119, 2.00),
  (74, 29, 150, 1.00),
  (75, 29, 173, 1.00),
  (76, 30, 61, 4.00),
  (77, 30, 64, 2.00),
  (78, 30, 26, 2.00),
  (79, 30, 170, 2.00),
  (80, 31, 19, 1.00),
  (81, 32, 21, 1.00),
  (82, 32, 148, 1.00),
  (83, 33, 154, 2.00),
  (84, 33, 54, 4.00),
  (85, 33, 31, 1.00),
  (86, 33, 203, 1.00),
  (87, 34, 87, 1.00),
  (88, 34, 71, 1.00),
  (89, 34, 60, 2.00),
  (90, 34, 183, 4.00),
  (91, 35, 5, 1.00),
  (92, 35, 92, 2.00),
  (93, 36, 61, 1.00),
  (94, 36, 36, 4.00),
  (95, 37, 74, 2.00),
  (96, 38, 194, 1.00),
  (97, 38, 25, 4.00),
  (98, 38, 195, 4.00),
  (99, 39, 148, 1.00),
  (100, 39, 167, 2.00),
  (101, 39, 150, 1.00),
  (102, 40, 98, 1.00),
  (103, 40, 18, 1.00),
  (104, 40, 36, 1.00),
  (105, 41, 213, 0.50),
  (106, 41, 6, 2.00),
  (107, 41, 29, 4.00),
  (108, 42, 71, 1.00),
  (109, 43, 152, 1.00),
  (110, 43, 210, 4.00),
  (111, 43, 36, 4.00),
  (112, 43, 177, 2.00),
  (113, 44, 97, 1.00),
  (114, 44, 115, 1.00),
  (115, 44, 34, 1.00),
  (116, 45, 107, 2.00),
  (117, 45, 92, 4.00),
  (118, 46, 81, 1.00),
  (119, 46, 37, 1.00),
  (120, 46, 13, 1.00),
  (121, 47, 126, 2.00),
  (122, 48, 177, 4.00),
  (123, 48, 150, 2.00),
  (124, 48, 29, 1.00),
  (125, 49, 158, 1.00),
  (126, 49, 87, 2.00),
  (127, 50, 73, 1.00),
  (128, 51, 189, 1.00),
  (129, 51, 182, 4.00),
  (130, 51, 160, 1.00),
  (131, 51, 192, 1.00),
  (132, 52, 88, 2.00),
  (133, 52, 138, 1.00),
  (134, 52, 136, 4.00),
  (135, 52, 133, 2.00),
  (136, 53, 35, 1.00),
  (137, 53, 77, 2.00),
  (138, 53, 190, 2.00),
  (139, 53, 82, 4.00),
  (140, 54, 5, 4.00),
  (141, 54, 46, 2.00),
  (142, 54, 152, 1.00),
  (143, 54, 33, 2.00),
  (144, 55, 93, 1.00),
  (145, 55, 37, 1.00),
  (146, 55, 61, 2.00),
  (147, 55, 55, 1.00),
  (148, 56, 183, 2.00),
  (149, 56, 140, 4.00),
  (150, 56, 6, 2.00),
  (151, 57, 146, 2.00),
  (152, 58, 110, 4.00),
  (153, 58, 6, 2.00),
  (154, 58, 92, 1.00),
  (155, 59, 120, 1.00),
  (156, 60, 28, 1.00),
  (157, 60, 69, 1.00),
  (158, 60, 53, 2.00),
  (159, 61, 105, 1.00),
  (160, 61, 26, 2.00),
  (161, 61, 98, 2.00),
  (162, 61, 157, 2.00),
  (163, 62, 171, 1.00),
  (164, 62, 169, 4.00),
  (165, 62, 63, 4.00),
  (166, 62, 178, 2.00),
  (167, 63, 211, 1.00),
  (168, 64, 123, 4.00),
  (169, 64, 144, 1.00),
  (170, 65, 4, 1.00),
  (171, 65, 87, 1.00),
  (172, 66, 14, 1.00),
  (173, 66, 21, 1.00),
  (174, 66, 93, 2.00);


-- ---------------------------------------------------------------------
--  MORE PURCHASE ORDERS (6-45) and their items
-- ---------------------------------------------------------------------
INSERT INTO purchase_orders (
  order_id, supplier_id, employee_id, requested_at, expected_delivery_date, status
) OVERRIDING SYSTEM VALUE VALUES
  (6, 15, 3, '2026-11-23 12:00', '2026-11-28', 4),
  (7, 15, 3, '2026-12-05 11:00', NULL, 5),
  (8, 11, 3, '2026-11-18 14:00', '2026-12-01', 4),
  (9, 1, 3, '2026-10-04 12:00', '2026-10-13', 2),
  (10, 15, 3, '2026-11-19 10:00', '2026-12-01', 4),
  (11, 11, 3, '2026-11-20 13:00', '2026-11-27', 1),
  (12, 14, 2, '2026-12-05 11:00', '2026-12-18', 4),
  (13, 11, 2, '2026-12-08 16:00', NULL, 5),
  (14, 13, 3, '2026-12-06 10:00', '2026-12-17', 4),
  (15, 3, 3, '2026-11-24 09:00', NULL, 5),
  (16, 6, 3, '2026-11-14 09:00', '2026-11-26', 2),
  (17, 8, 3, '2026-12-11 15:00', '2026-12-21', 1),
  (18, 12, 4, '2026-10-15 16:00', '2026-10-29', 4),
  (19, 3, 3, '2026-10-31 15:00', '2026-11-14', 4),
  (20, 1, 3, '2026-11-27 15:00', '2026-12-06', 4),
  (21, 8, 2, '2026-10-16 08:00', '2026-10-30', 4),
  (22, 7, 3, '2026-11-13 15:00', '2026-11-27', 4),
  (23, 11, 4, '2026-11-14 16:00', '2026-11-20', 1),
  (24, 4, 2, '2026-11-30 08:00', '2026-12-06', 2),
  (25, 4, 3, '2026-12-16 15:00', '2026-12-26', 1),
  (26, 3, 4, '2026-11-18 08:00', '2026-12-01', 4),
  (27, 6, 4, '2026-12-03 15:00', '2026-12-09', 2),
  (28, 14, 3, '2026-11-19 11:00', '2026-11-26', 4),
  (29, 12, 3, '2026-11-09 08:00', '2026-11-22', 2),
  (30, 14, 3, '2026-10-11 15:00', '2026-10-21', 4),
  (31, 14, 4, '2026-10-21 13:00', '2026-10-29', 4),
  (32, 14, 3, '2026-10-23 14:00', '2026-10-28', 4),
  (33, 7, 4, '2026-11-04 16:00', '2026-11-08', 2),
  (34, 1, 4, '2026-10-18 12:00', '2026-10-31', 4),
  (35, 15, 4, '2026-12-10 12:00', '2026-12-20', 1),
  (36, 15, 3, '2026-12-03 12:00', '2026-12-08', 4),
  (37, 7, 4, '2026-11-10 11:00', '2026-11-24', 4),
  (38, 15, 2, '2026-11-27 14:00', '2026-12-11', 1),
  (39, 7, 4, '2026-10-22 10:00', '2026-10-29', 5),
  (40, 11, 4, '2026-12-03 12:00', '2026-12-10', 4),
  (41, 1, 2, '2026-10-18 10:00', NULL, 5),
  (42, 8, 2, '2026-11-06 11:00', '2026-11-16', 2),
  (43, 13, 4, '2026-11-13 14:00', '2026-11-17', 3),
  (44, 12, 2, '2026-10-26 08:00', '2026-10-29', 4),
  (45, 8, 2, '2026-10-18 08:00', '2026-11-01', 2);

INSERT INTO purchase_order_items (order_item_id, order_id, part_id, quantity, priority) OVERRIDING SYSTEM VALUE VALUES
  (10, 6, 203, 20.00, 2),
  (11, 6, 204, 5.00, 2),
  (12, 7, 204, 20.00, 2),
  (13, 7, 213, 5.00, 1),
  (14, 7, 203, 20.00, 2),
  (15, 8, 108, 5.00, 2),
  (16, 9, 32, 20.00, 2),
  (17, 10, 203, 4.00, 2),
  (18, 10, 204, 2.00, 1),
  (19, 10, 213, 12.00, 2),
  (20, 11, 115, 5.00, 1),
  (21, 12, 184, 20.00, 2),
  (22, 12, 189, 5.00, 2),
  (23, 12, 193, 4.00, 2),
  (24, 12, 190, 4.00, 3),
  (25, 13, 118, 5.00, 2),
  (26, 13, 131, 20.00, 1),
  (27, 14, 162, 20.00, 3),
  (28, 14, 172, 12.00, 2),
  (29, 15, 192, 5.00, 2),
  (30, 15, 191, 4.00, 2),
  (31, 15, 201, 5.00, 2),
  (32, 16, 68, 6.00, 1),
  (33, 16, 67, 12.00, 1),
  (34, 16, 54, 6.00, 1),
  (35, 17, 64, 5.00, 2),
  (36, 17, 42, 20.00, 2),
  (37, 18, 89, 4.00, 2),
  (38, 18, 74, 10.00, 3),
  (39, 18, 79, 12.00, 1),
  (40, 18, 88, 5.00, 2),
  (41, 19, 186, 2.00, 2),
  (42, 19, 197, 10.00, 2),
  (43, 20, 134, 5.00, 3),
  (44, 20, 37, 6.00, 2),
  (45, 20, 138, 20.00, 1),
  (46, 21, 50, 12.00, 2),
  (47, 21, 64, 4.00, 2),
  (48, 21, 42, 2.00, 3),
  (49, 21, 70, 4.00, 3),
  (50, 22, 152, 5.00, 2),
  (51, 22, 75, 12.00, 1),
  (52, 23, 212, 10.00, 2),
  (53, 23, 108, 2.00, 3),
  (54, 24, 123, 2.00, 1),
  (55, 24, 130, 10.00, 2),
  (56, 24, 102, 6.00, 3),
  (57, 24, 126, 5.00, 3),
  (58, 25, 206, 6.00, 2),
  (59, 25, 209, 4.00, 3),
  (60, 25, 107, 4.00, 1),
  (61, 25, 128, 5.00, 3),
  (62, 25, 211, 10.00, 2),
  (63, 26, 194, 5.00, 2),
  (64, 26, 192, 5.00, 1),
  (65, 27, 153, 20.00, 2),
  (66, 27, 133, 4.00, 2),
  (67, 28, 184, 20.00, 2),
  (68, 28, 196, 20.00, 2),
  (69, 28, 199, 2.00, 2),
  (70, 28, 198, 4.00, 3),
  (71, 29, 74, 6.00, 2),
  (72, 29, 88, 6.00, 1),
  (73, 29, 80, 10.00, 2),
  (74, 29, 79, 5.00, 2),
  (75, 29, 101, 12.00, 2),
  (76, 30, 185, 20.00, 3),
  (77, 31, 190, 20.00, 2),
  (78, 31, 184, 12.00, 2),
  (79, 31, 195, 2.00, 1),
  (80, 31, 189, 2.00, 1),
  (81, 32, 195, 6.00, 2),
  (82, 32, 187, 6.00, 2),
  (83, 32, 193, 2.00, 3),
  (84, 32, 199, 10.00, 2),
  (85, 32, 190, 20.00, 1),
  (86, 33, 132, 4.00, 3),
  (87, 33, 75, 20.00, 2),
  (88, 33, 140, 12.00, 3),
  (89, 33, 152, 20.00, 2),
  (90, 33, 158, 10.00, 2),
  (91, 34, 25, 5.00, 2),
  (92, 35, 204, 5.00, 3),
  (93, 35, 213, 5.00, 2),
  (94, 36, 203, 2.00, 2),
  (95, 36, 204, 4.00, 2),
  (96, 37, 140, 6.00, 1),
  (97, 38, 204, 20.00, 2),
  (98, 38, 203, 10.00, 2),
  (99, 38, 213, 20.00, 2),
  (100, 39, 82, 20.00, 2),
  (101, 39, 158, 6.00, 2),
  (102, 40, 121, 12.00, 2),
  (103, 40, 129, 5.00, 2),
  (104, 41, 38, 2.00, 3),
  (105, 41, 151, 10.00, 2),
  (106, 41, 134, 20.00, 1),
  (107, 42, 64, 10.00, 1),
  (108, 43, 167, 10.00, 1),
  (109, 43, 164, 4.00, 3),
  (110, 43, 162, 20.00, 1),
  (111, 43, 170, 6.00, 2),
  (112, 44, 90, 5.00, 2),
  (113, 44, 98, 6.00, 2),
  (114, 44, 101, 2.00, 2),
  (115, 44, 88, 2.00, 2),
  (116, 44, 100, 2.00, 1),
  (117, 45, 64, 5.00, 2);


-- ---------------------------------------------------------------------
--  STOCKTAKE 3 (approved, partial) with 60 counted parts
-- ---------------------------------------------------------------------
INSERT INTO stocktakes (stocktake_id, stocktake_date, scope, approver_id, status) OVERRIDING SYSTEM VALUE VALUES
  (3, '2026-10-31', 2, 2, 2);

INSERT INTO stocktake_items (
  stocktake_item_id, stocktake_id, part_id,
  system_quantity, counted_quantity, difference, explanation
) OVERRIDING SYSTEM VALUE VALUES
  (8, 3, 20, 16.00, 16.00, 0.00, NULL),
  (9, 3, 22, 7.00, 6.00, -1.00, 'Found on another shelf'),
  (10, 3, 23, 9.00, 9.00, 0.00, NULL),
  (11, 3, 26, 9.00, 9.00, 0.00, NULL),
  (12, 3, 27, 18.00, 18.00, 0.00, NULL),
  (13, 3, 30, 12.00, 12.00, 0.00, NULL),
  (14, 3, 35, 15.00, 15.00, 0.00, NULL),
  (15, 3, 38, 6.00, 6.00, 0.00, NULL),
  (16, 3, 39, 28.00, 28.00, 0.00, NULL),
  (17, 3, 40, 6.00, 6.00, 0.00, NULL),
  (18, 3, 41, 6.00, 6.00, 0.00, NULL),
  (19, 3, 42, 6.00, 4.00, -2.00, 'Damaged during handling'),
  (20, 3, 47, 23.00, 23.00, 0.00, NULL),
  (21, 3, 50, 12.00, 11.00, -1.00, 'Returned by mechanic without booking'),
  (22, 3, 51, 4.00, 5.00, 1.00, 'Unrecorded workshop usage'),
  (23, 3, 55, 15.00, 15.00, 0.00, NULL),
  (24, 3, 56, 5.00, 5.00, 0.00, NULL),
  (25, 3, 58, 12.00, 12.00, 0.00, NULL),
  (26, 3, 59, 33.00, 31.00, -2.00, 'Unrecorded workshop usage'),
  (27, 3, 62, 6.00, 4.00, -2.00, 'Delivery booked twice'),
  (28, 3, 64, 18.00, 18.00, 0.00, NULL),
  (29, 3, 66, 9.00, 9.00, 0.00, NULL),
  (30, 3, 68, 13.00, 13.00, 0.00, NULL),
  (31, 3, 69, 7.00, 7.00, 0.00, NULL),
  (32, 3, 77, 32.00, 32.00, 0.00, NULL),
  (33, 3, 78, 14.00, 14.00, 0.00, NULL),
  (34, 3, 81, 50.00, 50.00, 0.00, NULL),
  (35, 3, 82, 3.00, 3.00, 0.00, NULL),
  (36, 3, 85, 23.00, 23.00, 0.00, NULL),
  (37, 3, 86, 10.00, 10.00, 0.00, NULL),
  (38, 3, 97, 5.00, 5.00, 0.00, NULL),
  (39, 3, 101, 2.00, 2.00, 0.00, NULL),
  (40, 3, 102, 8.00, 8.00, 0.00, NULL),
  (41, 3, 103, 11.00, 11.00, 0.00, NULL),
  (42, 3, 107, 33.00, 33.00, 0.00, NULL),
  (43, 3, 111, 24.00, 25.00, 1.00, 'Unrecorded workshop usage'),
  (44, 3, 116, 18.00, 17.00, -1.00, 'Counting error in previous stocktake'),
  (45, 3, 118, 4.00, 4.00, 0.00, NULL),
  (46, 3, 121, 10.00, 10.00, 0.00, NULL),
  (47, 3, 122, 40.00, 40.00, 0.00, NULL),
  (48, 3, 124, 4.00, 3.00, -1.00, 'Damaged during handling'),
  (49, 3, 126, 4.00, 5.00, 1.00, 'Found on another shelf'),
  (50, 3, 129, 41.00, 41.00, 0.00, NULL),
  (51, 3, 133, 12.00, 12.00, 0.00, NULL),
  (52, 3, 134, 12.00, 12.00, 0.00, NULL),
  (53, 3, 146, 11.00, 11.00, 0.00, NULL),
  (54, 3, 148, 8.00, 8.00, 0.00, NULL),
  (55, 3, 149, 3.00, 3.00, 0.00, NULL),
  (56, 3, 157, 24.00, 22.00, -2.00, 'Counting error in previous stocktake'),
  (57, 3, 158, 6.00, 6.00, 0.00, NULL),
  (58, 3, 162, 15.00, 15.00, 0.00, NULL),
  (59, 3, 163, 33.00, 33.00, 0.00, NULL),
  (60, 3, 166, 10.00, 10.00, 0.00, NULL),
  (61, 3, 175, 20.00, 20.00, 0.00, NULL),
  (62, 3, 189, 3.00, 3.00, 0.00, NULL),
  (63, 3, 193, 24.50, 24.00, -0.50, 'Unrecorded workshop usage'),
  (64, 3, 200, 6.50, 6.50, 0.00, NULL),
  (65, 3, 207, 15.00, 15.00, 0.00, NULL),
  (66, 3, 212, 6.00, 4.00, -2.00, 'Unrecorded workshop usage'),
  (67, 3, 213, 16.50, 16.50, 0.00, NULL);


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
