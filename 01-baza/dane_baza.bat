@echo off
REM =================
REM Firma dystrybuujaca prase - zaladuj wszystkie pliki
REM =================

REM ======stale konfiguracyjne=======
set USERNAME=
set PASSWORD=
set HOST=
set INSTANCE=ORCL
set DATA_DIR=dane
set CTL_DIR=struktury_kontrolne
set LOG_DIR=raporty

REM ======wykonaj zadania sqlldr=======
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_panstwo.ctl LOG=%LOG_DIR%\p_05_panstwo.log BAD=%LOG_DIR%\p_05_panstwo.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_wojewodztwo.ctl LOG=%LOG_DIR%\p_05_wojewodztwo.log BAD=%LOG_DIR%\p_05_wojewodztwo.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_miasto.ctl LOG=%LOG_DIR%\p_05_miasto.log BAD=%LOG_DIR%\p_05_miasto.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_ulica.ctl LOG=%LOG_DIR%\p_05_ulica.log BAD=%LOG_DIR%\p_05_ulica.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_kategoria_prasy.ctl LOG=%LOG_DIR%\p_05_kategoria_prasy.log BAD=%LOG_DIR%\p_05_kategoria_prasy.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_jezyk.ctl LOG=%LOG_DIR%\p_05_jezyk.log BAD=%LOG_DIR%\p_05_jezyk.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_forma_platnosci.ctl LOG=%LOG_DIR%\p_05_forma_platnosci.log BAD=%LOG_DIR%\p_05_forma_platnosci.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_status_zamowienia.ctl LOG=%LOG_DIR%\p_05_status_zamowienia.log BAD=%LOG_DIR%\p_05_status_zamowienia.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_typ_punktu.ctl LOG=%LOG_DIR%\p_05_typ_punktu.log BAD=%LOG_DIR%\p_05_typ_punktu.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_stanowisko.ctl LOG=%LOG_DIR%\p_05_stanowisko.log BAD=%LOG_DIR%\p_05_stanowisko.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_wydawca.ctl LOG=%LOG_DIR%\p_05_wydawca.log BAD=%LOG_DIR%\p_05_wydawca.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_tytul_prasowy.ctl LOG=%LOG_DIR%\p_05_tytul_prasowy.log BAD=%LOG_DIR%\p_05_tytul_prasowy.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_punkt_sprzedazy.ctl LOG=%LOG_DIR%\p_05_punkt_sprzedazy.log BAD=%LOG_DIR%\p_05_punkt_sprzedazy.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_pracownik.ctl LOG=%LOG_DIR%\p_05_pracownik.log BAD=%LOG_DIR%\p_05_pracownik.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_klient.ctl LOG=%LOG_DIR%\p_05_klient.log BAD=%LOG_DIR%\p_05_klient.bad
sqlldr %USERNAME%/%PASSWORD%@%HOST%/%INSTANCE% CONTROL=%CTL_DIR%\p_05_zamowienie.ctl LOG=%LOG_DIR%\p_05_zamowienie.log BAD=%LOG_DIR%\p_05_zamowienie.bad

echo.
echo ========================================
echo Wszystkie zadania zakonczone.
echo ========================================
pause
