# HDFS Кластер

## Стенд

Стенд работает на Ubuntu Server 24.04 LTS с Java 11 и Apache Hadoop 3.4.3. На одной ВМ `namenode` запущены пять процессов:

- **NameNode**
- **Secondary NameNode** 
- **Три DataNode**

Скрипты запускают и останавливают службы через SSH на `localhost`

## Подготовка

Устанавливаем java и hadoop

Создаем ssh ключ

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub localhost
ssh -o BatchMode=yes localhost hostname
```

## Конфигурация Hadoop

### `core-site.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>fs.defaultFS</name>
    <value>hdfs://127.0.0.1:8020</value>
  </property>
  <property>
    <name>hadoop.tmp.dir</name>
    <value>/home/hadoop/hdfs-lab</value>
  </property>
</configuration>
```

### `hdfs-site.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>dfs.datanode.data.dir</name>
    <value>file://${hadoop.tmp.dir}/dfs/${env.HADOOP_IDENT_STRING}</value>
  </property>
  <property>
    <name>dfs.datanode.address</name>
    <value>127.0.0.1:0</value>
  </property>
  <property>
    <name>dfs.datanode.ipc.address</name>
    <value>127.0.0.1:0</value>
  </property>
  <property>
    <name>dfs.datanode.http.address</name>
    <value>127.0.0.1:0</value>
  </property>
</configuration>
```

Порт `0` позволяет ОС выбрать свободный порт при запуске. Переменная `HADOOP_IDENT_STRING` разделяет каталоги данных трёх DataNode.

## Запуск и остановка

**Только перед первым запуском нового кластера** инициализация хранилища

```bash
~/hadoop-3.4.3/bin/hdfs namenode -format -nonInteractive
```

** Скрипты запуска: **

### `start-hdfs.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon start namenode'
ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon start secondarynamenode'

for node in datanode1 datanode2 datanode3; do
  ssh -o BatchMode=yes localhost "HADOOP_IDENT_STRING=$node ~/hadoop-3.4.3/bin/hdfs --daemon start datanode"
done
```

### `stop-hdfs.sh`

```bash
#!/usr/bin/env bash
set -uo pipefail
status=0

for node in datanode1 datanode2 datanode3; do
  ssh -o BatchMode=yes localhost "HADOOP_IDENT_STRING=$node ~/hadoop-3.4.3/bin/hdfs --daemon stop datanode" || status=1
done

ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon stop secondarynamenode' || status=1
ssh -o BatchMode=yes localhost '~/hadoop-3.4.3/bin/hdfs --daemon stop namenode' || status=1
exit "$status"
```

Запуск из каталога со скриптами — `start-hdfs.sh`. Остановка — `stop-hdfs.sh`

## Проверка

После запуска зайти в [интерфейс NameNode](http://192.168.56.101:9870/), посмотреть что датаноды работают

![Скрин datanodes](image.png)
