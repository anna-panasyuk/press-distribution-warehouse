-- Procedury transformacji danych z bazy do hurtowni
-- Kolejnosc ladowania: czyszczenie -> wymiary -> tabela faktow -> uruchomienie
-- p_05_zamowienie.id_pracownika jest nullable (zamowienie moze nie miec przypisanego pracownika). Hurtownia wymaga NOT NULL w tabeli faktow, dlatego
-- procedury h05_zaladuj_pracownikow i h05_zaladuj_stanowiska wstawiaja rekord sentinel 'BRAK', a fakty uzyja NVL(...).

-- ======================== CZYSZCZENIE ========================

CREATE OR REPLACE PROCEDURE h05_wyczysc AS
BEGIN
    DELETE FROM h_05_fakt_zamowienie;
    DELETE FROM h_05_stanowisko;
    DELETE FROM h_05_tytul;
    DELETE FROM h_05_klient;
    DELETE FROM h_05_pracownik;
    DELETE FROM h_05_punkt;
    DELETE FROM h_05_wydawca;
    DELETE FROM h_05_typ_punktu;
    DELETE FROM h_05_status_zamowienia;
    DELETE FROM h_05_forma_platnosci;
    DELETE FROM h_05_jezyk;
    DELETE FROM h_05_kategoria_prasy;
    DELETE FROM h_05_kwartal;
    DELETE FROM h_05_rok;
    DELETE FROM h_05_miasto;
    DELETE FROM h_05_wojewodztwo;
    DELETE FROM h_05_panstwo;
    COMMIT;
END;
/

-- ======================== WYMIARY GEOGRAFICZNE ========================

CREATE OR REPLACE PROCEDURE h05_zaladuj_panstwa AS
BEGIN
    INSERT INTO h_05_panstwo (id_panstwa, nazwa)
    SELECT id_panstwa, nazwa FROM p_05_panstwo;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_wojewodztwa AS
BEGIN
    INSERT INTO h_05_wojewodztwo (id_wojewodztwa, nazwa)
    SELECT id_wojewodztwa, nazwa FROM p_05_wojewodztwo;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_miasta AS
BEGIN
    INSERT INTO h_05_miasto (id_miasta, nazwa)
    SELECT id_miasta, nazwa FROM p_05_miasto;
    COMMIT;
END;
/

-- ======================== WYMIARY CZASU ========================
-- id_roku    np. '2023'
-- id_kwartalu np. '2023Q1' (zawiera rok – sortuje sie poprawnie jako string)

CREATE OR REPLACE PROCEDURE h05_zaladuj_lata AS
BEGIN
    INSERT INTO h_05_rok (id_roku, nazwa)
    SELECT DISTINCT
        TO_CHAR(data_zamowienia, 'YYYY'),
        'Rok ' || TO_CHAR(data_zamowienia, 'YYYY')
    FROM p_05_zamowienie
    ORDER BY 1;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_kwartaly AS
BEGIN
    INSERT INTO h_05_kwartal (id_kwartalu, nazwa)
    SELECT DISTINCT
        TO_CHAR(data_zamowienia, 'YYYY') || 'Q' || TO_CHAR(data_zamowienia, 'Q'),
        TO_CHAR(data_zamowienia, 'Q') || ' kwartal ' || TO_CHAR(data_zamowienia, 'YYYY')
    FROM p_05_zamowienie
    ORDER BY 1;
    COMMIT;
END;
/

-- ======================== WYMIARY BRANZOWE ========================

CREATE OR REPLACE PROCEDURE h05_zaladuj_kategorie AS
BEGIN
    INSERT INTO h_05_kategoria_prasy (id_kategorii, nazwa)
    SELECT id_kategorii, nazwa FROM p_05_kategoria_prasy;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_jezyki AS
BEGIN
    INSERT INTO h_05_jezyk (id_jezyka, nazwa)
    SELECT id_jezyka, nazwa FROM p_05_jezyk;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_formy AS
BEGIN
    INSERT INTO h_05_forma_platnosci (id_formy, nazwa)
    SELECT id_formy, nazwa FROM p_05_forma_platnosci;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_statusy AS
