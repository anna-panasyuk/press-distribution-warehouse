-- FUNKCJE RANKINGOWE 1
-- Ranking punktow sprzedazy wedlug lacznej wartosci zamowien.
-- Pokazuje pozycje kazdego punktu uzywajac ROW_NUMBER, RANK i DENSE_RANK.
-- Roznica miedzy RANK a DENSE_RANK widoczna, gdy kilka punktow ma ten sam wynik.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_typ_punktu -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- Miary: kwota (wartosc brutto)

-- ======================== BAZA ========================
SELECT r.Row_Number, r.RANK, r.Dense_Rank,
       r.id_punktu, NVL(ps.nazwa, '(brak nazwy)') AS nazwa_punktu, r.kwota
FROM
(
    SELECT
        Row_Number() OVER(ORDER BY d.kwota DESC) Row_Number,
        Rank()       OVER(ORDER BY d.kwota DESC) RANK,
        Dense_Rank() OVER(ORDER BY d.kwota DESC) Dense_Rank,
        d.id_punktu,
        d.kwota
    FROM
    (
        SELECT ps.id_punktu,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) kwota
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_kategoria_prasy k,
             p_05_punkt_sprzedazy ps,
             p_05_typ_punktu tp,
             p_05_ulica u,
             p_05_miasto mi
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_kategorii = k.id_kategorii
          AND z.id_punktu = ps.id_punktu
          AND ps.id_typu = tp.id_typu
          AND ps.id_ulicy = u.id_ulicy
          AND u.id_miasta = mi.id_miasta
        GROUP BY ps.id_punktu
    ) d
) r,
p_05_punkt_sprzedazy ps
WHERE r.id_punktu = ps.id_punktu(+)
ORDER BY r.RANK;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarem h_05_punkt, pola opisowe
SELECT r.Row_Number, r.RANK, r.Dense_Rank,
       r.id_punktu, NVL(p.nazwa, '(brak nazwy)') AS nazwa_punktu, r.kwota
FROM
(
    -- Poziom 2: funkcje okienkowe na wyniku agregacji
    SELECT
        Row_Number() OVER(ORDER BY d.kwota DESC) Row_Number,
        Rank()       OVER(ORDER BY d.kwota DESC) RANK,
        Dense_Rank() OVER(ORDER BY d.kwota DESC) Dense_Rank,
        d.id_punktu,
        d.kwota
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczu
        SELECT f.id_punktu,
               SUM(f.wartosc_netto) AS kwota
        FROM h_05_fakt_zamowienie f
        GROUP BY f.id_punktu
    ) d
) r,
h_05_punkt p
WHERE r.id_punktu = p.id_punktu(+)
ORDER BY r.RANK;
