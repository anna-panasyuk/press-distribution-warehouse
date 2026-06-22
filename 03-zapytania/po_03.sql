-- PARTYCJE OBLICZENIOWE 3
-- Wartosc zamowien kazdego punktu sprzedazy w danym kwartale wraz z udzialem procentowym
-- oraz najnizszym i najwyzszym wynikiem w tym kwartale (MIN/MAX OVER PARTITION BY rok, kwartal).
-- Pozwala ocenic pozycje punktu na tle wszystkich punktow w tym samym okresie.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_typ_punktu -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_status_zamowienia -> p_05_zamowienie (bezposrednio)
-- Miary: wartosc, kwartal_razem, procent, min_wartosc, max_wartosc

-- ======================== BAZA ========================
SELECT analiza.id_punktu,
       NVL(ps.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.rok,
       analiza.kwartal,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.kwartal_razem, 0), 2) procent,
       analiza.min_wartosc,
       analiza.max_wartosc
FROM
(
    SELECT id_punktu, rok, kwartal, wartosc,
           SUM(wartosc) OVER (PARTITION BY rok, kwartal) AS kwartal_razem,
           MIN(wartosc) OVER (PARTITION BY rok, kwartal) AS min_wartosc,
           MAX(wartosc) OVER (PARTITION BY rok, kwartal) AS max_wartosc
    FROM
    (
        SELECT ps.id_punktu,
               EXTRACT(YEAR FROM z.data_zamowienia) AS rok,
               TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')) AS kwartal,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_kategoria_prasy k,
             p_05_status_zamowienia st,
             p_05_punkt_sprzedazy ps,
             p_05_typ_punktu tp
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_kategorii = k.id_kategorii
          AND z.id_statusu = st.id_statusu
          AND z.id_punktu = ps.id_punktu
          AND ps.id_typu = tp.id_typu
        GROUP BY (ps.id_punktu,
                  EXTRACT(YEAR FROM z.data_zamowienia),
                  TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')))
    )
) analiza,
p_05_punkt_sprzedazy ps
WHERE analiza.id_punktu = ps.id_punktu(+)
ORDER BY analiza.rok, analiza.kwartal, analiza.id_punktu;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_punkt, h_05_rok, h_05_kwartal, pola opisowe
SELECT analiza.id_punktu,
       NVL(p.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.rok,
       NVL(r.nazwa, analiza.rok) AS nazwa_roku,
       analiza.kwartal,
       NVL(kw.nazwa, analiza.kwartal) AS nazwa_kwartalu,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.kwartal_razem, 0), 2) procent,
       analiza.min_wartosc,
       analiza.max_wartosc
FROM
(
    -- Poziom 2: SUM/MIN/MAX OVER (PARTITION BY rok, kwartal) – wartosci wzgledne w kwartale
    SELECT id_punktu, rok, kwartal, wartosc,
           SUM(wartosc) OVER (PARTITION BY rok, kwartal) AS kwartal_razem,
           MIN(wartosc) OVER (PARTITION BY rok, kwartal) AS min_wartosc,
           MAX(wartosc) OVER (PARTITION BY rok, kwartal) AS max_wartosc
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_punktu,
               f.id_roku AS rok,
               f.id_kwartalu AS kwartal,
               SUM(f.wartosc_netto) AS wartosc
        FROM h_05_fakt_zamowienie f
        GROUP BY (f.id_punktu, f.id_roku, f.id_kwartalu)
    )
) analiza,
h_05_punkt p,
h_05_rok r,
h_05_kwartal kw
WHERE analiza.id_punktu = p.id_punktu(+)
  AND analiza.rok = r.id_roku(+)
  AND analiza.kwartal = kw.id_kwartalu(+)
ORDER BY analiza.rok, analiza.kwartal, analiza.id_punktu;
