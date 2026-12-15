-- =====================================================================
--  DANE TESTOWE (tylko do developmentu!)
--
--  Ten plik NIE jest migracja Flywaya i nie lezy w database/migration,
--  wiec nigdy nie uruchomi sie sam. Odpalasz go recznie, z folderu
--  build/docker, gdy kontenery dzialaja:
--
--    sudo docker compose exec -T db psql -U dev -d dev_db -v ON_ERROR_STOP=1 < ../../database/seed/dev_seed.sql
--
--  UWAGA: na poczatku plik CZYSCI wszystkie tabele aplikacji (TRUNCATE),
--  zeby mozna go bylo uruchamiac wielokrotnie i zawsze miec te same dane.
--  Tabela flyway_schema_history nie jest ruszana.
--
--  Konta testowe (haslo dla wszystkich: Haslo123!).
--  E-maile sa w bazie WIELKIMI LITERAMI, bo AuthController robi
--  toUpperCase() przy rejestracji i logowaniu. Logujac sie mozesz
--  wpisac je dowolnie (np. malymi literami):
--    admin@szs.example.com            - Administrator
--    anna.kierownik@szs.example.com   - Kierownik
--    piotr.magazyn@szs.example.com    - Magazynier
--    ewa.magazyn@szs.example.com      - Magazynier
--    marek.mechanik@szs.example.com   - Mechanik
--    tomasz.mechanik@szs.example.com  - Mechanik
--
--  ID wpisujemy recznie (OVERRIDING SYSTEM VALUE), zeby dane byly
--  przewidywalne - np. dostawca o id 1 to zawsze "Auto-Czesci Kowalski".
--  Na koncu pliku liczniki ID sa przestawiane za ostatni wpis, zeby
--  kolejne INSERT-y z aplikacji nie trafily na zajete numery.
-- =====================================================================

BEGIN;

TRUNCATE TABLE
  tokens,
  pozycje_inwentaryzacji, inwentaryzacje,
  pozycje_zamowienia, zamowienia_zakupu,
  pozycje_wydania, wydania_czesci,
  czesci_materialy, dostawcy,
  pracownicy, dzialy
RESTART IDENTITY CASCADE;


-- ---------------------------------------------------------------------
--  DZIALY
-- ---------------------------------------------------------------------
INSERT INTO dzialy (id_dzialu, nazwa_dzialu, opis) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Magazyn',             'Przyjecia i wydania czesci, inwentaryzacje'),
  (2, 'Serwis mechaniczny',  'Naprawy i przeglady pojazdow'),
  (3, 'Administracja',       'Zarzadzanie systemem i personelem');


