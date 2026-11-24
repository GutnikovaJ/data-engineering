#!/usr/bin/env bash
# Обёртка для запуска оркестратора внутри ubuntu-vm.
#
# Использование:
#   bash runner.sh                     # два прогона: 2026-03-05, затем 2026-03-06
#   bash runner.sh 2026-03-05 [2026-03-06 ...]   # прогоны по указанным датам по порядку
#
# Каждая дата - отдельный полный запуск пайплайна (raw -> staging -> intermediate -> marts).
# Лог по умолчанию: /tmp/spark_checks_hw2.log (записи различаются по run_id и load_date).

DATES=("$@")
if [[ ${#DATES[@]} -eq 0 ]]; then
  DATES=(2026-03-05 2026-03-06)
fi

FAILED_DATES=()
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE="${LOG_FILE:-/tmp/spark_checks_hw2.log}"
for LOAD_DATE in "${DATES[@]}"; do
  echo "=== RUNNER: запуск пайплайна за $LOAD_DATE ==="
  if bash "$SCRIPT_DIR/run_check.sh" --load-date "$LOAD_DATE" --log-file "$LOG_FILE"; then
    echo "=== RUNNER: $LOAD_DATE - все проверки пройдены ==="
  else
    echo "=== RUNNER: $LOAD_DATE - есть FAIL, см. $LOG_FILE ==="
    FAILED_DATES+=("$LOAD_DATE")
  fi
done

if [[ ${#FAILED_DATES[@]} -eq 0 ]]; then
  echo "RUNNER FINISHED: все прогоны (${DATES[*]}) успешно завершены"
  exit 0
else
  echo "RUNNER FINISHED: проблемные прогоны: ${FAILED_DATES[*]}"
  exit 1
fi
