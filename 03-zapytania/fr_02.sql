-- FUNKCJE RANKINGOWE 2
-- Ranking wydawcow wedlug lacznej wartosci zamowien ich tytulow. Dodatkowo NTILE(3) dzieli wydawcow na 3 grupy: najlepsi, sredni, najslabsi.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_jezyk -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_forma_platnosci  -> p_05_zamowienie (bezposrednio)
-- Miary: kwota (wartosc brutto)

-- ======================== BAZA ========================
SELECT r.Row_Number, r.RANK, r.Dense_Rank, r.NTILE,
       r.id_wydawcy, NVL(w.nazwa, '(brak nazwy)') AS wydawca, r.kwota
FROM
(
    SELECT
        Row_Number()  OVER(ORDER BY d.kwota DESC) Row_Number,
        Rank()        OVER(ORDER BY d.kwota DESC) RANK,
        Dense_Rank()  OVER(ORDER BY d.kwota DESC) Dense_Rank,
        NTILE(3)      OVER(ORDER BY d.kwota DESC) NTILE,
        d.id_wydawcy,
        d.kwota
    FROM
    (
        SELECT w.id_wydawcy,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) kwota
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_wydawca w,
             p_05_jezyk j,
             p_05_forma_platnosci fp
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_wydawcy = w.id_wydawcy
          AND t.id_jezyka = j.id_jezyka
          AND z.id_formy = fp.id_formy
        GROUP BY w.id_wydawcy
    ) d
) r,
p_05_wydawca w
WHERE r.id_wydawcy = w.id_wydawcy(+)
ORDER BY r.RANK;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarem h_05_wydawca, pola opisowe
SELECT r.Row_Number, r.RANK, r.Dense_Rank, r.NTILE,
       r.id_wydawcy, NVL(w.nazwa, '(brak nazwy)') AS wydawca, r.kwota
FROM
(
    -- Poziom 2: funkcje okienkowe na wyniku agregacji
    SELECT
        Row_Number()  OVER(ORDER BY d.kwota DESC) Row_Number,
        Rank()        OVER(ORDER BY d.kwota DESC) RANK,
        Dense_Rank()  OVER(ORDER BY d.kwota DESC) Dense_Rank,
        NTILE(3)      OVER(ORDER BY d.kwota DESC) NTILE,
        d.id_wydawcy,
        d.kwota
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczu
        SELECT f.id_wydawcy,
               SUM(f.wartosc_netto) AS kwota
        FROM h_05_fakt_zamowienie f
        GROUP BY f.id_wydawcy
    ) d
) r,
h_05_wydawca w
WHERE r.id_wydawcy = w.id_wydawcy(+)
ORDER BY r.RANK;
