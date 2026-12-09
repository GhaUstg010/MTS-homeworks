#!/usr/bin/env bash
set -euo pipefail

ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon start namenode'
ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon start secondarynamenode'

for node in datanode1 datanode2 datanode3; do
  ssh -o BatchMode=yes localhost "HADOOP_IDENT_STRING=$node ~/hadoop-3.4.3/bin/hdfs --daemon start datanode"
done
