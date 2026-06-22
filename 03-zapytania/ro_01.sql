-- ROLLUP 1
-- Hierarchiczne podsumowanie wartosci zamowien po miescie, kategorii prasy i wydawcy.
-- ROLLUP generuje 4 poziomy agregacji: szczegol (miasto+kategoria+wydawca),
-- per miasto+kategoria, per miasto oraz grand total (wszystkie NULL).
-- Wiersze podsumowujace oznaczane sa etykieta "~Razem ..." za pomoca NVL.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_kategoria_prasy  -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- Miary: wartosc_netto, ilosc_zamowiona, ilosc_dostarczona
-- ROLLUP 4 poziomow: miasto+kategoria+wydawca+tytul, miasto+kategoria+wydawca, miasto+kategoria, miasto, grand total

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_miasta,' ') id_miasta,
    Nvl(mi.nazwa,'~Razem miasta') miasto,
    Nvl(d.id_kategorii,' ') id_kategorii,
    Nvl(k.nazwa,'~Razem kategorie') kategoria,
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_tytulu,' ') id_tytulu,
    Nvl(tyt.nazwa,'~Razem tytuly') tytul,
    d.wartosc_netto,
    d.ilosc_zam,
    d.ilosc_dost
FROM
(
    SELECT
        mi.id_miasta,
        k.id_kategorii,
        w.id_wydawcy,
        t.id_tytulu,
        SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_netto,
        SUM(z.ilosc_zamowiona) AS ilosc_zam,
        SUM(NVL(z.ilosc_dostarczona,0)) AS ilosc_dost
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_kategoria_prasy k,
         p_05_wydawca w,
         p_05_punkt_sprzedazy ps,
         p_05_ulica u,
         p_05_miasto mi
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_kategorii = k.id_kategorii
      AND t.id_wydawcy = w.id_wydawcy
      AND z.id_punktu = ps.id_punktu
      AND ps.id_ulicy = u.id_ulicy
      AND u.id_miasta = mi.id_miasta
    GROUP BY ROLLUP (mi.id_miasta, k.id_kategorii, w.id_wydawcy, t.id_tytulu)
) d,
    p_05_miasto mi,
    p_05_kategoria_prasy k,
    p_05_wydawca w,
    p_05_tytul_prasowy tyt
WHERE d.id_miasta = mi.id_miasta(+)
  AND d.id_kategorii = k.id_kategorii(+)
  AND d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_tytulu = tyt.id_tytulu(+)
ORDER BY id_miasta, id_kategorii, id_wydawcy, id_tytulu;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_miasto, h_05_kategoria_prasy, h_05_wydawca, h_05_tytul, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_miasta,' ') id_miasta,
    Nvl(mi.nazwa,'~Razem miasta') miasto,
    Nvl(d.id_kategorii,' ') id_kategorii,
    Nvl(k.nazwa,'~Razem kategorie') kategoria,
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_tytulu,' ') id_tytulu,
    Nvl(tyt.nazwa,'~Razem tytuly') tytul,
    d.wartosc_netto,
    d.ilosc_zam,
    d.ilosc_dost
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, GROUP BY ROLLUP po kluczach
    SELECT
        f.id_miasta,
        f.id_kategorii,
        f.id_wydawcy,
        f.id_tytulu,
        SUM(f.wartosc_netto) AS wartosc_netto,
        SUM(f.ilosc_zamowiona) AS ilosc_zam,
        SUM(NVL(f.ilosc_dostarczona,0)) AS ilosc_dost
    FROM h_05_fakt_zamowienie f
    GROUP BY ROLLUP (f.id_miasta, f.id_kategorii, f.id_wydawcy, f.id_tytulu)
) d,
    h_05_miasto mi,
    h_05_kategoria_prasy k,
    h_05_wydawca w,
    h_05_tytul tyt
WHERE d.id_miasta = mi.id_miasta(+)
  AND d.id_kategorii = k.id_kategorii(+)
  AND d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_tytulu = tyt.id_tytulu(+)
ORDER BY id_miasta, id_kategorii, id_wydawcy, id_tytulu;
