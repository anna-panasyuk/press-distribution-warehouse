LOAD DATA
INFILE 'dane/p_05_typ_punktu.csv'
INTO TABLE p_05_typ_punktu
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_typu,
    nazwa
)
