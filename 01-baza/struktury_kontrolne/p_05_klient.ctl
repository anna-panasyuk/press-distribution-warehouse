LOAD DATA
INFILE 'dane/p_05_klient.csv'
INTO TABLE p_05_klient
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_klienta,
    nazwisko,
    imie,
    pesel,
    id_ulicy,
    nr_domu,
    nr_lokalu,
    telefon,
    email
)
