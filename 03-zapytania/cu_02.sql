-- CUBE 2
-- Wartosc zamowien we wszystkich kombinacjach wydawcy i formy platnosci. CUBE generuje 2^2 = 4 podsumowania.
-- Pozwala sprawdzic ktora forma platnosci dominuje u ktorego wydawcy i czy sa roznice w wartosciach zamowien.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
-- p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
-- p_05_forma_platnosci  -> p_05_zamowienie (bezposrednio)
-- p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy-> p_05_zamowienie
-- Miary: wartosc_netto, ilosc_zamowiona, liczba_zamowien

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_formy,' ') id_formy,
    Nvl(fp.nazwa,'~Razem formy') forma_platnosci,
    d.wartosc_netto,
    d.ilosc_zam,
    d.liczba_zamowien
FROM
(
    SELECT
        w.id_wydawcy,
        fp.id_formy,
        SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_netto,
        SUM(z.ilosc_zamowiona) AS ilosc_zam,
        COUNT(*) AS liczba_zamowien
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_wydawca w,
         p_05_forma_platnosci fp,
         p_05_punkt_sprzedazy ps,
         p_05_ulica u,
         p_05_miasto mi
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_wydawcy = w.id_wydawcy
      AND z.id_formy = fp.id_formy
      AND z.id_punktu = ps.id_punktu
      AND ps.id_ulicy = u.id_ulicy
      AND u.id_miasta = mi.id_miasta
    GROUP BY CUBE (w.id_wydawcy, fp.id_formy)
) d,
    p_05_wydawca w,
    p_05_forma_platnosci fp
WHERE d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_formy = fp.id_formy(+)
ORDER BY id_wydawcy, id_formy;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_wydawca, h_05_forma_platnosci, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_formy,' ') id_formy,
    Nvl(fp.nazwa,'~Razem formy') forma_platnosci,
    d.wartosc_netto,
    d.ilosc_zam,
    d.liczba_zamowien
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, GROUP BY CUBE po kluczach
    SELECT
        f.id_wydawcy,
        f.id_formy,
        SUM(f.wartosc_netto) AS wartosc_netto,
        SUM(f.ilosc_zamowiona) AS ilosc_zam,
        COUNT(*) AS liczba_zamowien
    FROM h_05_fakt_zamowienie f
    GROUP BY CUBE (f.id_wydawcy, f.id_formy)
) d,
    h_05_wydawca w,
    h_05_forma_platnosci fp
WHERE d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_formy = fp.id_formy(+)
ORDER BY id_wydawcy, id_formy;
