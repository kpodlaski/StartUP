#!/usr/bin/env bash
# Start środowiska stacji (Linux).  Użycie:  ./docker/start.sh [--aktualizuj | --bez-aktualizacji]
#                                           (Windows: docker\start.bat)
# Uruchamia JupyterLab (http://127.0.0.1:8888) w tle. Robota wybiera się w notatniku (`wybierz_robota(N)`,
# numer z naklejki; albo `wybierz_robota("demo")`), a adres stacji (ROS_IP) notatnik ustala sam przy połączeniu.
#
# Materiały: PIERWSZY start danego dnia aktualizuje je do wersji z repozytorium (przez ../init_stacji.sh
# z tym katalogiem): zmiany uczniów z poprzednich zajęć idą do `git stash`, notatniki są czyste i aktualne,
# obraz jest przebudowywany, gdy zmienił się katalog docker/. Kolejne starty tego samego dnia (np. restart
# w trakcie zajęć) tylko uruchamiają kontener — praca uczniów zostaje. Datę ostatniej aktualizacji trzyma
# plik ../.stacja_aktualizacja (zapisuje go init_stacji.sh; w .gitignore).
#   --aktualizuj        aktualizuj mimo wszystko (zmiany z dzisiejszych zajęć też idą do git stash)
#   --bez-aktualizacji  tylko uruchom kontener
set -euo pipefail
cd "$(dirname "$0")"
REPO="$(cd .. && pwd)"
tryb=auto
case "${1:-}" in
    --aktualizuj) tryb=tak ;;
    --bez-aktualizacji) tryb=nie ;;
    "") ;;
    *) echo "Nieznana opcja: $1 (dozwolone: --aktualizuj, --bez-aktualizacji)" >&2; exit 2 ;;
esac
if [[ $tryb == tak || ( $tryb == auto && "$(cat "$REPO/.stacja_aktualizacja" 2>/dev/null)" != "$(date +%F)" ) ]]; then
    echo "Aktualizacja materiałów (pierwszy start dziś albo --aktualizuj)…"
    # exec: init_stacji.sh może podmienić ten plik w trakcie aktualizacji — ta powłoka już go nie czyta.
    WARSZTAT_KATALOG="$REPO" exec bash "$REPO/init_stacji.sh"
fi
[[ $tryb == auto ]] && echo "Materiały aktualizowane już dziś — zostają bez zmian (wymuszenie: --aktualizuj)."
docker compose up -d
echo "Jupyter: http://127.0.0.1:8888"
