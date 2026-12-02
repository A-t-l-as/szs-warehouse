--
-- chk = check;
-- uq  = unique;
-- operator ~ oznacza "spelnia wzorzec". Stosuje sie go w postgresie dla regexa;
-- operator <> oznacza != czyli rozne od;
-- 


CREATE TABLE dostawcy (
  id_dostawcy   INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nazwa         VARCHAR(150)   NOT NULL,
  nip           CHAR(10)       UNIQUE,
  adres         VARCHAR(200)   ,
  telefon       VARCHAR(20)    ,
  email         VARCHAR(120)   ,

  CONSTRAINT chk_dostawcy_nazwa_niepusta CHECK (btrim(nazwa) <> ''),
  CONSTRAINT chk_dostawcy_nip_format     CHECK (nip ~ '^[0-9]{10}$'),
  CONSTRAINT chk_dostawcy_email_format   CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  CONSTRAINT chk_dostawcy_telefon_format CHECK (telefon ~ '^\+?[0-9 ()-]{7,20}$')
);

CREATE TABLE czesci_materialy (
  id_czesci          INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nr_katalogowy      VARCHAR(60)     NOT NULL UNIQUE,
  nazwa              VARCHAR(150)    NOT NULL,
  kategoria          VARCHAR(80)     NOT NULL,
  producent          VARCHAR(100)    NOT NULL,
  lokalizacja        VARCHAR(50)     ,
  ilosc_aktualna     NUMERIC(10,2)   NOT NULL,
  jednostka_miary    VARCHAR(15)     NOT NULL,
  poziom_minimalny   NUMERIC(10,2)   NOT NULL,
  cena_zakupu        NUMERIC(10,2)   NOT NULL,
  cena_sprzedazy     NUMERIC(10,2)   NOT NULL,
  id_dostawcy        INTEGER         NOT NULL REFERENCES dostawcy(id_dostawcy),
  status             INTEGER         NOT NULL,

  CONSTRAINT chk_czesci_nr_kat_niepusty CHECK (btrim(nr_katalogowy) <> '')
);

CREATE TABLE wydania_czesci (
  id_wydania        INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_zlecenia       INTEGER        ,
  id_prac_odbiorca  INTEGER        ,
  id_magazyniera    INTEGER        ,
  data_wydania      TIMESTAMP      NOT NULL,
  typ_wydania       INTEGER        NOT NULL,
  status            INTEGER        NOT NULL,
  uwagi             VARCHAR(255)   
);

CREATE TABLE pozycje_wydania (
  id_poz_wydania   INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_wydania       INTEGER         NOT NULL REFERENCES wydania_czesci(id_wydania),
  id_czesci        INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc            NUMERIC(10,2)   NOT NULL
);


CREATE TABLE zamowienia_zakupu (
  id_zamowienia        INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_dostawcy          INTEGER     NOT NULL REFERENCES dostawcy(id_dostawcy),
  id_pracownika        INTEGER     NOT NULL,
  data_zgloszenia      TIMESTAMP   NOT NULL,
  data_oczek_dostawy   DATE        ,
  status               INTEGER     NOT NULL
);


CREATE TABLE pozycje_zamowienia (
  id_poz_zam         INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_zamowienia      INTEGER         NOT NULL REFERENCES zamowienia_zakupu(id_zamowienia),
  id_czesci          INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc_zamawiania   NUMERIC(10,2)   NOT NULL,
  priorytet          INTEGER         NOT NULL 
);

CREATE TABLE inwentaryzacje (
  id_inwentaryzacji          INTEGER   GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  data                       DATE      NOT NULL,
  zakres                     INTEGER   NOT NULL,
  id_prac_zatwierdzajacego   INTEGER   NOT NULL,
  status                     INTEGER   NOT NULL
);

CREATE TABLE pozycje_inwentaryzacji (
  id_poz_inw          INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_inwentaryzacji   INTEGER         NOT NULL REFERENCES inwentaryzacje(id_inwentaryzacji),
  id_czesci           INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc_systemowa     NUMERIC(10,2)   NOT NULL,
  ilosc_rzeczywista   NUMERIC(10,2)   NOT NULL,
  roznica             NUMERIC(10,2)   NOT NULL,
  wyjasnienie         VARCHAR(255)    
);



