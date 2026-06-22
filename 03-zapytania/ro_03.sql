-- ROLLUP 3 (geografia)
-- Geograficzna analiza zamowien po hierarchii panstwo -> wojewodztwo -> miasto.
-- ROLLUP generuje podsumowania dla kazdego poziomu hierarchii oraz grand total,
-- co pozwala analizowac sprzedaz zarowno globalnie, jak i z dokładnoscia do miasta.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_panstwo -> p_05_wojewodztwo -> p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_forma_platnosci -> p_05_zamowienie (bezposrednio)
-- Miary: srednia_cena, wartosc_netto, liczba_zamowien

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_panstwa,' ') id_panstwa,
    Nvl(pan.nazwa,'~Razem panstwa') panstwo,
    Nvl(d.id_wojewodztwa,' ') id_wojewodztwa,
    Nvl(woj.nazwa,'~Razem woj.') wojewodztwo,
    Nvl(d.id_miasta,' ') id_miasta,
    Nvl(mi.nazwa,'~Razem miasta') miasto,
    d.srednia_cena,
    d.wartosc_netto,
    d.liczba_zamowien
FROM
(
    SELECT
        pan.id_panstwa,
        woj.id_wojewodztwa,
        mi.id_miasta,
        ROUND(AVG(z.cena_jednostkowa),2) AS srednia_cena,
        SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_netto,
        COUNT(*) AS liczba_zamowien
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_kategoria_prasy k,
         p_05_forma_platnosci fp,
         p_05_punkt_sprzedazy ps,
         p_05_ulica u,
         p_05_miasto mi,
         p_05_wojewodztwo woj,
         p_05_panstwo pan
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_kategorii = k.id_kategorii
      AND z.id_formy = fp.id_formy
      AND z.id_punktu = ps.id_punktu
      AND ps.id_ulicy = u.id_ulicy
      AND u.id_miasta = mi.id_miasta
      AND mi.id_wojewodztwa = woj.id_wojewodztwa
      AND woj.id_panstwa = pan.id_panstwa
    GROUP BY ROLLUP (pan.id_panstwa, woj.id_wojewodztwa, mi.id_miasta)
) d,
    p_05_panstwo pan,
    p_05_wojewodztwo woj,
    p_05_miasto mi
WHERE d.id_panstwa = pan.id_panstwa(+)
  AND d.id_wojewodztwa = woj.id_wojewodztwa(+)
  AND d.id_miasta = mi.id_miasta(+)
ORDER BY id_panstwa, id_wojewodztwa, id_miasta;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_panstwo, h_05_wojewodztwo, h_05_miasto, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_panstwa,' ') id_panstwa,
    Nvl(pan.nazwa,'~Razem panstwa') panstwo,
    Nvl(d.id_wojewodztwa,' ') id_wojewodztwa,
    Nvl(woj.nazwa,'~Razem woj.') wojewodztwo,
    Nvl(d.id_miasta,' ') id_miasta,
    Nvl(mi.nazwa,'~Razem miasta') miasto,
    d.srednia_cena,
    d.wartosc_netto,
    d.liczba_zamowien
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, GROUP BY ROLLUP po kluczach geograficznych
    SELECT
        f.id_panstwa,
        f.id_wojewodztwa,
        f.id_miasta,
        ROUND(AVG(f.cena_jednostkowa),2) AS srednia_cena,
        SUM(f.wartosc_netto) AS wartosc_netto,
        COUNT(*) AS liczba_zamowien
    FROM h_05_fakt_zamowienie f
    GROUP BY ROLLUP (f.id_panstwa, f.id_wojewodztwa, f.id_miasta)
) d,
    h_05_panstwo pan,
    h_05_wojewodztwo woj,
    h_05_miasto mi
WHERE d.id_panstwa = pan.id_panstwa(+)
  AND d.id_wojewodztwa = woj.id_wojewodztwa(+)
  AND d.id_miasta = mi.id_miasta(+)
ORDER BY id_panstwa, id_wojewodztwa, id_miasta;
