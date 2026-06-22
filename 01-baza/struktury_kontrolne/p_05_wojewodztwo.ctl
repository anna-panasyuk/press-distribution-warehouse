LOAD DATA
INFILE 'dane/p_05_wojewodztwo.csv'
INTO TABLE p_05_wojewodztwo
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    id_wojewodztwa,
    nazwa,
    id_panstwa
)