-- ---------------------------------------------------------------------
--  PRACOWNICY
--  rola:   1=Magazynier, 2=Mechanik, 3=Kierownik, 4=Administrator
--  status: 1=Nowy, 2=Aktywny, 3=Zawieszony, 4=Zwolniony
--  haslo_hash / haslo_salt = Argon2id hasla "Haslo123!" z tymi samymi
--  parametrami co w AuthService (t=2, m=66536 KB, p=1, 189 bajtow).
-- ---------------------------------------------------------------------
INSERT INTO pracownicy (
  id_pracownika, imie, nazwisko, pesel, data_urodzenia, adres, telefon, email,
  haslo_hash, haslo_salt, rola, nr_konta, id_dzialu, stanowisko,
  data_zatrudnienia, wymiar_etatu, data_rozwiazania, status
) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Adam', 'Nowak', '85031412347', '1985-03-14',
   'ul. Polna 12, 00-001 Warszawa', '+48 600 100 001', 'ADMIN@SZS.EXAMPLE.COM',
   'NuCHAKoJ4q201wYxJjqmavDs4qfZaupwOibeEtxgNk8qe3TlzbatPwZV1dapKhUKdJQXybnaZLpV7wFInNlWSIUjh7fF7Umgi7L9X38mO+boZqR5V7065ycsTdD9f/uX5Ne7FCMgALpprQhRNTWRk4iwdFPz4OjdasUXFrrP/hBoTI206QP8EQ4LJ3QiogR9bvYq1tU5/cj3i027sGb1cpSvadOoSkPYQXSBkpk5CcsMOt16XEm4ObsaFaGz',
   '\x505ce37f7c97c4762d868f0fd2b294a1',
   4, 'PL61109010140000071219812874', 3, 'Administrator systemu',
   '2020-01-02', 1.00, NULL, 2),

  (2, 'Anna', 'Wisniewska', '79110256784', '1979-11-02',
   'ul. Lipowa 5/3, 00-002 Warszawa', '+48 600 100 002', 'ANNA.KIEROWNIK@SZS.EXAMPLE.COM',
   'Smbubrx2AuXRwzU+bLWv4ZZ8gw1RZK1qyjlB1qWn/lbvRBZbm7ElA/tkuK5wjW+uZLfiiBmHqyKhZSzREqskwgIJRdOe2Psr2du4ddFiK03HC8zm2iq9HxXaZz7giPPjpFedru374q97MdMgyvXbKGVmCzfXEhRa6kUSjqtLPFLqhaqK+gRnOfccLU+106YD+boz6VGDpLSjXnvaPScYSNNAVoxI4ZM38EJmczjWi1RBrE5p4seKKNt/Msao',
   '\xeb7a4463e7957d7ea81ecb6f73030a62',
   3, 'PL27114020040000300201355387', 1, 'Kierownik magazynu',
   '2018-05-15', 1.00, NULL, 2),

  (3, 'Piotr', 'Zielinski', '92062143216', '1992-06-21',
   'ul. Klonowa 8, 00-003 Warszawa', '+48 600 100 003', 'PIOTR.MAGAZYN@SZS.EXAMPLE.COM',
   '/ZwEX86o1/H8Wdw0lhvluzU81THfp8nPdZsG94MXGYlQ0F8+rXc/MSMQG0sx1cOPz9Ki+dSKagV/0HztCHDbl0lK/xOCsBnijB4/sUm8akC9WwBOYAJKwVt9i1DuM8A4rYJ0WQI9NNsIHYwLWepanU1dXwlPldLEmUgbMoGsJndHAfuqJDBY00a0CR4XmNFqC1UB7sUN6HtBiL7j6WMh0tu3DKBYf8sPDzlU6RRwYPjKlbnhAfiX88WZaANI',
   '\x2e740ce029ed910b00520b51d4ebd2db',
   1, NULL, 1, 'Magazynier',
   '2021-09-01', 1.00, NULL, 2),

  (4, 'Ewa', 'Kaminska', '01210924687', '2001-01-09',
   'ul. Brzozowa 21, 00-004 Warszawa', '+48 600 100 004', 'EWA.MAGAZYN@SZS.EXAMPLE.COM',
   'gBfwbF+P7M460C8xRI9uVHetQATObdCBoZaNRH1zSw42kySQaUutAnBrQO0mtqXcl9TlBi9+ExcAoLiY22BisQac2WFvGIuZ+eQUh1mpUMLVOaUpxwjPTYxh+cPw/6EYORzDNzjRM0fRlHQ/4ShiUu/2da/61kWA1q4jltINJSf1hiEvHDzceBUgD7qWB+DiePLGeKHVHLUJbt/Fsi0AZObWdXmbE2v8abvXpCvOIfkVoXKldxSnS3E45ss3',
   '\xd343cf16423473dc0e2477bc44010e5e',
   1, NULL, 1, 'Magazynier',
   '2024-03-01', 0.50, NULL, 2),

  (5, 'Marek', 'Lewandowski', '88083013573', '1988-08-30',
   'ul. Debowa 3, 00-005 Warszawa', '+48 600 100 005', 'MAREK.MECHANIK@SZS.EXAMPLE.COM',
   '291W7crssRo8eMsWqs6FyYVWLvo9nbUYJ3AXH3CnE05/H0dsaCxC3AmpsWVaGF43Nq63Q77CtgZlLj9LUN+SLkdWeOER8NA5iQveXZu70LnOI/ZwBfcYfl9Pxm7xQpgPu2+Zqi0ZX0X7o4pBpHMrdpIWKEBIoQCLQBJypxXDiwSTCLovQiBVjVT4ZZnMxzynYiEXyYFLhLCAM+lYAb/QRLSL+O0owlkRVbcl4ugT7r05WG9hpBA+PQR5efCI',
   '\x6455f5b2011f8736e08a5d506203b43e',
   2, NULL, 2, 'Mechanik samochodowy',
   '2019-02-11', 1.00, NULL, 2),

  (6, 'Tomasz', 'Wojcik', '95041797538', '1995-04-17',
   'ul. Sosnowa 14, 00-006 Warszawa', '+48 600 100 006', 'TOMASZ.MECHANIK@SZS.EXAMPLE.COM',
   'E8xElh2c/NDhiQSZn3kv/WiIrOw1nU81HRMdEedsG/NX0odlGxatR/6x78wsEN5NPvdEdjvZYJdcFhPvbiQ4UKeCQphLUDD4SBIhN66k22EK7b8EiODhbLpLs5BeniZ7of/JUYkRjAd6fvg8RFHVS1W3COIzHYopA3Q0T6XblkCrYlF6Q6jIITqwOzb1L0U30MZHj7LFfXOxH5zUFZ6hURM5kncbiv0J2OTlYDcVTPLlWdVppiaHV7Uvbwsc',
   '\xeb90e3a6f12b7991a23476be6f8bf730',
   2, NULL, 2, 'Mechanik samochodowy',
   '2022-07-04', 1.00, NULL, 2);


