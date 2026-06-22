LOAD DATA
INFILE 'dane/p_05_wydawca.csv'
INTO TABLE p_05_wydawca
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_wydawcy,
    nazwa,
    nip,
    id_ulicy,
    nr_domu,
    telefon,
    email
)
