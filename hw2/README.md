# YARN на трёх виртуальных машинах

Используем работающий [кластер HDFS из задания 1](../hw1/README.md) на Hadoop 3.4.3. Команды выполняем под пользователем `hadoop` на `namenode`. ResourceManager распределяет задания между тремя NodeManager. JobHistory Server показывает историю завершённых заданий MapReduce, а WebAppProxy внутри ResourceManager открывает страницы работающих приложений.

| Узел | IP | Службы вычислительного слоя |
| --- | --- | --- |
| `namenode` | `192.168.56.101` | ResourceManager со встроенным WebAppProxy, NodeManager, JobHistory Server |
| `worker1` | `192.168.56.11` | NodeManager |
| `worker2` | `192.168.56.12` | NodeManager |

## 1. Копируем конфигурацию

[yarn-site.xml](yarn-site.xml) задаёт адрес ResourceManager и включает `mapreduce_shuffle` на NodeManager. [mapred-site.xml](mapred-site.xml) включает выполнение MapReduce через YARN и задаёт адрес JobHistory Server. В [workers](workers) перечисляем три узла для штатного `start-yarn.sh`.

На `namenode` из корня репозитория копируем конфиги и скрипты.

```bash
cp hw2/{yarn-site.xml,mapred-site.xml,workers} ~/hadoop-3.4.3/etc/hadoop/
cp hw2/{start-yarn.sh,stop-yarn.sh} ~/
```

На `namenode` раздаём оба XML рабочим узлам.

```bash
cd ~/hadoop-3.4.3/etc/hadoop
for host in worker1 worker2; do
  scp yarn-site.xml mapred-site.xml "hadoop@$host:~/hadoop-3.4.3/etc/hadoop/"
done
```

## 2. Запускаем и проверяем YARN

При работающем HDFS запускаем [start-yarn.sh](start-yarn.sh) на `namenode`. Он вызывает штатный скрипт Hadoop для ResourceManager и NodeManager, затем запускает JobHistory Server.

```bash
bash ~/start-yarn.sh
~/hadoop-3.4.3/bin/yarn node -list
```

Ожидаем `Total Nodes:3` и статус `RUNNING` у каждого узла.

![Вывод yarn node -list с тремя активными узлами](image-4.png)

В ResourceManager видны три активных узла: `namenode`, `worker1` и `worker2`.

![Три узла в состоянии RUNNING в ResourceManager](image-2.png)

В журнале `worker1` проверяем запуск веб-интерфейса на порту `8042` и регистрацию у ResourceManager.

![Регистрация NodeManager worker1 в ResourceManager](image.png)

## 3. Открываем веб-интерфейсы

Открываем адреса в браузере с хоста VirtualBox. Сеть Host-only даёт хосту доступ к ВМ по следующим адресам.

| Служба | Адрес |
| --- | --- |
| ResourceManager | [192.168.56.101:8088](http://192.168.56.101:8088/cluster/nodes) |
| NodeManager | [namenode:8042](http://192.168.56.101:8042/), [worker1:8042](http://192.168.56.11:8042/), [worker2:8042](http://192.168.56.12:8042/) |
| JobHistory Server | [192.168.56.101:19888](http://192.168.56.101:19888/jobhistory) |
| NameNode | [192.168.56.101:9870](http://192.168.56.101:9870/) |
| Secondary NameNode | [192.168.56.101:9868](http://192.168.56.101:9868/) |
| DataNode | [namenode:9864](http://192.168.56.101:9864/), [worker1:9864](http://192.168.56.11:9864/), [worker2:9864](http://192.168.56.12:9864/) |

WebAppProxy проверяем по ссылке **Tracking URL** работающего приложения в ResourceManager. Для доступа с другого компьютера нужен маршрут до ВМ, например через VPN или SSH-туннель.

## 4. Выполняем тестовое задание

На `namenode` загружаем строку в HDFS, запускаем `wordcount` и читаем результат.

```bash
cd ~/hadoop-3.4.3
demo="/user/hadoop/yarn-demo-$(date +%s)"
bin/hdfs dfs -mkdir -p "$demo"
printf 'hadoop yarn hadoop\n' | bin/hdfs dfs -put - "$demo/input.txt"
bin/hadoop jar share/hadoop/mapreduce/hadoop-mapreduce-examples-3.4.3.jar \
  wordcount "$demo/input.txt" "$demo/output"
bin/hdfs dfs -cat "$demo/output/part-r-00000"
```

Ожидаем `hadoop 2` и `yarn 1`. В JobHistory Server видно, что `wordcount` завершился со статусом `SUCCEEDED`.

![Завершённое задание wordcount в JobHistory Server](image-1.png)

Для остановки выполняем на `namenode` `bash ~/stop-yarn.sh`. [Скрипт](stop-yarn.sh) останавливает JobHistory Server и службы YARN.

