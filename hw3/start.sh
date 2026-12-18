#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./env.sh
mkdir -p ~/hive-logs

start_service() {
  local service=$1 port=$2
  echo "Начинаю запуск $service"
  [[ -z $(ss -H -lnt "sport = :$port") ]] || { echo "Порт $port уже занят" >&2; exit 1; }
  nohup hive --service "$service" >> "$HOME/hive-logs/$service.log" 2>&1 </dev/null &
  echo "$!" > "$HOME/hive-logs/$service.pid"
  timeout 180 bash -c "until ss -H -lnt 'sport = :$port' | grep -q .; do sleep 2; done"
  echo "Запуск $service завершён"
}

start_service metastore 9083
start_service hiveserver2 5433
