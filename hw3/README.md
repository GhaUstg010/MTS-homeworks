# Apache Hive

## Моя конфигурация

К трём ВМ с [HDFS](../hw1/README.md) и [YARN](../hw2/README.md) добавляем четвёртую ВМ `hive` (192.168.56.13) с Ubuntu Server 24.04. На ней устанавливаем клиент Hadoop 3.4.3, Apache Hive 4.0.0-alpha-2 и PostgreSQL 16.

HiveServer2 принимает подключения нескольких клиентов. Отдельный процесс Hive Metastore хранит метаданные в PostgreSQL. Файлы таблиц остаются в HDFS.

## Установка и запуск

На `hive` нужен тот же пользователь с правами `sudo`. В [cluster.env](../cluster.env) задаём `HIVE_NODE`, `HIVE_VERSION` и частную подсеть `CLUSTER_SUBNET`. Имя узла должно разрешаться по сети.

На `NAMENODE` из корня репозитория копируем файлы по SSH, устанавливаем клиент Hadoop и подключаемся к `HIVE_NODE`.

```bash
source cluster.env
target="$HADOOP_USER@$HIVE_NODE"
ssh "$target" 'mkdir -p ~/hw3'
scp cluster.env hw1/install-node.sh "$target:~/"
scp -r hw3/*.sh hw3/hive-site.xml hw3/load.sql hw3/data "$target:~/hw3/"
ssh -t "$target" "bash ~/install-node.sh '$HADOOP_VERSION'"
conf="hadoop-$HADOOP_VERSION/etc/hadoop"
scp "$HOME/$conf"/{core,hdfs,yarn,mapred}-site.xml "$target:~/$conf/"
ssh "$target"
```

На чистой ВМ `HIVE_NODE` один раз устанавливаем PostgreSQL и Hive. Установщик создаёт базу `metastore` и инициализирует схему.

```bash
cd ~/hw3
bash install.sh
```

Запуск Metastore и HiveServer2 — `bash ~/hw3/start.sh`. Остановка — `bash ~/hw3/stop.sh`. PostgreSQL запускается автоматически через systemd.

## Загрузка данных

После запуска Hive выполняем `bash ~/hw3/load.sh`.

[load.sql](load.sql) создаёт внешнюю таблицу `hw3.events` и загружает два CSV в партиции `dt=2026-12-01` и `dt=2026-12-02`. Повторная загрузка заменяет данные этих партиций.

## Результат

Клиенты [Beeline](image.png) одновременно подключаются к HiveServer2 по адресу `jdbc:hive2://<HIVE_NODE>:5433/default`. Веб-интерфейс `http://<HIVE_NODE>:10002/` показывает сессии и историю запросов.

![История запросов HiveServer2](image-1.png)

