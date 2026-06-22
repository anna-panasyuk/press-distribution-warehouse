LOAD DATA
INFILE 'dane/p_05_status_zamowienia.csv'
INTO TABLE p_05_status_zamowienia
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_statusu,
    nazwa,
    opis
)
