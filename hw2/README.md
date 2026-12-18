# YARN

## Моя конфигурация

На трёх ВМ с работающим [HDFS](../hw1/README.md) настраиваем YARN и MapReduce из состава Hadoop 3.4.3.

| ВМ | IP-адрес | Службы YARN и MapReduce |
| --- | --- | --- |
| `namenode` | 192.168.56.101 | ResourceManager со встроенным WebAppProxy, NodeManager, JobHistory Server |
| `worker1` | 192.168.56.11 | NodeManager |
| `worker2` | 192.168.56.12 | NodeManager |

## Установка и запуск

Используем тот же [cluster.env](../cluster.env), что и для HDFS. Установку выполняем один раз из корня репозитория на `NAMENODE`.

```bash
bash hw2/install.sh
```

Запуск — `bash ~/start-yarn.sh`. Остановка — `bash ~/stop-yarn.sh`.

## Результат

ResourceManager на `http://<NAMENODE>:8088/cluster/nodes` показывает три узла в состоянии `RUNNING`.

![Активные узлы YARN](image-2.png)

В JobHistory Server на `http://<NAMENODE>:19888/jobhistory` видно завершённое задание WordCount.

![WordCount со статусом SUCCEEDED](image-1.png)

