#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ../cluster.env
conf="hadoop-$HADOOP_VERSION/etc/hadoop"

echo 'Начинаю настройку YARN и MapReduce'
render yarn-site.xml > "$HOME/$conf/yarn-site.xml"
render mapred-site.xml > "$HOME/$conf/mapred-site.xml"
render workers > "$HOME/$conf/workers"
for host in "$WORKER1" "$WORKER2"; do
  scp "$HOME/$conf"/{yarn,mapred}-site.xml "$HADOOP_USER@$host:~/$conf/"
done
cp ../cluster.env ~/.cluster.env
cp start-yarn.sh stop-yarn.sh ~/
echo 'Настройка YARN и MapReduce завершена'
