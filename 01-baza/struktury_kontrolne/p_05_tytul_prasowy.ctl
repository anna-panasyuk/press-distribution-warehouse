LOAD DATA
INFILE 'dane/p_05_tytul_prasowy.csv'
INTO TABLE p_05_tytul_prasowy
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_tytulu,
    nazwa,
    cena_okladkowa,
    id_wydawcy,
    id_kategorii,
    id_jezyka
)
