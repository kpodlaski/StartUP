@echo off
setlocal EnableExtensions
rem Start srodowiska stacji (Windows, Docker Desktop).  Uzycie: docker\start.bat [--aktualizuj ^| --bez-aktualizacji]
rem Robota wybiera sie w notatniku: wybierz_robota("adres IP robota").
rem
rem Materialy: PIERWSZY start danego dnia aktualizuje je do wersji z repozytorium (przez ..\init_stacji.bat
rem z tym katalogiem): zmiany uczniow z poprzednich zajec ida do "git stash", notatniki sa czyste i aktualne,
rem obraz jest przebudowywany, gdy zmienil sie katalog docker\. Kolejne starty tego samego dnia (np. restart
rem w trakcie zajec) tylko uruchamiaja kontener - praca uczniow zostaje. Date ostatniej aktualizacji trzyma
rem plik ..\.stacja_aktualizacja (zapisuje go init_stacji.bat; w .gitignore).
rem   --aktualizuj        aktualizuj mimo wszystko (zmiany z dzisiejszych zajec tez ida do git stash)
rem   --bez-aktualizacji  tylko uruchom kontener
cd /d "%~dp0"
for %%I in ("%~dp0..") do set "REPO=%%~fI"
set "TRYB=auto"
if /i "%~1"=="--aktualizuj" set "TRYB=tak"
if /i "%~1"=="--bez-aktualizacji" set "TRYB=nie"
set "DZIS="
for /f %%d in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "DZIS=%%d"
set "OSTATNIA="
if exist "%REPO%\.stacja_aktualizacja" set /p OSTATNIA=<"%REPO%\.stacja_aktualizacja"
if "%TRYB%"=="tak" goto aktualizuj
if "%TRYB%"=="auto" if not "%OSTATNIA%"=="%DZIS%" goto aktualizuj
if "%TRYB%"=="auto" echo Materialy aktualizowane juz dzis - zostaja bez zmian (wymuszenie: --aktualizuj).
docker compose up -d
if errorlevel 1 (
  echo Nie udalo sie uruchomic kontenera. Czy Docker Desktop jest wlaczony?
  pause
  exit /b 1
)
echo Jupyter: http://127.0.0.1:8888
start "" http://127.0.0.1:8888
exit /b

:aktualizuj
echo Aktualizacja materialow (pierwszy start dzis albo --aktualizuj)...
set "WARSZTAT_KATALOG=%REPO%"
rem Bez "call": sterowanie przechodzi do init_stacji.bat i nie wraca - cmd nie czyta juz tego pliku,
rem ktory aktualizacja moze podmienic (init_stacji.bat sam dziala z kopii w %%TEMP%%).
"%REPO%\init_stacji.bat"
