#!/usr/bin/env bash
set -euo pipefail

stop_service() {
  local service=$1 class=$2 pid
  echo "Начинаю остановку $service"
  pid=$(cat "$HOME/hive-logs/$service.pid")
  grep -zFxq "$class" "/proc/$pid/cmdline"
  kill -TERM "$pid"
  timeout 60 tail --pid="$pid" -f /dev/null
  rm "$HOME/hive-logs/$service.pid"
  echo "Остановка $service завершена"
}

stop_service hiveserver2 org.apache.hive.service.server.HiveServer2
stop_service metastore org.apache.hadoop.hive.metastore.HiveMetaStore
