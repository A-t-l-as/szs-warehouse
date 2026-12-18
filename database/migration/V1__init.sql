--
-- chk = check;
-- uq  = unique;
-- operator ~ means "matches the pattern". PostgreSQL uses it for regular expressions;
-- operator <> means != (not equal);
--

CREATE TABLE suppliers (
  supplier_id   INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name          VARCHAR(150)   NOT NULL,
  tax_id        VARCHAR(10)    UNIQUE,
  address       VARCHAR(200)   ,
  phone         VARCHAR(20)    ,
  email         VARCHAR(120)   ,

  CONSTRAINT chk_suppliers_name_not_empty CHECK (btrim(name) <> ''),
  CONSTRAINT chk_suppliers_tax_id_format  CHECK (tax_id ~ '^[0-9]{10}$'),
  CONSTRAINT chk_suppliers_email_format   CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  CONSTRAINT chk_suppliers_phone_format   CHECK (phone ~ '^\+?[0-9 ()-]{7,20}$')
);

COMMENT ON COLUMN suppliers.tax_id IS
  'Polish tax identification number (NIP), 10 digits';



CREATE TABLE parts (
  part_id            INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  catalog_number     VARCHAR(60)     NOT NULL UNIQUE,
  name               VARCHAR(150)    NOT NULL,
  category           VARCHAR(80)     NOT NULL,
  manufacturer       VARCHAR(100)    NOT NULL,
  location           VARCHAR(50)     ,
  current_quantity   NUMERIC(10,2)   NOT NULL,
  unit               VARCHAR(15)     NOT NULL,
  minimum_level      NUMERIC(10,2)   NOT NULL,
  purchase_price     NUMERIC(10,2)   NOT NULL,
  sale_price         NUMERIC(10,2)   NOT NULL,
  supplier_id        INTEGER         NOT NULL REFERENCES suppliers(supplier_id),
  status             INTEGER         NOT NULL,

  CONSTRAINT chk_parts_catalog_number_not_empty CHECK (btrim(catalog_number) <> ''),
  CONSTRAINT chk_parts_name_not_empty           CHECK (btrim(name) <> ''),
  CONSTRAINT chk_parts_category_not_empty       CHECK (btrim(category) <> ''),
  CONSTRAINT chk_parts_manufacturer_not_empty   CHECK (btrim(manufacturer) <> ''),
  CONSTRAINT chk_parts_unit_not_empty           CHECK (btrim(unit) <> ''),

  CONSTRAINT chk_parts_quantity_non_negative       CHECK (current_quantity >= 0),
  CONSTRAINT chk_parts_minimum_level_non_negative  CHECK (minimum_level >= 0),
  CONSTRAINT chk_parts_purchase_price_non_negative CHECK (purchase_price >= 0),
  CONSTRAINT chk_parts_sale_price_non_negative     CHECK (sale_price >= 0),

  -- Available / Issued / Needs restocking / Archived
  CONSTRAINT chk_parts_status CHECK (status IN (1, 2, 3, 4))
);

COMMENT ON COLUMN parts.status IS
  '1=Available, 2=Issued, 3=Needs restocking, 4=Archived';




CREATE TABLE part_issues (
  issue_id                INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_order_id        INTEGER        ,
  recipient_employee_id   INTEGER        ,
  storekeeper_id          INTEGER        ,
  issued_at               TIMESTAMP      DEFAULT now() NOT NULL,
  issue_type              INTEGER        NOT NULL,
  status                  INTEGER        DEFAULT 1 NOT NULL,
  notes                   VARCHAR(255)   ,

  CONSTRAINT chk_part_issues_type                   CHECK (issue_type IN (1, 2)),
  CONSTRAINT chk_part_issues_status                 CHECK (status IN (1, 2, 3, 4)),
  CONSTRAINT chk_part_issues_service_order_required CHECK (issue_type <> 1 OR service_order_id IS NOT NULL),

  CONSTRAINT chk_part_issues_people_when_issued CHECK
    (status NOT IN (2, 3)
      OR (storekeeper_id IS NOT NULL AND recipient_employee_id IS NOT NULL))
);

