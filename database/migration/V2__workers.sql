CREATE TABLE dzialy (
  id_dzialu      INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nazwa_dzialu   VARCHAR(100)   ,
  opis           VARCHAR(255)
);

CREATE TABLE pracownicy (
  id_pracownika      INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  imie               VARCHAR(60)    NOT NULL,
  nazwisko           VARCHAR(80)    NOT NULL,
  pesel              CHAR(11)       UNIQUE,
  data_urodzenia     DATE           NOT NULL,
  adres              VARCHAR(200)   NOT NULL,
  telefon            VARCHAR(20)    NOT NULL,
  email              VARCHAR(120)   NOT NULL UNIQUE,
  haslo_hash         VARCHAR(255)   NOT NULL,
  haslo_salt         BYTEA          NOT NULL,
  rola               INTEGER        NOT NULL,
  nr_konta           VARCHAR(34)    ,
  id_dzialu          INTEGER        NOT NULL REFERENCES dzialy(id_dzialu),
  stanowisko         VARCHAR(100)   NOT NULL,
  data_zatrudnienia  DATE           NOT NULL,
  wymiar_etatu       NUMERIC(3,2)   NOT NULL,
  data_rozwiazania   DATE           ,
  status             INTEGER        DEFAULT 1 NOT NULL,

  CONSTRAINT chk_prac_imie_niepuste     CHECK (btrim(imie) <> ''),
  CONSTRAINT chk_prac_nazwisko_niepuste CHECK (btrim(nazwisko) <> ''),
  CONSTRAINT chk_prac_pesel_format      CHECK (pesel ~ '^[0-9]{11}$'),
  CONSTRAINT chk_prac_email_format      CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  CONSTRAINT chk_prac_telefon_format    CHECK (telefon ~ '^\+?[0-9 ()-]{7,20}$'),
  CONSTRAINT chk_prac_etat              CHECK (wymiar_etatu > 0 AND wymiar_etatu <= 1),
  CONSTRAINT chk_prac_data_rozwiazania  CHECK (data_rozwiazania >= data_zatrudnienia),
  CONSTRAINT chk_prac_rola              CHECK (rola IN (1, 2, 3, 4)),
  CONSTRAINT chk_prac_status            CHECK (status IN (1, 2, 3))
);

COMMENT ON COLUMN pracownicy.email IS
  'Sluzy jako login';

COMMENT ON COLUMN pracownicy.rola IS
  '1=Magazynier, 2=Mechanik, 3=Kierownik, 4=Administrator';

COMMENT ON COLUMN pracownicy.status IS
  '1=Aktywny, 2=Zawieszony, 3=Zwolniony';

ALTER TABLE wydania_czesci
  ADD CONSTRAINT fk_wydania_odbiorca
      FOREIGN KEY (id_prac_odbiorca) REFERENCES pracownicy(id_pracownika),
  ADD CONSTRAINT fk_wydania_magazynier
      FOREIGN KEY (id_magazyniera) REFERENCES pracownicy(id_pracownika);

ALTER TABLE zamowienia_zakupu
  ADD CONSTRAINT fk_zam_pracownik
      FOREIGN KEY (id_pracownika) REFERENCES pracownicy(id_pracownika);

ALTER TABLE inwentaryzacje
  ADD CONSTRAINT fk_inw_zatwierdzajacy
      FOREIGN KEY (id_prac_zatwierdzajacego) REFERENCES pracownicy(id_pracownika);
