#!/usr/bin/env bash
set -euo pipefail

ssh -o BatchMode=yes hadoop@namenode '~/hadoop-3.4.3/bin/hdfs --daemon start namenode'
ssh -o BatchMode=yes hadoop@namenode '~/hadoop-3.4.3/bin/hdfs --daemon start secondarynamenode'

ssh -o BatchMode=yes hadoop@namenode 'HADOOP_IDENT_STRING=datanode1 ~/hadoop-3.4.3/bin/hdfs --daemon start datanode'
ssh -o BatchMode=yes hadoop@worker1 'HADOOP_IDENT_STRING=datanode2 ~/hadoop-3.4.3/bin/hdfs --daemon start datanode'
ssh -o BatchMode=yes hadoop@worker2 'HADOOP_IDENT_STRING=datanode3 ~/hadoop-3.4.3/bin/hdfs --daemon start datanode'
