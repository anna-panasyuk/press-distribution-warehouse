-- FIRMA DYSTRYBUUJĄCA PRASĘ
-- Projekt bazy danych – schemat (3NF)
-- Tabele: 16  |  Miary jawne: 3 (ilosc_zamowiona, ilosc_dostarczona, cena_jednostkowa)
-- ## = klucz główny   # = klucz obcy

-- ============================================================
-- CZYSZCZENIE (kolejność odwrotna do FK)
-- ============================================================
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_zamowienie       CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_pracownik        CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_klient           CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_tytul_prasowy    CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_punkt_sprzedazy  CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_wydawca          CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_ulica            CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_stanowisko       CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_typ_punktu       CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_forma_platnosci  CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_status_zamowienia CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_kategoria_prasy  CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_jezyk            CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_miasto           CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_wojewodztwo      CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE p_05_panstwo          CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- ============================================================
-- SŁOWNIKI GEOGRAFICZNE
-- ============================================================

CREATE TABLE p_05_panstwo (
    id_panstwa   VARCHAR2(5)    PRIMARY KEY,
    nazwa        VARCHAR2(100)  NOT NULL UNIQUE
);

CREATE TABLE p_05_wojewodztwo (
    id_wojewodztwa  VARCHAR2(5)    PRIMARY KEY,
    nazwa           VARCHAR2(100)  NOT NULL,
    id_panstwa      VARCHAR2(5)    NOT NULL,
    CONSTRAINT fk_woj_pan FOREIGN KEY (id_panstwa)
        REFERENCES p_05_panstwo(id_panstwa)
);

CREATE TABLE p_05_miasto (
    id_miasta       VARCHAR2(5)    PRIMARY KEY,
    nazwa           VARCHAR2(100)  NOT NULL,
    id_wojewodztwa  VARCHAR2(5)    NOT NULL,
    CONSTRAINT fk_mia_woj FOREIGN KEY (id_wojewodztwa)
        REFERENCES p_05_wojewodztwo(id_wojewodztwa)
);

CREATE TABLE p_05_ulica (
    id_ulicy   VARCHAR2(5)    PRIMARY KEY,
    nazwa      VARCHAR2(150)  NOT NULL,
    id_miasta  VARCHAR2(5)    NOT NULL,
    CONSTRAINT fk_uli_mia FOREIGN KEY (id_miasta)
        REFERENCES p_05_miasto(id_miasta)
);

-- ============================================================
-- SŁOWNIKI BRANŻOWE
-- ============================================================

CREATE TABLE p_05_kategoria_prasy (
    id_kategorii  VARCHAR2(5)    PRIMARY KEY,
    nazwa         VARCHAR2(100)  NOT NULL UNIQUE,
    opis          VARCHAR2(500)
);
-- Wartości: Dziennik, Tygodnik, Miesiecznik, Kwartalnik, Dwutygodnik, Biuletyn, Magazyn, Tabloid, Pismo branzowe, Pismo naukowe

CREATE TABLE p_05_jezyk (
    id_jezyka  VARCHAR2(5)   PRIMARY KEY,
    nazwa      VARCHAR2(80)  NOT NULL UNIQUE,
    kod_iso    CHAR(2)       NOT NULL UNIQUE
);

CREATE TABLE p_05_forma_platnosci (
    id_formy  VARCHAR2(5)   PRIMARY KEY,
    nazwa     VARCHAR2(80)  NOT NULL UNIQUE
);
-- Wartości: Gotowka, Przelew, Karta platnicza, Platnosc mobilna, Pobranie

CREATE TABLE p_05_status_zamowienia (
    id_statusu  VARCHAR2(5)    PRIMARY KEY,
    nazwa       VARCHAR2(60)   NOT NULL UNIQUE,
    opis        VARCHAR2(300)
);
-- Wartości: Przyjete, W realizacji, Dostarczone, Anulowane, Reklamacja

