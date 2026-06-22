-- PARTYCJE OBLICZENIOWE 2
-- Udzial procentowy kazdego wydawcy w lacznej wartosci zamowien danego wojewodztwa.
-- Pozwala ocenic, ktory wydawca dominuje sprzedazowo w poszczegolnych regionach kraju.
-- SUM OVER (PARTITION BY id_wojewodztwa) daje laczna wartosc dla calego wojewodztwa.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_wojewodztwo  -> p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_forma_platnosci -> p_05_zamowienie (bezposrednio)
-- Miary: wartosc, woj_razem, procent

-- ======================== BAZA ========================
SELECT analiza.id_wojewodztwa,
       NVL(woj.nazwa, '(brak woj.)') AS nazwa_woj,
       analiza.id_wydawcy,
       NVL(w.nazwa, '(brak nazwy)') AS nazwa_wydawcy,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.woj_razem, 0), 2) procent
FROM
(
    SELECT id_wojewodztwa, id_wydawcy, wartosc,
           SUM(wartosc) OVER (PARTITION BY id_wojewodztwa) AS woj_razem
    FROM
    (
        SELECT woj.id_wojewodztwa,
               w.id_wydawcy,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_wydawca w,
             p_05_forma_platnosci fp,
             p_05_punkt_sprzedazy ps,
             p_05_ulica u,
             p_05_miasto mi,
             p_05_wojewodztwo woj
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_wydawcy = w.id_wydawcy
          AND z.id_formy = fp.id_formy
          AND z.id_punktu = ps.id_punktu
          AND ps.id_ulicy = u.id_ulicy
          AND u.id_miasta = mi.id_miasta
          AND mi.id_wojewodztwa = woj.id_wojewodztwa
        GROUP BY (woj.id_wojewodztwa, w.id_wydawcy)
    )
) analiza,
p_05_wojewodztwo woj,
p_05_wydawca w
WHERE analiza.id_wojewodztwa = woj.id_wojewodztwa(+)
  AND analiza.id_wydawcy = w.id_wydawcy(+)
ORDER BY analiza.id_wojewodztwa, analiza.id_wydawcy;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_wojewodztwo, h_05_wydawca, pola opisowe
SELECT analiza.id_wojewodztwa,
       NVL(woj.nazwa, '(brak woj.)') AS nazwa_woj,
       analiza.id_wydawcy,
       NVL(w.nazwa, '(brak nazwy)') AS nazwa_wydawcy,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.woj_razem, 0), 2) procent
FROM
(
    -- Poziom 2: SUM OVER (PARTITION BY id_wojewodztwa) – suma dla calego wojewodztwa
    SELECT id_wojewodztwa, id_wydawcy, wartosc,
           SUM(wartosc) OVER (PARTITION BY id_wojewodztwa) AS woj_razem
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_wojewodztwa,
               f.id_wydawcy,
               SUM(f.wartosc_netto) AS wartosc
        FROM h_05_fakt_zamowienie f
        GROUP BY (f.id_wojewodztwa, f.id_wydawcy)
    )
) analiza,
h_05_wojewodztwo woj,
h_05_wydawca w
WHERE analiza.id_wojewodztwa = woj.id_wojewodztwa(+)
  AND analiza.id_wydawcy = w.id_wydawcy(+)
ORDER BY analiza.id_wojewodztwa, analiza.id_wydawcy;