BEGIN
    INSERT INTO h_05_status_zamowienia (id_statusu, nazwa)
    SELECT id_statusu, nazwa FROM p_05_status_zamowienia;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_typy AS
BEGIN
    INSERT INTO h_05_typ_punktu (id_typu, nazwa)
    SELECT id_typu, nazwa FROM p_05_typ_punktu;
    COMMIT;
END;
/

-- ======================== WYMIARY ENCYJNE ========================

CREATE OR REPLACE PROCEDURE h05_zaladuj_wydawcow AS
BEGIN
    INSERT INTO h_05_wydawca (id_wydawcy, nazwa)
    SELECT id_wydawcy, nazwa FROM p_05_wydawca;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_punkty AS
BEGIN
    INSERT INTO h_05_punkt (id_punktu, nazwa)
    SELECT id_punktu, nazwa FROM p_05_punkt_sprzedazy;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_tytuly AS
BEGIN
    INSERT INTO h_05_tytul (id_tytulu, nazwa)
    SELECT id_tytulu, nazwa FROM p_05_tytul_prasowy;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_klientow AS
BEGIN
    INSERT INTO h_05_klient (id_klienta, nazwisko_imie)
    SELECT id_klienta, nazwisko || ' ' || imie AS nazwisko_imie FROM p_05_klient;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE h05_zaladuj_stanowiska AS
BEGIN
    INSERT INTO h_05_stanowisko (id_stanowiska, nazwa)
    VALUES ('BRAK', '(brak)');

    INSERT INTO h_05_stanowisko (id_stanowiska, nazwa)
    SELECT id_stanowiska, nazwa FROM p_05_stanowisko;
    COMMIT;
END;
/

-- Rekord 'BRAK' jako sentinel dla zamowien bez przypisanego pracownika
-- (p_05_zamowienie.id_pracownika jest polem opcjonalnym).
CREATE OR REPLACE PROCEDURE h05_zaladuj_pracownikow AS
BEGIN
    INSERT INTO h_05_pracownik (id_pracownika, nazwisko_imie)
    VALUES ('BRAK', '(brak)');

    INSERT INTO h_05_pracownik (id_pracownika, nazwisko_imie)
    SELECT id_pracownika, nazwisko || ' ' || imie AS nazwisko_imie FROM p_05_pracownik;
    COMMIT;
END;
/

-- ======================== TABELA FAKTOW ========================
-- Geografia wyznaczana jest po adresie punktu sprzedazy (nie klienta).
-- Miary pochodne: wartosc_netto = ilosc_zamowiona * cena_jednostkowa
--                 wartosc_dostarczona = ilosc_dostarczona * cena_jednostkowa

CREATE OR REPLACE PROCEDURE h05_zaladuj_fakty AS
BEGIN
    INSERT INTO h_05_fakt_zamowienie (
        id_panstwa, id_wojewodztwa, id_miasta,
        id_kategorii, id_jezyka, id_formy, id_statusu, id_typu,
        id_wydawcy, id_punktu, id_tytulu,
        id_roku, id_kwartalu, id_miesiaca,
        id_klienta, id_pracownika, id_stanowiska,
        ilosc_zamowiona, ilosc_dostarczona,
        cena_jednostkowa, wartosc_netto, wartosc_dostarczona
    )
    SELECT
        pan.id_panstwa,
        woj.id_wojewodztwa,
        mi.id_miasta,
        t.id_kategorii,
        t.id_jezyka,
        z.id_formy,
        z.id_statusu,
        ps.id_typu,
        t.id_wydawcy,
        z.id_punktu,
        z.id_tytulu,
        TO_CHAR(z.data_zamowienia, 'YYYY'),
        TO_CHAR(z.data_zamowienia, 'YYYY') || 'Q' || TO_CHAR(z.data_zamowienia, 'Q'),
        TO_CHAR(z.data_zamowienia, 'MM'),
        z.id_klienta,
        NVL(z.id_pracownika, 'BRAK'),
        NVL(prac.id_stanowiska, 'BRAK'),
        z.ilosc_zamowiona,
        NVL(z.ilosc_dostarczona, 0),
        z.cena_jednostkowa,
        z.ilosc_zamowiona * z.cena_jednostkowa,
        NVL(z.ilosc_dostarczona, 0) * z.cena_jednostkowa
    FROM p_05_zamowienie        z,
         p_05_tytul_prasowy     t,
         p_05_punkt_sprzedazy   ps,
         p_05_ulica             u,
         p_05_miasto            mi,
         p_05_wojewodztwo       woj,
         p_05_panstwo           pan,
         p_05_pracownik         prac
    WHERE z.id_tytulu       = t.id_tytulu
      AND z.id_punktu       = ps.id_punktu
      AND ps.id_ulicy       = u.id_ulicy
      AND u.id_miasta       = mi.id_miasta
      AND mi.id_wojewodztwa = woj.id_wojewodztwa
      AND woj.id_panstwa    = pan.id_panstwa
      AND z.id_pracownika   = prac.id_pracownika(+);
    COMMIT;