CREATE TABLE p_05_typ_punktu (
    id_typu  VARCHAR2(5)    PRIMARY KEY,
    nazwa    VARCHAR2(100)  NOT NULL UNIQUE
);
-- Wartości: Kiosk, Salonik prasowy, Supermarket, Stacja benzynowa, Sklep osiedlowy, Drogeria

CREATE TABLE p_05_stanowisko (
    id_stanowiska  VARCHAR2(5)    PRIMARY KEY,
    nazwa          VARCHAR2(100)  NOT NULL UNIQUE,
    opis           VARCHAR2(300)
);
-- Wartości: Kierownik magazynu, Pracownik magazynu, Kierowca, Dyspozytor, Sprzedawca, Ksiegowy, Pracownik biurowy

-- ============================================================
-- WYDAWCA
-- ============================================================

CREATE TABLE p_05_wydawca (
    id_wydawcy  VARCHAR2(10)   PRIMARY KEY,
    nazwa       VARCHAR2(200)  NOT NULL,
    nip         CHAR(10)       UNIQUE,
    id_ulicy    VARCHAR2(5)    NOT NULL,
    nr_domu     VARCHAR2(10)   NOT NULL,
    nr_lokalu   VARCHAR2(10),
    telefon     VARCHAR2(20),
    email       VARCHAR2(150),
    CONSTRAINT fk_wyd_uli FOREIGN KEY (id_ulicy)
        REFERENCES p_05_ulica(id_ulicy)
);

-- ============================================================
-- TYTUŁ PRASOWY
-- ============================================================

CREATE TABLE p_05_tytul_prasowy (
    id_tytulu      VARCHAR2(10)   PRIMARY KEY,
    nazwa          VARCHAR2(200)  NOT NULL,
    issn           CHAR(9)        UNIQUE,
    id_wydawcy     VARCHAR2(10)   NOT NULL,
    id_kategorii   VARCHAR2(5)    NOT NULL,
    id_jezyka      VARCHAR2(5)    NOT NULL,
    cena_okladkowa NUMBER(8,2)    NOT NULL,
    data_zalozenia DATE,
    CONSTRAINT fk_tyt_wyd FOREIGN KEY (id_wydawcy)
        REFERENCES p_05_wydawca(id_wydawcy),
    CONSTRAINT fk_tyt_kat FOREIGN KEY (id_kategorii)
        REFERENCES p_05_kategoria_prasy(id_kategorii),
    CONSTRAINT fk_tyt_jez FOREIGN KEY (id_jezyka)
        REFERENCES p_05_jezyk(id_jezyka)
);

-- ============================================================
-- PUNKT SPRZEDAŻY
-- ============================================================

CREATE TABLE p_05_punkt_sprzedazy (
    id_punktu     VARCHAR2(10)   PRIMARY KEY,
    nazwa         VARCHAR2(200)  NOT NULL,
    id_ulicy      VARCHAR2(5)    NOT NULL,
    nr_domu       VARCHAR2(10)   NOT NULL,
    nr_lokalu     VARCHAR2(10),
    telefon       VARCHAR2(20),
    id_typu       VARCHAR2(5)    NOT NULL,
    data_otwarcia DATE,
    CONSTRAINT fk_pkt_uli FOREIGN KEY (id_ulicy)
        REFERENCES p_05_ulica(id_ulicy),
    CONSTRAINT fk_pkt_typ FOREIGN KEY (id_typu)
        REFERENCES p_05_typ_punktu(id_typu)
);

-- ============================================================
-- PRACOWNIK
-- ============================================================

CREATE TABLE p_05_pracownik (
    id_pracownika     VARCHAR2(10)   PRIMARY KEY,
    nazwisko          VARCHAR2(100)  NOT NULL,
    imie              VARCHAR2(80)   NOT NULL,
    id_punktu         VARCHAR2(10)   NOT NULL,
    id_stanowiska     VARCHAR2(5)    NOT NULL,
    telefon           VARCHAR2(20),
    email             VARCHAR2(150),
    data_zatrudnienia DATE,
    CONSTRAINT fk_pra_pkt FOREIGN KEY (id_punktu)
        REFERENCES p_05_punkt_sprzedazy(id_punktu),
    CONSTRAINT fk_pra_sta FOREIGN KEY (id_stanowiska)
        REFERENCES p_05_stanowisko(id_stanowiska)
);

