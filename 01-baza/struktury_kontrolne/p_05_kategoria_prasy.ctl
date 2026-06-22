LOAD DATA
INFILE 'dane/p_05_kategoria_prasy.csv'
INTO TABLE p_05_kategoria_prasy
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_kategorii,
    nazwa,
    opis
)
