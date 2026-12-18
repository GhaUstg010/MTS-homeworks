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
ssh "$target" 'mkdir -p ~/hw3/data'
scp cluster.env hw1/install-node.sh "$target:~/"
scp hw3/*.sh hw3/hive-site.xml "$target:~/hw3/"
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

На `HIVE_NODE` помещаем в `~/hw3/data/` файлы `YYYY-MM-DD.csv` без заголовка с полями `id,event_type`. Запускаем [load.sh](load.sh) командой `bash ~/hw3/load.sh`. Скрипт создаёт таблицу `hw3.events` и заменяет содержимое партиции `dt` для каждой даты из имени файла.

## Результат

Клиенты [Beeline](image.png) одновременно подключаются к HiveServer2 по адресу `jdbc:hive2://<HIVE_NODE>:5433/default`. Веб-интерфейс `http://<HIVE_NODE>:10002/` показывает сессии и историю запросов.

![История запросов HiveServer2](image-1.png)

