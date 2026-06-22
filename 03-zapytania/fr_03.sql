-- FUNKCJE RANKINGOWE 3
-- Ranking kategorii prasy w obrebie kazdego miasta wedlug wartosci zamowien.
-- RANK resetuje sie dla kazdego miasta (PARTITION BY id_miasta), co pozwala
-- porownac, ktora kategoria dominuje lokalnie w kazdym miescie.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_status_zamowienia -> p_05_zamowienie (bezposrednio)
-- Miary: kwota (wartosc brutto)

-- ======================== BAZA ========================
SELECT r.ranking, r.id_miasta, NVL(mi.nazwa, '(brak miasta)') AS miasto,
       r.id_kategorii, NVL(k.nazwa, '(brak kategorii)') AS kategoria,
       r.id_klienta, NVL(kl.nazwisko || ' ' || kl.imie, '(brak klienta)') AS klient,
       r.kwota
FROM
(
    SELECT
        Rank() OVER(PARTITION BY d.id_miasta, d.id_kategorii ORDER BY d.kwota DESC) ranking,
        d.id_miasta,
        d.id_kategorii,
        d.id_klienta,
        d.kwota
    FROM
    (
        SELECT mi.id_miasta,
               k.id_kategorii,
               z.id_klienta,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) kwota
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_kategoria_prasy k,
             p_05_status_zamowienia st,
             p_05_punkt_sprzedazy ps,
             p_05_ulica u,
             p_05_miasto mi
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_kategorii = k.id_kategorii
          AND z.id_statusu = st.id_statusu
          AND z.id_punktu = ps.id_punktu
          AND ps.id_ulicy = u.id_ulicy
          AND u.id_miasta = mi.id_miasta
        GROUP BY mi.id_miasta, k.id_kategorii, z.id_klienta
    ) d
) r,
p_05_miasto mi,
p_05_kategoria_prasy k,
p_05_klient kl
WHERE r.id_miasta = mi.id_miasta(+)
  AND r.id_kategorii = k.id_kategorii(+)
  AND r.id_klienta = kl.id_klienta(+)
ORDER BY r.id_miasta, r.id_kategorii, r.ranking;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_miasto, h_05_kategoria_prasy, h_05_klient
SELECT r.ranking, r.id_miasta, NVL(mi.nazwa, '(brak miasta)') AS miasto,
       r.id_kategorii, NVL(k.nazwa, '(brak kategorii)') AS kategoria,
       r.id_klienta, NVL(kl.nazwisko_imie, '(brak klienta)') AS klient,
       r.kwota
FROM
(
    -- Poziom 2: RANK z PARTITION BY (miasto, kategoria) — ranking klientow w danej kategorii i miescie
    SELECT
        Rank() OVER(PARTITION BY d.id_miasta, d.id_kategorii ORDER BY d.kwota DESC) ranking,
        d.id_miasta,
        d.id_kategorii,
        d.id_klienta,
        d.kwota
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_miasta,
               f.id_kategorii,
               f.id_klienta,
               SUM(f.wartosc_netto) AS kwota
        FROM h_05_fakt_zamowienie f
        GROUP BY f.id_miasta, f.id_kategorii, f.id_klienta
    ) d
) r,
h_05_miasto mi,
h_05_kategoria_prasy k,
h_05_klient kl
WHERE r.id_miasta = mi.id_miasta(+)
  AND r.id_kategorii = k.id_kategorii(+)
  AND r.id_klienta = kl.id_klienta(+)
ORDER BY r.id_miasta, r.id_kategorii, r.ranking;




