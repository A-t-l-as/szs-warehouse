CREATE TABLE departments (
  department_id   INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name            VARCHAR(100)   ,
  description     VARCHAR(255)
);

CREATE TABLE employees (
  employee_id          INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  first_name           VARCHAR(60)    NOT NULL,
  last_name            VARCHAR(80)    NOT NULL,
  pesel                CHAR(11)       NOT NULL UNIQUE,
  birth_date           DATE           NOT NULL,
  address              VARCHAR(200)   NOT NULL,
  phone                VARCHAR(20)    NOT NULL,
  email                VARCHAR(120)   NOT NULL UNIQUE,
  password_hash        VARCHAR(255)   NOT NULL,
  password_salt        BYTEA          NOT NULL,
  role                 INTEGER        ,
  bank_account_number  VARCHAR(34)    ,
  department_id        INTEGER        REFERENCES departments(department_id),
  job_title            VARCHAR(100)   ,
  hire_date            DATE           ,
  employment_fraction  NUMERIC(3,2)   ,
  termination_date     DATE           ,
  status               INTEGER        DEFAULT 1 NOT NULL,

  CONSTRAINT chk_employees_first_name_not_empty CHECK (btrim(first_name) <> ''),
  CONSTRAINT chk_employees_last_name_not_empty  CHECK (btrim(last_name) <> ''),
  CONSTRAINT chk_employees_pesel_format         CHECK (pesel ~ '^[0-9]{11}$'),
  CONSTRAINT chk_employees_email_format         CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  CONSTRAINT chk_employees_phone_format         CHECK (phone ~ '^\+?[0-9 ()-]{7,20}$'),
  CONSTRAINT chk_employees_employment_fraction  CHECK (employment_fraction > 0 AND employment_fraction <= 1),
  CONSTRAINT chk_employees_termination_date     CHECK (termination_date >= hire_date),
  CONSTRAINT chk_employees_role                 CHECK (role IN (1, 2, 3, 4)),
  CONSTRAINT chk_employees_status               CHECK (status IN (1, 2, 3, 4))
);

COMMENT ON COLUMN employees.pesel IS
  'Polish national identification number (PESEL), 11 digits';

COMMENT ON COLUMN employees.email IS
  'Used as the login';

COMMENT ON COLUMN employees.employment_fraction IS
  'Part of a full-time job, e.g. 1.00 = full time, 0.50 = half time';

COMMENT ON COLUMN employees.role IS
  '1=Storekeeper, 2=Mechanic, 3=Manager, 4=Administrator';

COMMENT ON COLUMN employees.status IS
  '1=New, 2=Active, 3=Suspended, 4=Terminated';

ALTER TABLE part_issues
  ADD CONSTRAINT fk_part_issues_recipient
      FOREIGN KEY (recipient_employee_id) REFERENCES employees(employee_id),
  ADD CONSTRAINT fk_part_issues_storekeeper
      FOREIGN KEY (storekeeper_id) REFERENCES employees(employee_id);

ALTER TABLE purchase_orders
  ADD CONSTRAINT fk_purchase_orders_employee
      FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

ALTER TABLE stocktakes
  ADD CONSTRAINT fk_stocktakes_approver
      FOREIGN KEY (approver_id) REFERENCES employees(employee_id);
