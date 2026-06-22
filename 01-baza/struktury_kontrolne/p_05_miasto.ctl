LOAD DATA
INFILE 'dane/p_05_miasto.csv'
INTO TABLE p_05_miasto
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_miasta,
    nazwa,
    id_wojewodztwa
)
