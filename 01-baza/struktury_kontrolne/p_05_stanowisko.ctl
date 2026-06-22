LOAD DATA
INFILE 'dane/p_05_stanowisko.csv'
INTO TABLE p_05_stanowisko
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_stanowiska,
    nazwa,
    opis
)
