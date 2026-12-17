#!/usr/bin/env bash
status=0

ssh -o BatchMode=yes hadoop@namenode 'HADOOP_IDENT_STRING=datanode1 ~/hadoop-3.4.3/bin/hdfs --daemon stop datanode' || status=1
ssh -o BatchMode=yes hadoop@worker1 'HADOOP_IDENT_STRING=datanode2 ~/hadoop-3.4.3/bin/hdfs --daemon stop datanode' || status=1
ssh -o BatchMode=yes hadoop@worker2 'HADOOP_IDENT_STRING=datanode3 ~/hadoop-3.4.3/bin/hdfs --daemon stop datanode' || status=1

ssh -o BatchMode=yes hadoop@namenode '~/hadoop-3.4.3/bin/hdfs --daemon stop secondarynamenode' || status=1
ssh -o BatchMode=yes hadoop@namenode '~/hadoop-3.4.3/bin/hdfs --daemon stop namenode' || status=1
exit "$status"