COMMENT ON COLUMN part_issues.issue_type IS
  '1=For a service order, 2=For the auto parts shop';

COMMENT ON COLUMN part_issues.status IS
  '1=Requested/being picked, 2=Partially issued, 3=Issued, 4=Cancelled';




CREATE TABLE part_issue_items (
  issue_item_id   INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  issue_id        INTEGER         NOT NULL REFERENCES part_issues(issue_id),
  part_id         INTEGER         NOT NULL REFERENCES parts(part_id),
  quantity        NUMERIC(10,2)   NOT NULL,

  CONSTRAINT chk_part_issue_items_quantity_positive CHECK (quantity > 0),

  CONSTRAINT uq_part_issue_items_part UNIQUE (issue_id, part_id)
);




CREATE TABLE purchase_orders (
  order_id                 INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  supplier_id              INTEGER     NOT NULL REFERENCES suppliers(supplier_id),
  employee_id              INTEGER     NOT NULL,
  requested_at             TIMESTAMP   DEFAULT now() NOT NULL,
  expected_delivery_date   DATE        ,
  status                   INTEGER     DEFAULT 1 NOT NULL,

  CONSTRAINT chk_purchase_orders_status        CHECK (status IN (1, 2, 3, 4, 5)),
  CONSTRAINT chk_purchase_orders_delivery_date CHECK
    (expected_delivery_date IS NULL OR expected_delivery_date >= requested_at::date)
);

COMMENT ON COLUMN purchase_orders.status IS
  '1=Submitted, 2=Approved, 3=Partially received, 4=Completed, 5=Rejected/cancelled';



CREATE TABLE purchase_order_items (
  order_item_id   INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id        INTEGER         NOT NULL REFERENCES purchase_orders(order_id),
  part_id         INTEGER         NOT NULL REFERENCES parts(part_id),
  quantity        NUMERIC(10,2)   NOT NULL,
  priority        INTEGER         DEFAULT 2 NOT NULL,

  CONSTRAINT chk_purchase_order_items_quantity_positive CHECK (quantity > 0),
  CONSTRAINT chk_purchase_order_items_priority          CHECK (priority IN (1, 2, 3)),

  CONSTRAINT uq_purchase_order_items_part UNIQUE (order_id, part_id)
);

COMMENT ON COLUMN purchase_order_items.priority IS
  '1=Low, 2=Normal, 3=Urgent';




CREATE TABLE stocktakes (
  stocktake_id     INTEGER   GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  stocktake_date   DATE      DEFAULT current_date NOT NULL,
  scope            INTEGER   NOT NULL,
  approver_id      INTEGER   ,
  status           INTEGER   DEFAULT 1 NOT NULL,

  CONSTRAINT chk_stocktakes_scope    CHECK (scope IN (1, 2)),
  CONSTRAINT chk_stocktakes_status   CHECK (status IN (1, 2)),
  CONSTRAINT chk_stocktakes_approver CHECK (status <> 2 OR approver_id IS NOT NULL)
);

COMMENT ON COLUMN stocktakes.scope IS
  '1=Full, 2=Partial';

COMMENT ON COLUMN stocktakes.status IS
  '1=Draft, 2=Approved';




CREATE TABLE stocktake_items (
  stocktake_item_id   INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  stocktake_id        INTEGER         NOT NULL REFERENCES stocktakes(stocktake_id),
  part_id             INTEGER         NOT NULL REFERENCES parts(part_id),
  system_quantity     NUMERIC(10,2)   NOT NULL,
  counted_quantity    NUMERIC(10,2)   NOT NULL,
  difference          NUMERIC(10,2)   NOT NULL,
  explanation         VARCHAR(255)    ,

  CONSTRAINT chk_stocktake_items_system_qty_non_negative  CHECK (system_quantity >= 0),
  CONSTRAINT chk_stocktake_items_counted_qty_non_negative CHECK (counted_quantity >= 0),
  CONSTRAINT chk_stocktake_items_difference               CHECK (difference = counted_quantity - system_quantity),

  CONSTRAINT uq_stocktake_items_part UNIQUE (stocktake_id, part_id)
);
