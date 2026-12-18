#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./env.sh

echo 'Начинаю загрузку данных в hw3.events'
shopt -s failglob
for file in "$HOME"/hw3/data/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].csv; do
  day=$(basename "$file" .csv)
  beeline -u "$JDBC_URL" -n "$HADOOP_USER" -e "
    CREATE DATABASE IF NOT EXISTS hw3;
    CREATE EXTERNAL TABLE IF NOT EXISTS hw3.events (id INT, event_type STRING)
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
    STORED AS TEXTFILE
    LOCATION '/user/$HADOOP_USER/hw3/events';

    LOAD DATA LOCAL INPATH '$file'
    OVERWRITE INTO TABLE hw3.events PARTITION (dt='$day');"
done
echo 'Загрузка данных в hw3.events завершена'
