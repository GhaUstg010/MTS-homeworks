#!/usr/bin/env bash
set -euo pipefail

hadoop_home="$HOME/hadoop-3.4.3"
"$hadoop_home/sbin/start-yarn.sh"
"$hadoop_home/bin/mapred" --daemon start historyserver
