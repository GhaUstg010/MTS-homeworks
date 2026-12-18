#!/usr/bin/env bash
set -euo pipefail

source ~/.cluster.env

echo 'Начинаю остановку YARN и JobHistory Server'
hadoop_home="$HOME/hadoop-$HADOOP_VERSION"
"$hadoop_home/bin/mapred" --daemon stop historyserver
"$hadoop_home/sbin/stop-yarn.sh"
echo 'Остановка YARN и JobHistory Server завершена'
