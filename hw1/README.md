# HDFS на трёх виртуальных машинах

Ubuntu Server 24.04 LTS, OpenJDK 11 и Hadoop 3.4.3. На всех узлах работаем под пользователем `hadoop`.

| Узел | IP | Службы | Каталог DataNode в `~/hdfs-lab/dfs/` |
| --- | --- | --- | --- |
| `namenode` | `192.168.56.101` | NameNode, Secondary NameNode, DataNode | `datanode1` |
| `worker1` | `192.168.56.11` | DataNode | `datanode2` |
| `worker2` | `192.168.56.12` | DataNode | `datanode3` |

С `namenode` запускаем и останавливаем службы по SSH. DataNode регистрируются у NameNode по адресу `hdfs://namenode:8020` и передают блоки по сети HDFS. Репликация — три копии. Secondary NameNode создаёт контрольные точки метаданных.

К началу установки имена узлов уже разрешаются по сети, а с `namenode` работает вход по SSH-ключу на все три машины, включая саму `namenode`.

## 1. Устанавливаем Java и Hadoop

На всех трёх узлах устанавливаем Java 11, скачиваем Hadoop и проверяем контрольную сумму перед распаковкой.

```bash
sudo apt update
sudo apt install -y openjdk-11-jdk-headless curl

cd "$HOME"
base=https://downloads.apache.org/hadoop/common/hadoop-3.4.3
curl -fLO "$base/hadoop-3.4.3.tar.gz"
curl -fLO "$base/hadoop-3.4.3.tar.gz.sha512"
sha512sum -c hadoop-3.4.3.tar.gz.sha512 && tar -xzf hadoop-3.4.3.tar.gz
```

В `~/hadoop-3.4.3/etc/hadoop/hadoop-env.sh` добавляем путь к Java.

```bash
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
```

Проверяем установку командой `~/hadoop-3.4.3/bin/hadoop version`.

## 2. Копируем конфигурацию и скрипты

[core-site.xml](core-site.xml) задаёт адрес NameNode и каталог `/home/hadoop/hdfs-lab`. [hdfs-site.xml](hdfs-site.xml) задаёт репликацию, адрес Secondary NameNode и каталог DataNode через `HADOOP_IDENT_STRING`. Скрипты передают каждому DataNode идентификатор из таблицы.

На `namenode` из корня репозитория копируем XML в каталог Hadoop, а скрипты — в домашний каталог `hadoop`.

```bash
cp hw1/{core-site.xml,hdfs-site.xml} ~/hadoop-3.4.3/etc/hadoop/
cp hw1/{start-hdfs.sh,stop-hdfs.sh} ~/
```

На `namenode` копируем те же XML на рабочие узлы.

```bash
cd ~/hadoop-3.4.3/etc/hadoop
for host in worker1 worker2; do
  scp core-site.xml hdfs-site.xml "hadoop@$host:~/hadoop-3.4.3/etc/hadoop/"
done
```

## 3. Запускаем и проверяем HDFS

**Только для нового кластера с пустым хранилищем** один раз инициализируем NameNode на `namenode`.

```bash
~/hadoop-3.4.3/bin/hdfs namenode -format -nonInteractive
```

На `namenode` запускаем [start-hdfs.sh](start-hdfs.sh). После регистрации DataNode проверяем отчёт.

```bash
bash ~/start-hdfs.sh
~/hadoop-3.4.3/bin/hdfs dfsadmin -report
```

Ожидаем `Live datanodes (3)` с тремя разными IP. В веб-интерфейсе [Datanodes](http://192.168.56.101:9870/dfshealth.html#tab-datanode) проверяем статус `Normal` у всех трёх узлов.

Пример вкладки Datanodes с тремя активными DataNode на одном хосте.

![Три активных DataNode в интерфейсе NameNode](image.png)

Для остановки запускаем на `namenode` `bash ~/stop-hdfs.sh`. Скрипт [stop-hdfs.sh](stop-hdfs.sh) останавливает все пять служб.
