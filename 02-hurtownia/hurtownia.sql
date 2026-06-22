-- 14 tabel wymiarow + 1 tabela faktow

-- CZYSZCZENIE
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_fakt_zamowienie CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_stanowisko CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_panstwo CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_wojewodztwo CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_miasto CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_rok CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_kwartal CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_kategoria_prasy CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_jezyk CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_forma_platnosci CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_status_zamowienia CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_typ_punktu CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_wydawca CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_punkt CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_tytul CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_klient CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE h_05_pracownik CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- wymiary geograficzne

CREATE TABLE h_05_panstwo (
    id_panstwa  VARCHAR2(5),
    nazwa       VARCHAR2(100),
    CONSTRAINT PK_h05_panstwo PRIMARY KEY (id_panstwa)
)
/

CREATE TABLE h_05_wojewodztwo (
    id_wojewodztwa  VARCHAR2(5),
    nazwa           VARCHAR2(100),
    CONSTRAINT PK_h05_woj PRIMARY KEY (id_wojewodztwa)
)
/

CREATE TABLE h_05_miasto (
    id_miasta  VARCHAR2(5),
    nazwa      VARCHAR2(100),
    CONSTRAINT PK_h05_miasto PRIMARY KEY (id_miasta)
)
/

-- wymiary czasu
-- id_roku    np. '2023'
-- id_kwartalu np. '2023Q1' (zawiera rok – sortuje sie poprawnie jako string)

CREATE TABLE h_05_rok (
    id_roku  VARCHAR2(4),
    nazwa    VARCHAR2(40),
    CONSTRAINT PK_h05_rok PRIMARY KEY (id_roku)
)
/

CREATE TABLE h_05_kwartal (
    id_kwartalu  VARCHAR2(6),
    nazwa        VARCHAR2(40),
    CONSTRAINT PK_h05_kwartal PRIMARY KEY (id_kwartalu)
)
/

-- wymiary branzowe

CREATE TABLE h_05_kategoria_prasy (
    id_kategorii  VARCHAR2(5),
    nazwa         VARCHAR2(100),
    CONSTRAINT PK_h05_kat PRIMARY KEY (id_kategorii)
)
/

CREATE TABLE h_05_jezyk (
    id_jezyka  VARCHAR2(5),
    nazwa      VARCHAR2(80),
    CONSTRAINT PK_h05_jez PRIMARY KEY (id_jezyka)
)
/

CREATE TABLE h_05_forma_platnosci (
    id_formy  VARCHAR2(5),
    nazwa     VARCHAR2(80),
    CONSTRAINT PK_h05_forma PRIMARY KEY (id_formy)
)
/

CREATE TABLE h_05_status_zamowienia (
    id_statusu  VARCHAR2(5),
    nazwa       VARCHAR2(60),
    CONSTRAINT PK_h05_status PRIMARY KEY (id_statusu)
)
/

CREATE TABLE h_05_typ_punktu (
    id_typu  VARCHAR2(5),
    nazwa    VARCHAR2(100),
    CONSTRAINT PK_h05_typ PRIMARY KEY (id_typu)
)
/

-- wymiary encyjne

CREATE TABLE h_05_wydawca (
    id_wydawcy  VARCHAR2(10),
    nazwa       VARCHAR2(200),
    CONSTRAINT PK_h05_wyd PRIMARY KEY (id_wydawcy)
)
/

CREATE TABLE h_05_punkt (
    id_punktu  VARCHAR2(10),
    nazwa      VARCHAR2(200),
    CONSTRAINT PK_h05_punkt PRIMARY KEY (id_punktu)
)
/

CREATE TABLE h_05_tytul (
    id_tytulu     VARCHAR2(10),
    nazwa         VARCHAR2(200),
    CONSTRAINT PK_h05_tytul PRIMARY KEY (id_tytulu)
)
/

-- wymiary osobowe

CREATE TABLE h_05_klient (
    id_klienta    VARCHAR2(10),
    nazwisko_imie VARCHAR2(181),
    CONSTRAINT PK_h05_klient PRIMARY KEY (id_klienta)
)
/

CREATE TABLE h_05_pracownik (
    id_pracownika VARCHAR2(10),
    nazwisko_imie VARCHAR2(181),
    CONSTRAINT PK_h05_pracownik PRIMARY KEY (id_pracownika)
)
/

