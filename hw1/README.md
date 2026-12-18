# HDFS

## Моя конфигурация

Три ВМ в VirtualBox с Ubuntu Server 24.04. На каждой устанавливаем OpenJDK 11 и Hadoop 3.4.3. Для HDFS задаём репликацию 3.

| ВМ | IP-адрес | Службы HDFS |
| --- | --- | --- |
| `namenode` | 192.168.56.101 | NameNode, Secondary NameNode, DataNode |
| `worker1` | 192.168.56.11 | DataNode |
| `worker2` | 192.168.56.12 | DataNode |

## Установка и запуск

На всех узлах нужен одинаковый пользователь с правами `sudo`. В [cluster.env](../cluster.env) указываем пользователя, версию Hadoop и имена узлов из DNS или `/etc/hosts`. С `NAMENODE` нужен SSH-доступ по ключу ко всем узлам, включая себя.

Из корня репозитория на `NAMENODE` один раз запускаем установку на чистых ВМ. Установщик инициализирует пустое хранилище NameNode.

```bash
bash hw1/install.sh
```

Запуск — `bash ~/start-hdfs.sh`. Остановка — `bash ~/stop-hdfs.sh`.

## Результат

На странице `http://<NAMENODE>:9870/dfshealth.html#tab-datanode` видны три активных DataNode.

![Три DataNode на разных узлах](datanodes.png)
