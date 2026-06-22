LOAD DATA
INFILE 'dane/p_05_punkt_sprzedazy.csv'
INTO TABLE p_05_punkt_sprzedazy
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_punktu,
    nazwa,
    id_ulicy,
    nr_domu,
    nr_lokalu,
    telefon,
    id_typu
)