-- ---------------------------------------------------------------------
--  DOSTAWCY  (NIP-y maja poprawna cyfre kontrolna, ale sa zmyslone)
-- ---------------------------------------------------------------------
INSERT INTO dostawcy (id_dostawcy, nazwa, nip, adres, telefon, email) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Auto-Czesci Kowalski Sp. z o.o.', '5261048379', 'ul. Przemyslowa 10, 02-001 Warszawa', '+48 22 111 22 33', 'zamowienia@kowalski.example.com'),
  (2, 'Hurtownia Motoryzacyjna Polmot',   '7792135600', 'ul. Fabryczna 4, 60-001 Poznan',      '+48 61 222 33 44', 'biuro@polmot.example.com'),
  (3, 'Oleje i Smary Lubrix',             '1180034170', 'al. Krakowska 120, 02-180 Warszawa',  '+48 22 333 44 55', 'sprzedaz@lubrix.example.com'),
  (4, 'Elektro-Car Hurt',                 '9510823461', 'ul. Okrezna 7, 31-001 Krakow',        '+48 12 444 55 66', 'kontakt@elektrocar.example.com'),
  (5, 'Opony i Felgi Gumex',              '6345021983', NULL,                                  NULL,               NULL);


-- ---------------------------------------------------------------------
--  CZESCI I MATERIALY
--  status: 1=Dostepna, 2=Wydana, 3=Wymaga uzupelnienia, 4=Zarchiwizowana
--  Czesci 4, 9 i 12 sa ponizej poziomu minimalnego (status 3)
--  - przydadza sie do testowania alertow "trzeba zamowic".
-- ---------------------------------------------------------------------
INSERT INTO czesci_materialy (
  id_czesci, nr_katalogowy, nazwa, kategoria, producent, lokalizacja,
  ilosc_aktualna, jednostka_miary, poziom_minimalny, cena_zakupu, cena_sprzedazy,
  id_dostawcy, status
) OVERRIDING SYSTEM VALUE VALUES
  ( 1, 'OC 90',        'Filtr oleju',                         'Filtry',                     'Knecht',  'A-01-1', 24.00, 'szt', 10.00,  18.50,  29.99, 1, 1),
  ( 2, 'LX 1780/3',    'Filtr powietrza',                     'Filtry',                     'Mahle',   'A-01-2', 15.00, 'szt',  8.00,  32.00,  49.99, 1, 1),
  ( 3, 'CUK 2939',     'Filtr kabinowy z weglem aktywnym',    'Filtry',                     'Mann',    'A-01-3', 12.00, 'szt',  6.00,  41.00,  64.99, 2, 1),
  ( 4, 'PE 816/3',     'Filtr paliwa',                        'Filtry',                     'Knecht',  'A-01-4',  3.00, 'szt',  6.00,  55.00,  84.99, 1, 3),
  ( 5, '0 986 494 524','Klocki hamulcowe przod (komplet)',    'Hamulce',                    'Bosch',   'B-02-1',  8.00, 'kpl',  4.00, 119.00, 179.00, 2, 1),
  ( 6, '09.A425.11',   'Tarcza hamulcowa przod',              'Hamulce',                    'Brembo',  'B-02-2', 10.00, 'szt',  4.00, 145.00, 219.00, 2, 1),
  ( 7, 'DOT4-1L',      'Plyn hamulcowy DOT 4',                'Oleje i plyny',              'ATE',     'C-03-1', 18.00, 'l',    10.00,  24.00,  39.99, 3, 1),
  ( 8, '5W30-C3-5L',   'Olej silnikowy 5W-30 C3 (5 l)',       'Oleje i plyny',              'Castrol', 'C-03-2', 14.00, 'szt',  6.00, 139.00, 199.00, 3, 1),
  ( 9, 'G12-1L',       'Plyn chlodniczy G12++ koncentrat',    'Oleje i plyny',              'Febi',    'C-03-3',  2.50, 'l',     8.00,  21.00,  34.99, 3, 3),
  (10, 'FR7DC+',       'Swieca zaplonowa',                    'Elektryka',                  'Bosch',   'D-04-1', 40.00, 'szt', 16.00,  14.00,  24.99, 4, 1),
  (11, 'S4 005',       'Akumulator 60Ah 540A',                'Elektryka',                  'Varta',   'D-04-2',  5.00, 'szt',  2.00, 349.00, 469.00, 4, 1),
  (12, 'H7-12V-55W',   'Zarowka H7 12V 55W',                  'Elektryka',                  'Osram',   'D-04-3',  4.00, 'szt', 10.00,  12.50,  21.99, 4, 3),
  (13, '313 504',      'Amortyzator przod',                   'Zawieszenie',                'Sachs',   'E-05-1',  6.00, 'szt',  2.00, 210.00, 299.00, 2, 1),
  (14, 'TC 1234',      'Wahacz przedni lewy',                 'Zawieszenie',                'Lemforder','E-05-2', 3.00, 'szt',  1.00, 185.00, 259.00, 2, 1),
  (15, 'KABEL-1.5',    'Przewod elektryczny 1,5 mm2',         'Materialy eksploatacyjne',   'Bitner',  'F-06-1', 85.50, 'm',    20.00,   1.20,   2.50, 4, 1),
  (16, 'OPASKI-200',   'Opaski zaciskowe 200 mm (100 szt.)',  'Materialy eksploatacyjne',   'Hellermann','F-06-2',9.00, 'opak',  3.00,  11.00,  17.99, 4, 1),
  (17, 'OC 205',       'Filtr oleju (model wycofany)',        'Filtry',                     'Knecht',  NULL,      0.00, 'szt',  0.00,  16.00,  25.99, 1, 4);


