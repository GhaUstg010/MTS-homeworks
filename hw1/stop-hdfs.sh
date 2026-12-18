#!/usr/bin/env bash
set -euo pipefail

source ~/.cluster.env
hdfs="~/hadoop-$HADOOP_VERSION/bin/hdfs"

echo 'Начинаю остановку HDFS'
ssh "$HADOOP_USER@$NAMENODE" "HADOOP_IDENT_STRING=datanode1 $hdfs --daemon stop datanode"
ssh "$HADOOP_USER@$WORKER1" "HADOOP_IDENT_STRING=datanode2 $hdfs --daemon stop datanode"
ssh "$HADOOP_USER@$WORKER2" "HADOOP_IDENT_STRING=datanode3 $hdfs --daemon stop datanode"

ssh "$HADOOP_USER@$NAMENODE" "$hdfs --daemon stop secondarynamenode"
ssh "$HADOOP_USER@$NAMENODE" "$hdfs --daemon stop namenode"
echo 'Остановка HDFS завершена'
