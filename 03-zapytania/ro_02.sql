-- ROLLUP 2 (czesciowy)
-- Wskaznik realizacji zamowien (procent dostarczonych) dla kazdego wydawcy
-- w rozbiciu na jezyk tytulu i typ punktu sprzedazy.
-- Czesciowy ROLLUP: wydawca pozostaje stalym wymiarem, a ROLLUP dziala
-- tylko na jezyku i typie punktu — generuje 3 poziomy zamiast pelnych 4.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_jezyk -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_typ_punktu -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- Miary: ilosc_dostarczona, ilosc_zamowiona, procent_realizacji

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_jezyka,' ') id_jezyka,
    Nvl(j.nazwa,'~Razem jezyki') jezyk,
    Nvl(d.id_typu,' ') id_typu,
    Nvl(tp.nazwa,'~Razem typy') typ_punktu,
    d.ilosc_dost,
    d.ilosc_zam,
    d.procent_realizacji
FROM
(
    SELECT
        w.id_wydawcy,
        j.id_jezyka,
        tp.id_typu,
        SUM(NVL(z.ilosc_dostarczona,0)) AS ilosc_dost,
        SUM(z.ilosc_zamowiona) AS ilosc_zam,
        ROUND(SUM(NVL(z.ilosc_dostarczona,0)) /
              NULLIF(SUM(z.ilosc_zamowiona),0) * 100, 2) AS procent_realizacji
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_wydawca w,
         p_05_jezyk j,
         p_05_punkt_sprzedazy ps,
         p_05_typ_punktu tp
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_wydawcy = w.id_wydawcy
      AND t.id_jezyka = j.id_jezyka
      AND z.id_punktu = ps.id_punktu
      AND ps.id_typu = tp.id_typu
    GROUP BY w.id_wydawcy, ROLLUP(j.id_jezyka, tp.id_typu)
) d,
    p_05_wydawca w,
    p_05_jezyk j,
    p_05_typ_punktu tp
WHERE d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_jezyka = j.id_jezyka(+)
  AND d.id_typu = tp.id_typu(+)
ORDER BY id_wydawcy, id_jezyka, id_typu;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_wydawca, h_05_jezyk, h_05_typ_punktu, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_wydawcy,' ') id_wydawcy,
    Nvl(w.nazwa,'~Razem wydawcy') wydawca,
    Nvl(d.id_jezyka,' ') id_jezyka,
    Nvl(j.nazwa,'~Razem jezyki') jezyk,
    Nvl(d.id_typu,' ') id_typu,
    Nvl(tp.nazwa,'~Razem typy') typ_punktu,
    d.ilosc_dost,
    d.ilosc_zam,
    d.procent_realizacji
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, czesciowy ROLLUP po kluczach
    SELECT
        f.id_wydawcy,
        f.id_jezyka,
        f.id_typu,
        SUM(NVL(f.ilosc_dostarczona,0)) AS ilosc_dost,
        SUM(f.ilosc_zamowiona) AS ilosc_zam,
        ROUND(SUM(NVL(f.ilosc_dostarczona,0)) /
              NULLIF(SUM(f.ilosc_zamowiona),0) * 100, 2) AS procent_realizacji
    FROM h_05_fakt_zamowienie f
    GROUP BY f.id_wydawcy, ROLLUP(f.id_jezyka, f.id_typu)
) d,
    h_05_wydawca w,
    h_05_jezyk j,
    h_05_typ_punktu tp
WHERE d.id_wydawcy = w.id_wydawcy(+)
  AND d.id_jezyka = j.id_jezyka(+)
  AND d.id_typu = tp.id_typu(+)
ORDER BY id_wydawcy, id_jezyka, id_typu;
