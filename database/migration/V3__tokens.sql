CREATE TABLE tokens (
  id_token           INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  token              VARCHAR(255)   NOT NULL,
  id_pracownika      INTEGER        REFERENCES pracownicy(id_pracownika),
  status             INTEGER        DEFAULT 1 NOT NULL,

  CONSTRAINT chk_tokens_status CHECK (status IN (1, 2))
);

COMMENT ON COLUMN tokens.status IS
  '1=Active, 2=Expired';
