#!/usr/bin/env bash
set -euo pipefail

cd "$HOME"
echo 'Начинаю установку Java 11 и curl'
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk-headless curl
echo 'Установка Java 11 и curl завершена'

echo 'Начинаю установку Hadoop'
dist="hadoop-$1"
base="https://archive.apache.org/dist/hadoop/common/$dist"
curl -fLO "$base/$dist.tar.gz"
curl -fLO "$base/$dist.tar.gz.sha512"
sha512sum -c "$dist.tar.gz.sha512"
tar -xzf "$dist.tar.gz"
echo 'export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64' >> "$dist/etc/hadoop/hadoop-env.sh"
echo 'Установка Hadoop завершена'
