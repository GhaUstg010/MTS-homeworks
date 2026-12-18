#!/usr/bin/env bash
set -euo pipefail

source ~/.cluster.env
hdfs="~/hadoop-$HADOOP_VERSION/bin/hdfs"

echo 'Начинаю запуск HDFS'
ssh "$HADOOP_USER@$NAMENODE" "$hdfs --daemon start namenode"
ssh "$HADOOP_USER@$NAMENODE" "$hdfs --daemon start secondarynamenode"

ssh "$HADOOP_USER@$NAMENODE" "HADOOP_IDENT_STRING=datanode1 $hdfs --daemon start datanode"
ssh "$HADOOP_USER@$WORKER1" "HADOOP_IDENT_STRING=datanode2 $hdfs --daemon start datanode"
ssh "$HADOOP_USER@$WORKER2" "HADOOP_IDENT_STRING=datanode3 $hdfs --daemon start datanode"
echo 'Запуск HDFS завершён'
