-- PARTYCJE OBLICZENIOWE 1
-- Udzial procentowy kazdej kategorii prasy w lacznej wartosci zamowien danego punktu sprzedazy,
-- z podzialem na pracownikow i ich stanowiska.
-- SUM OVER (PARTITION BY id_punktu) oblicza sume dla calego punktu bez zwijania wierszy,
-- co pozwala jednoczesnie pokazac wartosc szczegolowa i sume grupowa w tym samym zapytaniu.
-- Tabele slownikowe (4 rozne sciezki do tabeli transakcji):
--   p_05_kategoria_prasy -> p_05_tytul_prasowy -> p_05_zamowienie
--   p_05_typ_punktu -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_miasto -> p_05_ulica -> p_05_punkt_sprzedazy -> p_05_zamowienie
--   p_05_stanowisko -> p_05_pracownik -> p_05_zamowienie
-- Miary: wartosc, punkt_razem, procent

-- ======================== BAZA ========================
SELECT analiza.id_punktu,
       NVL(ps.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.id_kategorii,
       NVL(k.nazwa, '(brak kategorii)') AS nazwa_kategorii,
       analiza.id_pracownika,
       NVL(pra.nazwisko || ' ' || pra.imie, '(brak pracownika)') AS pracownik,
       NVL(sta.nazwa, '(brak stanowiska)') AS stanowisko,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.punkt_razem, 0), 2) procent
FROM
(
    SELECT id_punktu, id_kategorii, id_pracownika, wartosc,
           SUM(wartosc) OVER (PARTITION BY id_punktu) AS punkt_razem
    FROM
    (
        SELECT ps.id_punktu,
               k.id_kategorii,
               z.id_pracownika,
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
        GROUP BY (ps.id_punktu, k.id_kategorii, z.id_pracownika)
    )
) analiza,
p_05_punkt_sprzedazy ps,
p_05_kategoria_prasy k,
p_05_pracownik pra,
p_05_stanowisko sta
WHERE analiza.id_punktu    = ps.id_punktu(+)
  AND analiza.id_kategorii = k.id_kategorii(+)
  AND analiza.id_pracownika = pra.id_pracownika(+)
  AND pra.id_stanowiska    = sta.id_stanowiska(+)
ORDER BY analiza.id_punktu, analiza.id_kategorii, analiza.id_pracownika;

-- ======================== HURTOWNIA ========================
-- Poziom 3: JOIN z wymiarami h_05_punkt, h_05_kategoria_prasy, h_05_pracownik, h_05_stanowisko
SELECT analiza.id_punktu,
       NVL(p.nazwa, '(brak nazwy)') AS nazwa_punktu,
       analiza.id_kategorii,
       NVL(k.nazwa, '(brak kategorii)') AS nazwa_kategorii,
       analiza.id_pracownika,
       NVL(pra.nazwisko_imie, '(brak pracownika)') AS pracownik,
       NVL(sta.nazwa, '(brak stanowiska)') AS stanowisko,
       analiza.wartosc,
       ROUND(100 * analiza.wartosc / NULLIF(analiza.punkt_razem, 0), 2) procent
FROM
(
    -- Poziom 2: SUM OVER (PARTITION BY id_punktu) – suma dla calego punktu bez zwijania
    SELECT id_punktu, id_kategorii, id_pracownika, id_stanowiska, wartosc,
           SUM(wartosc) OVER (PARTITION BY id_punktu) AS punkt_razem
    FROM
    (
        -- Poziom 1: agregacja wylacznie z tabeli faktow, GROUP BY po kluczach
        SELECT f.id_punktu,
               f.id_kategorii,
               f.id_pracownika,
               f.id_stanowiska,
               SUM(f.wartosc_netto) AS wartosc
        FROM h_05_fakt_zamowienie f
        GROUP BY (f.id_punktu, f.id_kategorii, f.id_pracownika, f.id_stanowiska)
    )
) analiza,
h_05_punkt p,
h_05_kategoria_prasy k,
h_05_pracownik pra,
h_05_stanowisko sta
WHERE analiza.id_punktu    = p.id_punktu(+)
  AND analiza.id_kategorii = k.id_kategorii(+)
  AND analiza.id_pracownika = pra.id_pracownika(+)
  AND analiza.id_stanowiska = sta.id_stanowiska(+)
ORDER BY analiza.id_punktu, analiza.id_kategorii, analiza.id_pracownika;
