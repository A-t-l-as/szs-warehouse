CREATE TABLE tokens (
  id_token           INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token              VARCHAR(255)   NOT NULL,
  expire_date        TIMESTAMPTZ    NOT NULL,
  create_date        TIMESTAMPTZ    NOT NULL,
  id_pracownika      INTEGER        REFERENCES pracownicy(id_pracownika) NOT NULL,
  status             INTEGER        DEFAULT 2 NOT NULL,

  CONSTRAINT chk_tokens_status CHECK (status IN (1, 2))
);

COMMENT ON COLUMN tokens.status IS
  '1=Active, 2=Expired';
