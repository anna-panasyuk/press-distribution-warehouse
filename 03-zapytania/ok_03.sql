-- OKNA 3
-- Narastajaca (YTD) suma wartosci zamowien dla kazdej kategorii prasy w podziale na miesiace.
-- SUM OVER z ramka ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW liczy sume
-- od stycznia do biezacego miesiaca w obrebie danego roku i kategorii.
-- Tabele slownikowe (3 rozne sciezki do tabeli transakcji):
-- p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
-- p_05_wojewodztwo -> p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
-- p_05_status_zamowienia -> p_05_zamowienie (bezposrednio)
-- Miary: wartosc_miesiac, suma_narastajaco

-- ======================== BAZA ========================
SELECT analiza.id_kategorii,
       NVL(k.nazwa, '(brak nazwy)') AS nazwa_kategorii,
       analiza.rok,
       analiza.miesiac,
       analiza.wartosc_miesiac,
       analiza.suma_narastajaco
FROM
(
    SELECT id_kategorii, rok, miesiac, wartosc_miesiac,
           SUM(wartosc_miesiac) OVER(
               PARTITION BY id_kategorii, rok
               ORDER BY miesiac
               ROWS BETWEEN Unbounded preceding AND current row
           ) suma_narastajaco
    FROM
    (
        SELECT k.id_kategorii,
               EXTRACT(YEAR FROM z.data_zamowienia) rok,
               EXTRACT(MONTH FROM z.data_zamowienia) miesiac,
               SUM(z.ilosc_zamowiona * z.cena_jednostkowa) AS wartosc_miesiac
        FROM p_05_zamowienie z,
             p_05_tytul_prasowy t,
             p_05_kategoria_prasy k,
             p_05_status_zamowienia st,
             p_05_punkt_sprzedazy ps,
             p_05_ulica u,
             p_05_miasto mi,
             p_05_wojewodztwo woj
        WHERE z.id_tytulu = t.id_tytulu
          AND t.id_kategorii = k.id_kategorii
          AND z.id_statusu = st.id_statusu
          AND z.id_punktu = ps.id_punktu
          AND ps.id_ulicy = u.id_ulicy
          AND u.id_miasta = mi.id_miasta
          AND mi.id_wojewodztwa = woj.id_wojewodztwa
        GROUP BY (k.id_kategorii,
                  EXTRACT(YEAR FROM z.data_zamowienia),
                  EXTRACT(MONTH FROM z.data_zamowienia))
    )
) analiza,
p_05_kategoria_prasy k
WHERE analiza.id_kategorii = k.id_kategorii(+)
ORDER BY analiza.id_kategorii, analiza.rok, analiza.miesiac;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_kategoria_prasy, h_05_rok, pola opisowe
SELECT analiza.id_kategorii,
       NVL(k.nazwa, '(brak nazwy)') AS nazwa_kategorii,
       analiza.rok,
       NVL(r.nazwa, analiza.rok) AS nazwa_roku,
       analiza.miesiac,
       analiza.wartosc_miesiac,
       analiza.suma_narastajaco
FROM
(
    -- Poziom 2: SUM OVER z ramka ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW – suma YTD
    SELECT id_kategorii, rok, miesiac, wartosc_miesiac,
           SUM(wartosc_miesiac) OVER(
               PARTITION BY id_kategorii, rok
               ORDER BY miesiac
               ROWS BETWEEN Unbounded preceding AND current row
           ) suma_narastajaco
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_kategorii,
               f.id_roku rok,
               f.id_miesiaca miesiac,
               SUM(f.wartosc_netto) AS wartosc_miesiac
        FROM h_05_fakt_zamowienie f
        GROUP BY (f.id_kategorii, f.id_roku, f.id_miesiaca)
    )
) analiza,
h_05_kategoria_prasy k,
h_05_rok r
WHERE analiza.id_kategorii = k.id_kategorii(+)
  AND analiza.rok = r.id_roku(+)
ORDER BY analiza.id_kategorii, analiza.rok, analiza.miesiac;
