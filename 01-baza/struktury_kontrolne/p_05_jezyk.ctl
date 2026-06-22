LOAD DATA
INFILE 'dane/p_05_jezyk.csv'
INTO TABLE p_05_jezyk
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_jezyka,
    nazwa,
    kod_iso
)
