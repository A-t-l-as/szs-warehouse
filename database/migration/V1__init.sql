--
-- chk = check;
-- uq  = unique;
-- operator ~ oznacza "spelnia wzorzec". Stosuje sie go w postgresie dla regexa;
-- operator <> oznacza != czyli rozne od;
-- 

CREATE TABLE dostawcy (
  id_dostawcy   INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nazwa         VARCHAR(150)   NOT NULL,
  nip           VARCHAR(10)       UNIQUE,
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

  CONSTRAINT chk_czesci_nr_kat_niepusty       CHECK (btrim(nr_katalogowy) <> ''),
  CONSTRAINT chk_czesci_nazwa_niepusta        CHECK (btrim(nazwa) <> ''),
  CONSTRAINT chk_czesci_kategoria_niepusta    CHECK (btrim(kategoria) <> ''),
  CONSTRAINT chk_czesci_producent_niepusty    CHECK (btrim(producent) <> ''),
  CONSTRAINT chk_czesci_jm_niepusta           CHECK (btrim(jednostka_miary) <> ''),

  CONSTRAINT chk_czesci_ilosc_nieujemna          CHECK (ilosc_aktualna >= 0),
  CONSTRAINT chk_czesci_poziom_min_nieujemny     CHECK (poziom_minimalny >= 0),
  CONSTRAINT chk_czesci_cena_zakupu_nieujemna    CHECK (cena_zakupu >= 0),
  CONSTRAINT chk_czesci_cena_sprzedazy_nieujemna CHECK (cena_sprzedazy >= 0),
  
  -- Dostepna / Wydana / Wymaga_uzupelnienia / Zarchiwizowana
  CONSTRAINT chk_czesci_status CHECK (status IN (1, 2, 3, 4))
);

COMMENT ON COLUMN czesci_materialy.status IS
  '1=Dostepna, 2=Wydana, 3=Wymaga uzupelnienia, 4=Zarchiwizowana';




CREATE TABLE wydania_czesci (
  id_wydania        INTEGER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_zlecenia       INTEGER        ,
  id_prac_odbiorca  INTEGER        ,
  id_magazyniera    INTEGER        ,
  data_wydania      TIMESTAMP      DEFAULT now() NOT NULL,
  typ_wydania       INTEGER        NOT NULL,
  status            INTEGER        DEFAULT 1 NOT NULL,
  uwagi             VARCHAR(255)   ,

  CONSTRAINT chk_wydania_typ                   CHECK (typ_wydania IN (1, 2)),
  CONSTRAINT chk_wydania_status                CHECK (status IN (1, 2, 3, 4)),
  CONSTRAINT chk_wydania_zlecenie_wymagane     CHECK (typ_wydania <> 1 OR id_zlecenia IS NOT NULL), 

  CONSTRAINT chk_wydania_osoby_przy_realizacji CHECK 
    (status NOT IN (2, 3) 
      OR (id_magazyniera IS NOT NULL AND id_prac_odbiorca IS NOT NULL))
);

COMMENT ON COLUMN wydania_czesci.typ_wydania IS
  '1=Do zlecenia serwisowego, 2=Dla sklepu motoryzacyjnego';

COMMENT ON COLUMN wydania_czesci.status IS
  '1=Zgloszone/w kompletacji, 2=Wydane czesciowo, 3=Wydane, 4=Anulowane';




CREATE TABLE pozycje_wydania (
  id_poz_wydania   INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_wydania       INTEGER         NOT NULL REFERENCES wydania_czesci(id_wydania),
  id_czesci        INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc            NUMERIC(10,2)   NOT NULL,

  CONSTRAINT chk_poz_wydania_ilosc_dodatnia CHECK (ilosc > 0),

  CONSTRAINT uq_poz_wydania_czesc UNIQUE (id_wydania, id_czesci)
);




CREATE TABLE zamowienia_zakupu (
  id_zamowienia        INTEGER     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_dostawcy          INTEGER     NOT NULL REFERENCES dostawcy(id_dostawcy),
  id_pracownika        INTEGER     NOT NULL,
  data_zgloszenia      TIMESTAMP   DEFAULT now() NOT NULL,
  data_oczek_dostawy   DATE        ,
  status               INTEGER     DEFAULT 1 NOT NULL,

  CONSTRAINT chk_zam_status       CHECK (status IN (1, 2, 3, 4, 5)),
  CONSTRAINT chk_zam_data_dostawy CHECK 
    (data_oczek_dostawy IS NULL OR data_oczek_dostawy >= data_zgloszenia::date)
);

COMMENT ON COLUMN zamowienia_zakupu.status IS
  '1=Zgloszone, 2=Zatwierdzone, 3=Przyjete czesciowo, 4=Zrealizowane, 5=Odrzucone/anulowane';



CREATE TABLE pozycje_zamowienia (
  id_poz_zam         INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_zamowienia      INTEGER         NOT NULL REFERENCES zamowienia_zakupu(id_zamowienia),
  id_czesci          INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc_zamawiania   NUMERIC(10,2)   NOT NULL,
  priorytet          INTEGER         DEFAULT 2 NOT NULL,

  CONSTRAINT chk_poz_zam_ilosc_dodatnia CHECK (ilosc_zamawiania > 0),
  CONSTRAINT chk_poz_zam_priorytet      CHECK (priorytet IN (1, 2, 3)),

  CONSTRAINT uq_poz_zam_czesc UNIQUE (id_zamowienia, id_czesci)
);

COMMENT ON COLUMN pozycje_zamowienia.priorytet IS 
  '1=Niski, 2=Normalny, 3=Pilny';




CREATE TABLE inwentaryzacje (
  id_inwentaryzacji          INTEGER   GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  data                       DATE      DEFAULT current_date NOT NULL,
  zakres                     INTEGER   NOT NULL,
  id_prac_zatwierdzajacego   INTEGER   ,
  status                     INTEGER   DEFAULT 1 NOT NULL,

  CONSTRAINT chk_inw_zakres         CHECK (zakres IN (1, 2)),
  CONSTRAINT chk_inw_status         CHECK (status IN (1, 2)),
  CONSTRAINT chk_inw_zatwierdzajacy CHECK (status <> 2 OR id_prac_zatwierdzajacego IS NOT NULL) 
);

COMMENT ON COLUMN inwentaryzacje.zakres IS 
  '1=Pelna, 2=Czesciowa';

COMMENT ON COLUMN inwentaryzacje.status IS
  '1=Wersja robocza, 2=Zatwierdzona';




CREATE TABLE pozycje_inwentaryzacji (
  id_poz_inw          INTEGER         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_inwentaryzacji   INTEGER         NOT NULL REFERENCES inwentaryzacje(id_inwentaryzacji),
  id_czesci           INTEGER         NOT NULL REFERENCES czesci_materialy(id_czesci),
  ilosc_systemowa     NUMERIC(10,2)   NOT NULL,
  ilosc_rzeczywista   NUMERIC(10,2)   NOT NULL,
  roznica             NUMERIC(10,2)   NOT NULL,
  wyjasnienie         VARCHAR(255)    ,

  CONSTRAINT chk_poz_inw_ilosc_sys_nieujemna   CHECK (ilosc_systemowa >= 0),
  CONSTRAINT chk_poz_inw_ilosc_rzecz_nieujemna CHECK (ilosc_rzeczywista >= 0),
  CONSTRAINT chk_poz_inw_roznica               CHECK (roznica = ilosc_rzeczywista - ilosc_systemowa),
  
  CONSTRAINT uq_poz_inw_czesc UNIQUE (id_inwentaryzacji, id_czesci)
);