END;
/

-- ======================== GLOWNA PROCEDURA ========================

CREATE OR REPLACE PROCEDURE h05_zasilij_hurtownie AS
BEGIN
    -- czyszczenie
    h05_wyczysc;
    -- wymiary geograficzne
    h05_zaladuj_panstwa;
    h05_zaladuj_wojewodztwa;
    h05_zaladuj_miasta;
    -- wymiary czasu
    h05_zaladuj_lata;
    h05_zaladuj_kwartaly;
    -- wymiary branzowe
    h05_zaladuj_kategorie;
    h05_zaladuj_jezyki;
    h05_zaladuj_formy;
    h05_zaladuj_statusy;
    h05_zaladuj_typy;
    -- wymiary encyjne
    h05_zaladuj_wydawcow;
    h05_zaladuj_punkty;
    h05_zaladuj_tytuly;
    h05_zaladuj_klientow;
    h05_zaladuj_pracownikow;
    h05_zaladuj_stanowiska;
    -- tabela faktow
    h05_zaladuj_fakty;
    DBMS_OUTPUT.PUT_LINE('Hurtownia zasilona pomyslnie.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('BLAD podczas zasilania hurtowni: ' || SQLERRM);
        RAISE;
END;
/

-- ======================== URUCHOMIENIE ========================

EXEC h05_zasilij_hurtownie;

-- ======================== WERYFIKACJA ========================

SELECT 'h_05_panstwo'           AS tabela, COUNT(*) AS ile FROM h_05_panstwo           UNION ALL
SELECT 'h_05_wojewodztwo',       COUNT(*)           FROM h_05_wojewodztwo       UNION ALL
SELECT 'h_05_miasto',            COUNT(*)           FROM h_05_miasto            UNION ALL
SELECT 'h_05_rok',               COUNT(*)           FROM h_05_rok               UNION ALL
SELECT 'h_05_kwartal',           COUNT(*)           FROM h_05_kwartal           UNION ALL
SELECT 'h_05_kategoria_prasy',   COUNT(*)           FROM h_05_kategoria_prasy   UNION ALL
SELECT 'h_05_jezyk',             COUNT(*)           FROM h_05_jezyk             UNION ALL
SELECT 'h_05_forma_platnosci',   COUNT(*)           FROM h_05_forma_platnosci   UNION ALL
SELECT 'h_05_status_zamowienia', COUNT(*)           FROM h_05_status_zamowienia UNION ALL
SELECT 'h_05_typ_punktu',        COUNT(*)           FROM h_05_typ_punktu        UNION ALL
SELECT 'h_05_wydawca',           COUNT(*)           FROM h_05_wydawca           UNION ALL
SELECT 'h_05_punkt',             COUNT(*)           FROM h_05_punkt             UNION ALL
SELECT 'h_05_tytul',             COUNT(*)           FROM h_05_tytul             UNION ALL
SELECT 'h_05_klient',            COUNT(*)           FROM h_05_klient            UNION ALL
SELECT 'h_05_pracownik',         COUNT(*)           FROM h_05_pracownik         UNION ALL
SELECT 'h_05_stanowisko',        COUNT(*)           FROM h_05_stanowisko        UNION ALL
SELECT 'h_05_fakt_zamowienie',   COUNT(*)           FROM h_05_fakt_zamowienie;
