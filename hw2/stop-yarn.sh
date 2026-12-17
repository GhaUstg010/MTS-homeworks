#!/usr/bin/env bash
hadoop_home="$HOME/hadoop-3.4.3"
status=0

"$hadoop_home/bin/mapred" --daemon stop historyserver || status=1
"$hadoop_home/sbin/stop-yarn.sh" || status=1
exit "$status"
