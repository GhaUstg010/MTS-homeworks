#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./env.sh

echo 'Начинаю установку PostgreSQL и драйвера JDBC'
sudo apt-get update
sudo apt-get install -y postgresql-16 libpostgresql-jdbc-java curl openssl
sudo systemctl enable --now postgresql
echo 'Установка PostgreSQL и драйвера JDBC завершена'

echo 'Начинаю установку Hive'
archive="apache-hive-$HIVE_VERSION-bin.tar.gz"
base="https://archive.apache.org/dist/hive/hive-$HIVE_VERSION"
curl -fLO "$base/$archive"
curl -fLO "$base/$archive.sha256"
sha256sum -c "$archive.sha256"
tar -xzf "$archive" -C "$HOME"
mv "$HIVE_HOME"/lib/postgresql-*.jar "$HIVE_HOME/"
ln -s /usr/share/java/postgresql.jar "$HIVE_HOME/lib/postgresql.jar"
echo 'Установка Hive завершена'

echo 'Начинаю настройку Hive Metastore'
bash postgres.sh
hdfs dfs -mkdir -p /tmp /user/hive/warehouse
schematool -dbType postgres -initSchema
echo 'Настройка Hive Metastore завершена'