-- ============================================================
-- KLIENT
-- ============================================================

CREATE TABLE p_05_klient (
    id_klienta  VARCHAR2(10)   PRIMARY KEY,
    nazwisko    VARCHAR2(100)  NOT NULL,
    imie        VARCHAR2(80)   NOT NULL,
    pesel       CHAR(11)       UNIQUE,
    id_ulicy    VARCHAR2(5)    NOT NULL,
    nr_domu     VARCHAR2(10)   NOT NULL,
    nr_lokalu   VARCHAR2(10),
    telefon     VARCHAR2(20),
    email       VARCHAR2(150)  UNIQUE,
    CONSTRAINT fk_kli_uli FOREIGN KEY (id_ulicy)
        REFERENCES p_05_ulica(id_ulicy)
);

-- ============================================================
-- ZAMÓWIENIE – TABELA TRANSAKCJI (POTEM FAKTÓW)
-- ============================================================
-- Podstawowa transakcja: klient zamawia egzemplarze tytułu
-- przez konkretny punkt sprzedaży w określonym dniu.
--
-- Klucz biznesowy: (id_klienta, id_tytulu, data_zamowienia)
-- Ten sam klient może zamówić ten sam tytuł w różnych dniach.
-- Relacja N:N między klientem a tytułem prasowym.
--
-- MIARY JAWNE (3):
--   ilosc_zamowiona   – ile egzemplarzy klient zamówił
--   ilosc_dostarczona – ile faktycznie dotarło (może być mniej)
--   cena_jednostkowa  – cena hurtowa za egzemplarz (≠ cena okładkowa)

CREATE TABLE p_05_zamowienie (
    id_zamowienia     VARCHAR2(15)   PRIMARY KEY,
    id_klienta        VARCHAR2(10)   NOT NULL,    -- klient składający zamówienie
    id_punktu         VARCHAR2(10)   NOT NULL,    -- punkt realizujący zamówienie
    id_tytulu         VARCHAR2(10)   NOT NULL,    -- zamawiany tytuł
    data_zamowienia   DATE           NOT NULL,    -- część klucza biznesowego
    ilosc_zamowiona   NUMBER(6)      NOT NULL,    -- MIARA 1
    ilosc_dostarczona NUMBER(6),                  -- MIARA 2
    cena_jednostkowa  NUMBER(8,2)    NOT NULL,    -- MIARA 3
    id_formy          VARCHAR2(5)    NOT NULL,
    id_statusu        VARCHAR2(5)    NOT NULL,
    id_pracownika     VARCHAR2(10),
    CONSTRAINT fk_zam_kli FOREIGN KEY (id_klienta)
        REFERENCES p_05_klient(id_klienta),
    CONSTRAINT fk_zam_pkt FOREIGN KEY (id_punktu)
        REFERENCES p_05_punkt_sprzedazy(id_punktu),
    CONSTRAINT fk_zam_tyt FOREIGN KEY (id_tytulu)
        REFERENCES p_05_tytul_prasowy(id_tytulu),
    CONSTRAINT fk_zam_for FOREIGN KEY (id_formy)
        REFERENCES p_05_forma_platnosci(id_formy),
    CONSTRAINT fk_zam_sta FOREIGN KEY (id_statusu)
        REFERENCES p_05_status_zamowienia(id_statusu),
    CONSTRAINT fk_zam_pra FOREIGN KEY (id_pracownika)
        REFERENCES p_05_pracownik(id_pracownika),
    CONSTRAINT chk_zam_ilosc CHECK (ilosc_zamowiona > 0),
    CONSTRAINT chk_zam_cena  CHECK (cena_jednostkowa > 0),
    CONSTRAINT uq_zam_biznes UNIQUE (id_klienta, id_tytulu, data_zamowienia)
);
