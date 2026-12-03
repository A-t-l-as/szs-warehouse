# Baza danych:
Jeśli backend już działa to w drugim terminalu można uruchomić polecenie:
```
sudo docker compose exec db psql -U dev -d dev_db
```
Wtedy można wejść do bazy i wpisać polecenie:
```
\dt
```
Co pokaże listę tabel.<br>
Plik `sql` bazy na razie znajduje się w:
```
/backend/src/main/resources/db/migration
```

