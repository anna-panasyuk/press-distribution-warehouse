LOAD DATA
INFILE 'dane/p_05_ulica.csv'
INTO TABLE p_05_ulica
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_ulicy,
    nazwa,
    id_miasta
)
