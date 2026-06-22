-- CUBE 3
-- Wartosc zamowien we wszystkich kombinacjach jezyka tytulu i statusu zamowienia. CUBE generuje 2^2 = 4.
-- Przydatne do analizy czy jezyk tytulu wplywa na wskaznik realizacji zamowien (status Dostarczone vs Anulowane itp.)
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_jezyk -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_status_zamowienia -> p_05_zamowienie (bezposrednio)
--   p_05_wojewodztwo -> p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- Miary: wartosc_netto, ilosc_zamowiona, ilosc_dostarczona

-- ======================== BAZA ========================
SELECT
    Nvl(d.id_jezyka,' ') id_jezyka,
    Nvl(j.nazwa,'~Razem jezyki') jezyk,
    Nvl(d.id_statusu,' ') id_statusu,
    Nvl(st.nazwa,'~Razem statusy') status_zam,
    d.wartosc_netto,
    d.ilosc_zam,
    d.ilosc_dost
FROM
(
    SELECT
        j.id_jezyka,
        st.id_statusu,
        SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_netto,
        SUM(z.ilosc_zamowiona) AS ilosc_zam,
        SUM(NVL(z.ilosc_dostarczona,0)) AS ilosc_dost
    FROM p_05_zamowienie z,
         p_05_tytul_prasowy t,
         p_05_jezyk j,
         p_05_status_zamowienia st,
         p_05_punkt_sprzedazy ps,
         p_05_ulica u,
         p_05_miasto mi,
         p_05_wojewodztwo woj
    WHERE z.id_tytulu = t.id_tytulu
      AND t.id_jezyka = j.id_jezyka
      AND z.id_statusu = st.id_statusu
      AND z.id_punktu = ps.id_punktu
      AND ps.id_ulicy = u.id_ulicy
      AND u.id_miasta = mi.id_miasta
      AND mi.id_wojewodztwa = woj.id_wojewodztwa
    GROUP BY CUBE (j.id_jezyka, st.id_statusu)
) d,
    p_05_jezyk j,
    p_05_status_zamowienia st
WHERE d.id_jezyka = j.id_jezyka(+)
  AND d.id_statusu = st.id_statusu(+)
ORDER BY id_jezyka, id_statusu;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_jezyk, h_05_status_zamowienia, pola opisowe
-- (brak poziomu 2)
SELECT
    Nvl(d.id_jezyka,' ') id_jezyka,
    Nvl(j.nazwa,'~Razem jezyki') jezyk,
    Nvl(d.id_statusu,' ') id_statusu,
    Nvl(st.nazwa,'~Razem statusy') status_zam,
    d.wartosc_netto,
    d.ilosc_zam,
    d.ilosc_dost
FROM
(
    -- Poziom 1: agregacja z tabeli faktow, GROUP BY CUBE po kluczach
    SELECT
        f.id_jezyka,
        f.id_statusu,
        SUM(f.wartosc_netto) AS wartosc_netto,
        SUM(f.ilosc_zamowiona) AS ilosc_zam,
        SUM(NVL(f.ilosc_dostarczona,0)) AS ilosc_dost
    FROM h_05_fakt_zamowienie f
    GROUP BY CUBE (f.id_jezyka, f.id_statusu)
) d,
    h_05_jezyk j,
    h_05_status_zamowienia st
WHERE d.id_jezyka = j.id_jezyka(+)
  AND d.id_statusu = st.id_statusu(+)
ORDER BY id_jezyka, id_statusu;
