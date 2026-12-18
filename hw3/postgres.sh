#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./env.sh

echo 'Начинаю создание базы metastore'
password=$(openssl rand -hex 24)
sudo -u postgres psql -v ON_ERROR_STOP=1 <<SQL
CREATE ROLE hive LOGIN PASSWORD '$password';
CREATE DATABASE metastore OWNER hive;
SQL
echo 'Создание базы metastore завершено'

echo 'Начинаю настройку доступа к PostgreSQL'
conf=/etc/postgresql/16/main
echo "listen_addresses = '$HIVE_NODE'" | sudo tee "$conf/conf.d/hive.conf"
echo "host metastore hive $CLUSTER_SUBNET scram-sha-256" | sudo tee -a "$conf/pg_hba.conf"
sudo systemctl restart postgresql@16-main

umask 077
xml=$(render hive-site.xml)
echo "${xml/YOUR_PASSWORD/$password}" > "$HIVE_CONF_DIR/hive-site.xml"
echo 'Настройка доступа к PostgreSQL завершена'
