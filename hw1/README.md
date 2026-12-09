## Кластер HDFS ##

Кластер на Apache Hadoop 3.4.3 запускается через Docker Compose и состоит из пяти контейнеров: `namenode`, `secondarynamenode`, `datanode1`, `datanode2`, `datanode3`

Все сервисы описаны в `compose.yaml`, У каждого контейнера свой том Docker, HDFS использует стандартный коэффициент репликации 3

## Запуск

Из корня выполнить

docker compose up -d

При первом запуске хранилище NameNode инициализируется автоматически

## Проверка

После запуска зайти в [интерфейс NameNode](http://localhost:9870/), посмотреть что датаноды работают

![Скрин datanodes](image.png)

## Остановка

docker compose down
