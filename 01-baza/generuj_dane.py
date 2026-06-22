#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Generuje pliki CSV do bazy p_05 (firma dystrybuujaca prase).
Uruchomienie:
    python3 generuj_dane.py

Wynikowe pliki CSV laduja w podkatalogu csv/ obok skryptu
oraz w dane_baza/csv/ (uzywane przez pliki .ctl).

Format kolumn CSV jest zgodny z plikami .ctl w dane_baza/:
  p_05_tytul_prasowy : id_tytulu, nazwa, cena_okladkowa, id_wydawcy, id_kategorii, id_jezyka
  p_05_wydawca       : id_wydawcy, nazwa, nip, id_ulicy, nr_domu, telefon, email
  pozostale tabele   : zgodne z definicja w baza.sql
"""

import csv, random, os, shutil
from datetime import date, timedelta

random.seed(42)
OUTDIR     = "csv"
OUTDIR_CTL = os.path.join("dane_baza", "csv")
os.makedirs(OUTDIR, exist_ok=True)
os.makedirs(OUTDIR_CTL, exist_ok=True)

def write(fname, rows):
    for outdir in (OUTDIR, OUTDIR_CTL):
        path = os.path.join(outdir, fname)
        with open(path, "w", newline="", encoding="utf-8") as f:
            csv.writer(f, quoting=csv.QUOTE_MINIMAL).writerows(rows)
    print(f"  {fname:45s} {len(rows):>7} wierszy")

print("=== Generowanie danych CSV ===\n")

# ── SLOWNIKI GEOGRAFICZNE ─────────────────────────────────────────────────────

panstwa = [(i+1, n) for i,n in enumerate([
    "Polska","Niemcy","Francja","Czechy","Slowacja",
    "Austria","Wegry","Ukraina","Belgia","Niderlandy"
])]
write("p_05_panstwo.csv", panstwa)

woj_nazwy = [
    "Mazowieckie","Malopolskie","Swietokrzyskie","Lodzkie","Slaskie",
    "Dolnoslaskie","Wielkopolskie","Podkarpackie","Lubelskie","Pomorskie",
    "Kujawsko-Pomorskie","Warminsko-Mazurskie","Podlaskie","Opolskie","Lubuskie"
]
wojewodztwa = [(i+1, n, 1) for i,n in enumerate(woj_nazwy)]
write("p_05_wojewodztwo.csv", wojewodztwa)

miasta_nazwy = [
    "Kielce","Warszawa","Krakow","Lodz","Wroclaw","Poznan","Gdansk",
    "Katowice","Lublin","Rzeszow","Radom","Bielsko-Biala","Czestochowa",
    "Sandomierz","Ostrowiec Sw","Starachowice","Konskie",
    "Busko-Zdroj","Jedrzejow","Pinczow","Skarzysko-Kamienna",
    "Bytom","Gliwice","Zabrze","Ruda Slaska","Tychy"
]
miasta = [(i+1, n, (i%len(wojewodztwa))+1) for i,n in enumerate(miasta_nazwy)]
write("p_05_miasto.csv", miasta)

ulice_bazowe = [
    "Mickiewicza","Slowackiego","Kosciuszki","3 Maja","Sienkiewicza",
    "Krakowska","Warszawska","Wiejska","Szkolna","Lipowa",
    "Kwiatowa","Polna","Lesna","Ogrodowa","Parkowa",
    "Sportowa","Kolejowa","Krotka","Dluga","Nowa"
]
ulice = (
    [(i+1, n, (i%len(miasta))+1) for i,n in enumerate(ulice_bazowe)]
    + [(len(ulice_bazowe)+i+1, f"Nowa {n}", (i%len(miasta))+1)
       for i,n in enumerate(ulice_bazowe)]
)
write("p_05_ulica.csv", ulice)

# ── SLOWNIKI DOMENOWE ─────────────────────────────────────────────────────────

# Wartosci zgodne z CSV w dane_baza/csv/
kategorie = [(i+1, n) for i,n in enumerate([
    "Dziennik","Tygodnik","Miesiecznik","Kwartalnik","Dwutygodnik",
    "Biuletyn","Magazyn","Tabloid","Pismo branzowe","Pismo naukowe"
])]
write("p_05_kategoria_prasy.csv", kategorie)

kody_iso = ["PL","EN","DE","FR","RU","CS","SK","UK","HU","NL"]
jezyki = [(i+1, n, kody_iso[i]) for i, n in enumerate([
    "Polski","Angielski","Niemiecki","Francuski","Rosyjski",
    "Czeski","Slowacki","Ukrainski","Wegierski","Niderlandzki"
])]
write("p_05_jezyk.csv", jezyki)

# 5 form platnosci – zgodne z danymi w CSV (zamowienie odwoluje sie do ID 1-5)
formy = [(i+1, n) for i,n in enumerate([
    "Gotowka","Przelew","Karta platnicza","Platnosc mobilna","Pobranie"
])]
write("p_05_forma_platnosci.csv", formy)

# 5 statusow – zgodne z danymi w CSV
statusy = [(i+1, n) for i,n in enumerate([
    "Przyjete","W realizacji","Dostarczone","Anulowane","Reklamacja"
])]
write("p_05_status_zamowienia.csv", statusy)

# 6 typow punktow – zgodne z danymi w CSV (punkt_sprzedazy odwoluje sie do ID 1-6)
typy_punktow = [(i+1, n) for i,n in enumerate([
    "Kiosk","Salonik prasowy","Supermarket","Stacja benzynowa",
    "Sklep osiedlowy","Drogeria"
])]
write("p_05_typ_punktu.csv", typy_punktow)

# 7 stanowisk – zgodne z danymi w CSV (pracownicy odwoluja sie do ID 1-7)
stanowiska = [(i+1, n) for i,n in enumerate([
    "Kierownik magazynu","Pracownik magazynu","Kierowca",
    "Dyspozytor","Sprzedawca","Ksiegowy","Pracownik biurowy"
])]
write("p_05_stanowisko.csv", stanowiska)

# ── TABELE GLOWNE ─────────────────────────────────────────────────────────────

# Format: id_wydawcy, nazwa, nip, id_ulicy, nr_domu, telefon, email
# (bez nr_lokalu – zgodnie z CTL p_05_wydawca.ctl)
wydawcy = [(i+1, n, f"NIP{100000+i}", (i%len(ulice))+1,
            str(random.randint(1,99)).zfill(2),
            f"041{random.randint(1000000,9999999)}",
            f"wydawca{i+1}@prasa.pl")
           for i,n in enumerate([
    "Agora SA","Ringier Axel Springer","Edipresse","Burda Media",
    "Bauer Media","Murator SA","Przeglad Sp z oo","Polityka Sp z oo",
    "Wprost SA","Newsweek Polska"
])]
write("p_05_wydawca.csv", wydawcy)

tytuly_nazwy = [
    "Gazeta Wyborcza","Rzeczpospolita","Fakt","Super Express","Polska Times",
    "Newsweek Polska","Polityka","Wprost","Tygodnik Powszechny","Gosc Niedzielny",
    "Murator","Cztery Katy","Claudia","Glamour","Elle",
    "Auto Swiat","Top Gear Polska","National Geographic","Focus","Wiedza i Zycie",
    "Chip","PC World","Komputer Swiat","Charaktery","Psychologia Dzis",
    "Bieganie","Runners World","Kuchnia","Moje Gotowanie","Filatelistyka",
    "Bravo","Bravo Girl","Twist","Popcorn","Film",
    "Kino","Ekran","Swiat Seriali","Tele Tydzien","TV14",
    "Nasz Dziennik","Niedziela","Przewodnik Katolicki","Idziemy","Milujcie sie",
    "Strzelec Sportowy","Wedkarz Polski","Mysliwy","Brac Lowiecka","Lowiec Polski"
]
# Format: id_tytulu, nazwa, cena_okladkowa, id_wydawcy, id_kategorii, id_jezyka
# (bez issn, data_zalozenia – zgodnie z CTL p_05_tytul_prasowy.ctl)
tytuly = [(i+1, n,
           round(random.uniform(2.5, 29.9), 2),
           (i%len(wydawcy))+1,
           (i%len(kategorie))+1,
           (i%len(jezyki))+1)
          for i,n in enumerate(tytuly_nazwy)]
write("p_05_tytul_prasowy.csv", tytuly)

# Format: id_punktu, nazwa, id_ulicy, nr_domu, nr_lokalu(pusty), telefon, id_typu
punkty = [(i+1, f"Punkt nr {i+1}",
           (i % len(ulice)) + 1,
           str(random.randint(1, 99)).zfill(2),
           "",
           f"041{random.randint(1000000,9999999)}",
           (i % len(typy_punktow)) + 1)
          for i in range(200)]
write("p_05_punkt_sprzedazy.csv", punkty)

imiona_m = ["Jan","Piotr","Marek","Krzysztof","Andrzej","Michal","Tomasz","Pawel"]
imiona_k = ["Anna","Maria","Katarzyna","Agnieszka","Monika","Barbara","Ewa","Zofia"]
nazwiska  = ["Kowalski","Nowak","Wisniewski","Dabrowski","Lewandowski",
             "Wojcik","Kaminski","Kowalczyk","Zielinski","Szymanski",
             "Wozniak","Kozlowski","Jankowski","Mazur","Wojciechowski"]

pracownicy = []
for i in range(50):
    plec = random.choice(["M","K"])
    imie = random.choice(imiona_m if plec=="M" else imiona_k)
    nazw = random.choice(nazwiska) + ("a" if plec=="K" else "")
    pracownicy.append((
        i+1, nazw, imie,
        (i%len(punkty))+1,
        (i%len(stanowiska))+1,
        f"0{random.randint(50,89)}{random.randint(1000000,9999999)}",
        f"{imie.lower()}.{nazw.lower()}{i}@dystrybutor.pl",
        str(date(1975,1,1)+timedelta(days=random.randint(0,365*30))),
    ))
write("p_05_pracownik.csv", pracownicy)

klienci = []
for i in range(500):
    imie = random.choice(imiona_m+imiona_k)
    nazw = random.choice(nazwiska)
    pesel = f"{random.randint(0,99):02d}{random.randint(1,12):02d}{random.randint(1,28):02d}{random.randint(10000,99999)}"
    klienci.append((
        i+1, nazw, imie,
        pesel,
        (i%len(ulice))+1,
        str(random.randint(1,99)).zfill(2),
        "",
        f"0{random.randint(50,89)}{random.randint(1000000,9999999)}",
        f"klient{i+1}@mail.pl",
    ))
write("p_05_klient.csv", klienci)

# ── TABELA TRANSAKCJI – 100 000 rekordow ──────────────────────────────────────

id_klientow = [k[0] for k in klienci]
id_tytulow  = [t[0] for t in tytuly]
id_punktow  = [p[0] for p in punkty]
id_pracown  = [p[0] for p in pracownicy]
id_statusow = [s[0] for s in statusy]
id_form     = [f[0] for f in formy]
start       = date(2022, 1, 1)

# Poprawka 1: lookup ceny okładkowej po id_tytulu
# (cena hurtowa musi byc nizsza niz detaliczna cena okładkowa)
ceny_tytuly = {t[0]: t[2] for t in tytuly}

# Statusy: 1=Przyjete, 2=W realizacji, 3=Dostarczone, 4=Anulowane, 5=Reklamacja
zamowienia  = []
uzyte_klucze = set()
while len(zamowienia) < 100_000:
    data    = str(start + timedelta(days=random.randint(0, 365*3)))
    id_kl   = random.choice(id_klientow)
    id_ty   = random.choice(id_tytulow)
    klucz   = (id_kl, id_ty, data)
    if klucz in uzyte_klucze:
        continue
    uzyte_klucze.add(klucz)

    # Poprawka 2: realistyczna ilosc dla klienta indywidualnego
    ilosc_zam = random.randint(1, 20)

    # Poprawka 1: cena hurtowa = 50-70% ceny okładkowej tytułu
    cena_hurt = round(ceny_tytuly[id_ty] * random.uniform(0.50, 0.70), 2)

    # Poprawka 3: ilosc_dostarczona logicznie spójna ze statusem
    status = random.choice(id_statusow)
    if status == 3:          # Dostarczone – coś musiało dotrzeć
        ilosc_dost = random.randint(1, ilosc_zam)
    elif status in (1, 4):   # Przyjete / Anulowane – nic nie wysłano
        ilosc_dost = 0
    elif status == 2:        # W realizacji – co najwyżej połowa
        ilosc_dost = random.randint(0, ilosc_zam // 2)
    else:                    # Reklamacja – coś dotarło (jest co reklamować)
        ilosc_dost = random.randint(1, ilosc_zam)

    zamowienia.append((
        data,
        id_kl,
        id_ty,
        random.choice(id_punktow),
        random.choice(id_pracown),
        ilosc_zam,
        ilosc_dost,
        cena_hurt,
        status,
        random.choice(id_form),
    ))
write("p_05_zamowienie.csv", zamowienia)

print("\n=== Gotowe! Pliki zapisano do csv/ i dane_baza/csv/ ===")
