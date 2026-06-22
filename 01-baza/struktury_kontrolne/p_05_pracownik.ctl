LOAD DATA
INFILE 'dane/p_05_pracownik.csv'
INTO TABLE p_05_pracownik
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_pracownika,
    nazwisko,
    imie,
    id_punktu,
    id_stanowiska,
    telefon,
    email,
    data_zatrudnienia DATE "YYYY-MM-DD"
)