CREATE TABLE h_05_stanowisko (
    id_stanowiska VARCHAR2(5),
    nazwa         VARCHAR2(100),
    CONSTRAINT PK_h05_stanowisko PRIMARY KEY (id_stanowiska)
)
/

-- tabela faktow

CREATE TABLE h_05_fakt_zamowienie (
    id_panstwa          VARCHAR2(5)    NOT NULL,
    id_wojewodztwa      VARCHAR2(5)    NOT NULL,
    id_miasta           VARCHAR2(5)    NOT NULL,
    id_kategorii        VARCHAR2(5)    NOT NULL,
    id_jezyka           VARCHAR2(5)    NOT NULL,
    id_formy            VARCHAR2(5)    NOT NULL,
    id_statusu          VARCHAR2(5)    NOT NULL,
    id_typu             VARCHAR2(5)    NOT NULL,
    id_wydawcy          VARCHAR2(10)   NOT NULL,
    id_punktu           VARCHAR2(10)   NOT NULL,
    id_tytulu           VARCHAR2(10)   NOT NULL,
    id_roku             VARCHAR2(4)    NOT NULL,
    id_kwartalu         VARCHAR2(6)    NOT NULL,
    id_miesiaca         VARCHAR2(2)    NOT NULL,
    id_klienta          VARCHAR2(10)   NOT NULL,
    id_pracownika       VARCHAR2(10)   NOT NULL,
    id_stanowiska       VARCHAR2(5)    NOT NULL,
    ilosc_zamowiona     NUMBER(6)      NOT NULL,
    ilosc_dostarczona   NUMBER(6)      DEFAULT 0 NOT NULL,
    cena_jednostkowa    NUMBER(8,2)    NOT NULL,
    wartosc_netto       NUMBER(12,2)   NOT NULL,
    wartosc_dostarczona NUMBER(12,2)   DEFAULT 0 NOT NULL,
    CONSTRAINT FK_h05_fakt_pan  FOREIGN KEY (id_panstwa)     REFERENCES h_05_panstwo(id_panstwa),
    CONSTRAINT FK_h05_fakt_woj  FOREIGN KEY (id_wojewodztwa) REFERENCES h_05_wojewodztwo(id_wojewodztwa),
    CONSTRAINT FK_h05_fakt_mia  FOREIGN KEY (id_miasta)      REFERENCES h_05_miasto(id_miasta),
    CONSTRAINT FK_h05_fakt_kat  FOREIGN KEY (id_kategorii)   REFERENCES h_05_kategoria_prasy(id_kategorii),
    CONSTRAINT FK_h05_fakt_jez  FOREIGN KEY (id_jezyka)      REFERENCES h_05_jezyk(id_jezyka),
    CONSTRAINT FK_h05_fakt_for  FOREIGN KEY (id_formy)       REFERENCES h_05_forma_platnosci(id_formy),
    CONSTRAINT FK_h05_fakt_sta  FOREIGN KEY (id_statusu)     REFERENCES h_05_status_zamowienia(id_statusu),
    CONSTRAINT FK_h05_fakt_typ  FOREIGN KEY (id_typu)        REFERENCES h_05_typ_punktu(id_typu),
    CONSTRAINT FK_h05_fakt_wyd  FOREIGN KEY (id_wydawcy)     REFERENCES h_05_wydawca(id_wydawcy),
    CONSTRAINT FK_h05_fakt_pkt  FOREIGN KEY (id_punktu)      REFERENCES h_05_punkt(id_punktu),
    CONSTRAINT FK_h05_fakt_tyt  FOREIGN KEY (id_tytulu)      REFERENCES h_05_tytul(id_tytulu),
    CONSTRAINT FK_h05_fakt_rok  FOREIGN KEY (id_roku)        REFERENCES h_05_rok(id_roku),
    CONSTRAINT FK_h05_fakt_kwa  FOREIGN KEY (id_kwartalu)    REFERENCES h_05_kwartal(id_kwartalu),
    CONSTRAINT FK_h05_fakt_kli  FOREIGN KEY (id_klienta)     REFERENCES h_05_klient(id_klienta),
    CONSTRAINT FK_h05_fakt_pra  FOREIGN KEY (id_pracownika)  REFERENCES h_05_pracownik(id_pracownika),
    CONSTRAINT FK_h05_fakt_stn  FOREIGN KEY (id_stanowiska)  REFERENCES h_05_stanowisko(id_stanowiska)
)
/
