#!/usr/bin/env bash
set -euo pipefail

source ~/.cluster.env

echo 'Начинаю запуск YARN и JobHistory Server'
hadoop_home="$HOME/hadoop-$HADOOP_VERSION"
"$hadoop_home/sbin/start-yarn.sh"
"$hadoop_home/bin/mapred" --daemon start historyserver
echo 'Запуск YARN и JobHistory Server завершён'