-- ---------------------------------------------------------------------
--  WYDANIA CZESCI
--  typ_wydania: 1=Do zlecenia serwisowego (wymaga id_zlecenia), 2=Dla sklepu
--  status:      1=Zgloszone/w kompletacji, 2=Wydane czesciowo, 3=Wydane, 4=Anulowane
--  Przy statusie 2 i 3 musza byc wpisani magazynier i odbiorca.
-- ---------------------------------------------------------------------
INSERT INTO wydania_czesci (
  id_wydania, id_zlecenia, id_prac_odbiorca, id_magazyniera,
  data_wydania, typ_wydania, status, uwagi
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1001, 5, 3, '2026-12-01 09:15', 1, 3, 'Przeglad okresowy - VW Golf, WX 12345'),
  (2, 1002, 6, 4, '2026-12-03 13:40', 1, 3, 'Wymiana klockow i tarcz - Skoda Octavia'),
  (3, NULL, 2, 3, '2026-12-08 11:05', 2, 3, 'Sprzedaz w sklepie - klient detaliczny'),
  (4, 1005, 5, 3, '2026-12-11 08:30', 1, 2, 'Czesc pozycji czeka na dostawe'),
  (5, 1007, NULL, NULL, '2026-12-14 15:20', 1, 1, 'W kompletacji'),
  (6, 1004, 6, 4, '2026-12-05 10:00', 1, 4, 'Anulowane - klient zrezygnowal z naprawy');

INSERT INTO pozycje_wydania (id_poz_wydania, id_wydania, id_czesci, ilosc) OVERRIDING SYSTEM VALUE VALUES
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
--  ZAMOWIENIA ZAKUPU
--  status: 1=Zgloszone, 2=Zatwierdzone, 3=Przyjete czesciowo,
--          4=Zrealizowane, 5=Odrzucone/anulowane
--  priorytet pozycji: 1=Niski, 2=Normalny, 3=Pilny
-- ---------------------------------------------------------------------
INSERT INTO zamowienia_zakupu (
  id_zamowienia, id_dostawcy, id_pracownika, data_zgloszenia, data_oczek_dostawy, status
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1, 2, '2026-11-20 10:00', '2026-11-27', 4),
  (2, 3, 3, '2026-12-09 12:30', '2026-12-16', 2),
  (3, 4, 3, '2026-12-12 09:00', '2026-12-19', 1),
  (4, 2, 2, '2026-12-02 14:00', '2026-12-10', 3),
  (5, 5, 4, '2026-11-25 08:45', NULL,         5);

