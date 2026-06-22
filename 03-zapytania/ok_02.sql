-- Dla kazdego wydawcy w kazdym kwartale:
--   wartosc biezaca, poprzedni i nastepny kwartal (LAG/LEAD),
--   najlepszy i najgorszy kwartal (FIRST_VALUE/LAST_VALUE).
--   ROWS BETWEEN Unbounded preceding AND Unbounded following
--   zapewnia poprawne wyliczenie min/max w calej partycji.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
--   p_05_wydawca -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_jezyk -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_forma_platnosci  -> p_05_zamowienie (bezposrednio)
-- Miary: wartosc, poprzedni, nastepny, najlepszy, najgorszy

-- ======================== BAZA ========================
SELECT analiza.id_wydawcy,
       NVL(w.nazwa, '(brak nazwy)') AS nazwa_wydawcy,
       analiza.rok,
       analiza.kwartal,
       analiza.poprzedni_kwartal,
       analiza.wartosc AS obecna,
       analiza.nastepny_kwartal,
       analiza.najlepszy_kwartal,
       analiza.najgorszy_kwartal
FROM
(
    SELECT id_wydawcy, rok, kwartal, wartosc,
           LAG(wartosc,1)  OVER(PARTITION BY id_wydawcy ORDER BY rok, kwartal) AS poprzedni_kwartal,
           LEAD(wartosc,1) OVER(PARTITION BY id_wydawcy ORDER BY rok, kwartal) AS nastepny_kwartal,
           First_Value(wartosc) OVER(PARTITION BY id_wydawcy ORDER BY wartosc DESC
               ROWS BETWEEN Unbounded preceding AND Unbounded following) AS najlepszy_kwartal,
           Last_Value(wartosc) OVER(PARTITION BY id_wydawcy ORDER BY wartosc DESC
               ROWS BETWEEN Unbounded preceding AND Unbounded following) AS najgorszy_kwartal
    FROM
    (
        SELECT w.id_wydawcy,
               EXTRACT(YEAR FROM z.data_zamowienia) rok,
               TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')) kwartal,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_wydawca w,
             p_05_jezyk j,
             p_05_forma_platnosci fp
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_wydawcy = w.id_wydawcy
          AND t.id_jezyka = j.id_jezyka
          AND z.id_formy = fp.id_formy
        GROUP BY (w.id_wydawcy,
                  EXTRACT(YEAR FROM z.data_zamowienia),
                  TO_NUMBER(TO_CHAR(z.data_zamowienia, 'Q')))
    )
) analiza,
p_05_wydawca w
WHERE analiza.id_wydawcy = w.id_wydawcy(+)
ORDER BY analiza.id_wydawcy, analiza.rok, analiza.kwartal;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_wydawca, h_05_rok, h_05_kwartal, pola opisowe
SELECT analiza.id_wydawcy,
       NVL(w.nazwa, '(brak nazwy)') AS nazwa_wydawcy,
       analiza.rok,
       NVL(r.nazwa, analiza.rok) AS nazwa_roku,
       analiza.kwartal,
       NVL(kw.nazwa, analiza.kwartal) AS nazwa_kwartalu,
       analiza.poprzedni_kwartal,
       analiza.wartosc AS obecna,
       analiza.nastepny_kwartal,
       analiza.najlepszy_kwartal,
       analiza.najgorszy_kwartal
FROM
(
    -- Poziom 2: LAG/LEAD/FIRST_VALUE/LAST_VALUE OVER (PARTITION BY id_wydawcy) – trendy kwartalne
    SELECT id_wydawcy, rok, kwartal, wartosc,
           LAG(wartosc,1)  OVER(PARTITION BY id_wydawcy ORDER BY rok, kwartal) AS poprzedni_kwartal,
           LEAD(wartosc,1) OVER(PARTITION BY id_wydawcy ORDER BY rok, kwartal) AS nastepny_kwartal,
           First_Value(wartosc) OVER(PARTITION BY id_wydawcy ORDER BY wartosc DESC
               ROWS BETWEEN Unbounded preceding AND Unbounded following) AS najlepszy_kwartal,
           Last_Value(wartosc) OVER(PARTITION BY id_wydawcy ORDER BY wartosc DESC
               ROWS BETWEEN Unbounded preceding AND Unbounded following) AS najgorszy_kwartal
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_wydawcy,
               f.id_roku rok,
               f.id_kwartalu kwartal,
               SUM(f.wartosc_netto) AS wartosc
        FROM h_05_fakt_zamowienie f
        GROUP BY (f.id_wydawcy, f.id_roku, f.id_kwartalu)
    )
) analiza,
h_05_wydawca w,
h_05_rok r,
h_05_kwartal kw
WHERE analiza.id_wydawcy = w.id_wydawcy(+)
  AND analiza.rok = r.id_roku(+)
  AND analiza.kwartal = kw.id_kwartalu(+)
ORDER BY analiza.id_wydawcy, analiza.rok, analiza.kwartal;
