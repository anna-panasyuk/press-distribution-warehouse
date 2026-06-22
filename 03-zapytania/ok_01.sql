-- OKNA 1
-- Analiza kwartalnej wartosci zamowien dla kazdego punktu sprzedazy.
-- LAG/LEAD pozwalaja zobaczyc w tym samym wierszu wartosc z poprzedniego i nastepnego kwartalu, co ulatwia wykrywanie trendow wzrostowych lub spadkowych.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_typ_punktu  -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- Miary: wartosc biezaca, poprzedni_kwartal, nastepny_kwartal

-- ======================== BAZA ========================
SELECT analiza.id_punktu,
       NVL(ps.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.rok,
       analiza.kwartal,
       analiza.poprzedni_kwartal,
       analiza.wartosc AS obecna,
       analiza.nastepny_kwartal
FROM
(
    SELECT id_punktu, rok, kwartal, wartosc,
           LAG(wartosc,1)  OVER(PARTITION BY id_punktu ORDER BY rok, kwartal) AS poprzedni_kwartal,
           LEAD(wartosc,1) OVER(PARTITION BY id_punktu ORDER BY rok, kwartal) AS nastepny_kwartal
    FROM
    (
        SELECT ps.id_punktu,
               EXTRACT(YEAR FROM z.data_zamowienia) rok,
               TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')) kwartal,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc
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
        GROUP BY (ps.id_punktu,
                  EXTRACT(YEAR FROM z.data_zamowienia),
                  TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')))
    )
) analiza,
p_05_punkt_sprzedazy ps
WHERE analiza.id_punktu = ps.id_punktu(+)
ORDER BY analiza.id_punktu, analiza.rok, analiza.kwartal;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_punkt, h_05_rok, h_05_kwartal, pola opisowe
SELECT analiza.id_punktu,
       NVL(p.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.rok,
       NVL(r.nazwa, analiza.rok) AS nazwa_roku,
       analiza.kwartal,
       NVL(kw.nazwa, analiza.kwartal) AS nazwa_kwartalu,
       analiza.poprzedni_kwartal,
       analiza.wartosc AS obecna,
       analiza.nastepny_kwartal
FROM
(
    -- Poziom 2: LAG/LEAD OVER (PARTITION BY id_punktu) - poprzedni i nastepny kwartal
    SELECT id_punktu, rok, kwartal, wartosc,
           LAG(wartosc,1)  OVER(PARTITION BY id_punktu ORDER BY rok, kwartal) AS poprzedni_kwartal,
           LEAD(wartosc,1) OVER(PARTITION BY id_punktu ORDER BY rok, kwartal) AS nastepny_kwartal
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_punktu,
               f.id_roku rok,
               f.id_kwartalu kwartal,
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
ORDER BY analiza.id_punktu, analiza.rok, analiza.kwartal;



