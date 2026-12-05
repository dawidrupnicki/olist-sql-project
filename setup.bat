@echo off
REM Uruchamia 01_setup.sql przez psql z folderu projektu.
REM Wynik zapisuje do setup_log.txt i pokazuje go na koncu.
set PSQL="C:\Program Files\PostgreSQL\18\bin\psql.exe"

cd /d %~dp0
echo Podaj haslo uzytkownika postgres (przy wpisywaniu nic sie nie wyswietla):
%PSQL% -U postgres -d postgres -f 01_setup.sql > setup_log.txt 2>&1
type setup_log.txt
pause
