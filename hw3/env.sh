source "$(dirname "${BASH_SOURCE[0]}")/../cluster.env"
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME="$HOME/hadoop-$HADOOP_VERSION"
export HADOOP_CONF_DIR="$HADOOP_HOME/etc/hadoop"
export HIVE_HOME="$HOME/apache-hive-$HIVE_VERSION-bin"
export HIVE_CONF_DIR="$HIVE_HOME/conf"
export PATH="$HIVE_HOME/bin:$HADOOP_HOME/bin:$JAVA_HOME/bin:$PATH"
export JDBC_URL="jdbc:hive2://$HIVE_NODE:5433/default"
