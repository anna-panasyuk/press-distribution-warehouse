LOAD DATA
INFILE 'dane/p_05_zamowienie.csv'
INTO TABLE p_05_zamowienie
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_zamowienia SEQUENCE(1,1),
    data_zamowienia DATE "YYYY-MM-DD",
    id_klienta,
    id_tytulu,
    id_punktu,
    id_pracownika,
    ilosc_zamowiona,
    ilosc_dostarczona,
    cena_jednostkowa,
    id_statusu,
    id_formy
)
