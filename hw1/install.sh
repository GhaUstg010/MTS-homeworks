#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ../cluster.env
conf="hadoop-$HADOOP_VERSION/etc/hadoop"

echo 'Начинаю установку Hadoop на узлах HDFS'
for host in "$NAMENODE" "$WORKER1" "$WORKER2"; do
  target="$HADOOP_USER@$host"
  scp install-node.sh "$target:~/"
  ssh -t "$target" "bash ~/install-node.sh '$HADOOP_VERSION'"
done
echo 'Установка Hadoop на узлах HDFS завершена'

echo 'Начинаю настройку HDFS'
render core-site.xml > "$HOME/$conf/core-site.xml"
render hdfs-site.xml > "$HOME/$conf/hdfs-site.xml"
for host in "$WORKER1" "$WORKER2"; do
  scp "$HOME/$conf"/{core,hdfs}-site.xml "$HADOOP_USER@$host:~/$conf/"
done
cp ../cluster.env ~/.cluster.env
cp start-hdfs.sh stop-hdfs.sh ~/
"$HOME/hadoop-$HADOOP_VERSION/bin/hdfs" namenode -format -nonInteractive
echo 'Настройка HDFS завершена'
