LOAD DATA
INFILE 'dane/p_05_forma_platnosci.csv'
INTO TABLE p_05_forma_platnosci
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_formy,
    nazwa
)
