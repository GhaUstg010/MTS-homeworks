#!/usr/bin/env bash
set -uo pipefail
status=0

for node in datanode1 datanode2 datanode3; do
  ssh -o BatchMode=yes localhost "HADOOP_IDENT_STRING=$node ~/hadoop-3.4.3/bin/hdfs --daemon stop datanode" || status=1
done

ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon stop secondarynamenode' || status=1
ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon stop namenode' || status=1
exit "$status"
