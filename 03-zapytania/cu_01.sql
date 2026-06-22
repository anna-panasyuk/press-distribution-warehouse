-- CUBE
-- Wartosc zamowien we wszystkich kombinacjach kategorii prasy i typu punktu sprzedazy.
-- CUBE generuje 2^2 = 4 podsumowania: per kategoria+typ, per kategoria, per typ, grand total.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_typ_punktu -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_jezyk -> p_05_tytul_prasowy -> p_05_zamowienie
-- Miary: wartosc_netto, ilosc_zamowiona, srednia_cena

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_kategorii,' ') id_kategorii,
    Nvl(k.nazwa,'~Razem kategorie') kategoria,
    Nvl(d.id_typu,' ') id_typu,
    Nvl(tp.nazwa,'~Razem typy') typ_punktu,
    d.wartosc_netto,
    d.ilosc_zam,
    d.srednia_cena
FROM
(
    SELECT
        k.id_kategorii,
        tp.id_typu,
        SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_netto,
        SUM(z.ilosc_zamowiona) AS ilosc_zam,
        ROUND(AVG(z.cena_jednostkowa),2) AS srednia_cena
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_kategoria_prasy k,
         p_05_jezyk j,
         p_05_punkt_sprzedazy ps,
         p_05_typ_punktu tp
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_kategorii = k.id_kategorii
      AND t.id_jezyka = j.id_jezyka
      AND z.id_punktu = ps.id_punktu
      AND ps.id_typu = tp.id_typu
    GROUP BY CUBE (k.id_kategorii, tp.id_typu)
) d,
    p_05_kategoria_prasy k,
    p_05_typ_punktu tp
WHERE d.id_kategorii = k.id_kategorii(+)
  AND d.id_typu = tp.id_typu(+)
ORDER BY id_kategorii, id_typu;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_kategoria_prasy, h_05_typ_punktu, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_kategorii,' ') id_kategorii,
    Nvl(k.nazwa,'~Razem kategorie') kategoria,
    Nvl(d.id_typu,' ') id_typu,
    Nvl(tp.nazwa,'~Razem typy') typ_punktu,
    d.wartosc_netto,
    d.ilosc_zam,
    d.srednia_cena
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, GROUP BY CUBE po kluczach
    SELECT
        f.id_kategorii,
        f.id_typu,
        SUM(f.wartosc_netto) AS wartosc_netto,
        SUM(f.ilosc_zamowiona) AS ilosc_zam,
        ROUND(AVG(f.cena_jednostkowa),2) AS srednia_cena
    FROM h_05_fakt_zamowienie f
    GROUP BY CUBE (f.id_kategorii, f.id_typu)
) d,
    h_05_kategoria_prasy k,
    h_05_typ_punktu tp
WHERE d.id_kategorii = k.id_kategorii(+)
  AND d.id_typu = tp.id_typu(+)
ORDER BY id_kategorii, id_typu;
