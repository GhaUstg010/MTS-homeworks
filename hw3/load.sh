#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./env.sh

echo 'Начинаю загрузку данных в партиции hw3.events'
beeline -u "$JDBC_URL" -n "$HADOOP_USER" -e "$(render load.sql)"
echo 'Загрузка данных в партиции hw3.events завершена'