INSERT INTO pozycje_zamowienia (id_poz_zam, id_zamowienia, id_czesci, ilosc_zamawiania, priorytet) OVERRIDING SYSTEM VALUE VALUES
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
--  INWENTARYZACJE
--  zakres: 1=Pelna, 2=Czesciowa
--  status: 1=Wersja robocza, 2=Zatwierdzona (wymaga zatwierdzajacego)
--  roznica MUSI byc rowna ilosc_rzeczywista - ilosc_systemowa (CHECK).
-- ---------------------------------------------------------------------
INSERT INTO inwentaryzacje (id_inwentaryzacji, data, zakres, id_prac_zatwierdzajacego, status) OVERRIDING SYSTEM VALUE VALUES
  (1, '2026-11-30', 1, 2,    2),
  (2, '2026-12-14', 2, NULL, 1);

INSERT INTO pozycje_inwentaryzacji (
  id_poz_inw, id_inwentaryzacji, id_czesci,
  ilosc_systemowa, ilosc_rzeczywista, roznica, wyjasnienie
) OVERRIDING SYSTEM VALUE VALUES
  (1, 1,  1, 25.00, 25.00,  0.00, NULL),
  (2, 1,  5,  9.00,  9.00,  0.00, NULL),
  (3, 1, 10, 42.00, 40.00, -2.00, 'Dwie swiece uszkodzone przy rozpakowaniu'),
  (4, 1, 15, 90.00, 85.50, -4.50, 'Niezaksiegowane zuzycie warsztatowe'),
  (5, 1, 16,  9.00, 10.00,  1.00, 'Opakowanie znalezione na innej polce'),
  (6, 2,  7, 18.00, 18.00,  0.00, NULL),
  (7, 2,  8, 14.00, 13.00, -1.00, NULL);


-- ---------------------------------------------------------------------
--  Przestawienie licznikow ID za ostatni wstawiony rekord.
--  Bez tego pierwszy INSERT z aplikacji dostalby id = 1 i wywalil sie
--  na duplikacie klucza glownego.
-- ---------------------------------------------------------------------
SELECT setval(pg_get_serial_sequence('dzialy',                 'id_dzialu'),         (SELECT max(id_dzialu)         FROM dzialy));
SELECT setval(pg_get_serial_sequence('pracownicy',             'id_pracownika'),     (SELECT max(id_pracownika)     FROM pracownicy));
SELECT setval(pg_get_serial_sequence('dostawcy',               'id_dostawcy'),       (SELECT max(id_dostawcy)       FROM dostawcy));
SELECT setval(pg_get_serial_sequence('czesci_materialy',       'id_czesci'),         (SELECT max(id_czesci)         FROM czesci_materialy));
SELECT setval(pg_get_serial_sequence('wydania_czesci',         'id_wydania'),        (SELECT max(id_wydania)        FROM wydania_czesci));
SELECT setval(pg_get_serial_sequence('pozycje_wydania',        'id_poz_wydania'),    (SELECT max(id_poz_wydania)    FROM pozycje_wydania));
SELECT setval(pg_get_serial_sequence('zamowienia_zakupu',      'id_zamowienia'),     (SELECT max(id_zamowienia)     FROM zamowienia_zakupu));
SELECT setval(pg_get_serial_sequence('pozycje_zamowienia',     'id_poz_zam'),        (SELECT max(id_poz_zam)        FROM pozycje_zamowienia));
SELECT setval(pg_get_serial_sequence('inwentaryzacje',         'id_inwentaryzacji'), (SELECT max(id_inwentaryzacji) FROM inwentaryzacje));
SELECT setval(pg_get_serial_sequence('pozycje_inwentaryzacji', 'id_poz_inw'),        (SELECT max(id_poz_inw)        FROM pozycje_inwentaryzacji));

COMMIT;
