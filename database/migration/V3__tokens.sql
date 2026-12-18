CREATE TABLE tokens (
  token_id           INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token              VARCHAR(255)   NOT NULL,
  expire_date        TIMESTAMPTZ    NOT NULL,
  create_date        TIMESTAMPTZ    NOT NULL,
  employee_id        INTEGER        REFERENCES employees(employee_id) NOT NULL,
  status             INTEGER        DEFAULT 2 NOT NULL,

  CONSTRAINT chk_tokens_status CHECK (status IN (1, 2))
);

COMMENT ON COLUMN tokens.status IS
  '1=Active, 2=Expired';
