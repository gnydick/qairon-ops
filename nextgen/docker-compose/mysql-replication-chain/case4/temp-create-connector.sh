#!/bin/bash

# Usage: sh create-connector.sh <tables-list>
# tables-list: products revenue_summary customers orders etc.

for TABLE in $@
do
  echo "Creating connector: " "$TABLE"
  curl -X POST -H "Accept:application/json" -H "Content-Type:application/json" http://localhost:8083/connectors/ -d '{ "name": "'$TABLE'",
  "config": {
              "connector.class": "io.debezium.connector.mysql.MySqlConnector",
              "snapshot.locking.mode": "none",
              "datetime.format.datetime": "yyyy-MM-dd HH:mm:ss",
              "topic.creation.default.partitions": "1",
              "custom.metric.tags": "database=osCommerce,table=products_bad_record",
              "transforms": "unwrap,RenameField,Cast,AddPrefix,InsertOrderingField",
              "include.schema.changes": "false",
              "transforms.AddPrefix.replacement": "cdc_mysql57.$0",
              "database.jdbc.driver": "com.mysql.jdbc.Driver",
              "transforms.RenameField.type": "org.apache.kafka.connect.transforms.ReplaceField$Value",
              "topic.creation.default.replication.factor": "3",
              "consumer.security.protocol": "SSL",
              "database.history.store.only.captured.tables.ddl": "true",
              "converters": "datetime",
              "transforms.unwrap.type": "io.debezium.transforms.ExtractNewRecordState",
              "transforms.Cast.spec": "_hoodie_is_deleted:boolean",
              "transforms.Cast.type": "org.apache.kafka.connect.transforms.Cast$Value",
              "key.converter": "org.apache.kafka.connect.storage.StringConverter",
              "database.user": "debezium01",
              "transforms.InsertOrderingField.ordering.field.name": "ordering_field",
              "transforms.InsertOrderingField.type": "com.imvu.kafka.connect.smt.InsertOrderingField$Value",
              "schema.history.internal.kafka.bootstrap.servers": "kafka1.data.imvu.com:9092,kafka2.data.imvu.com:9092,kafka3.data.imvu.com:9092,kafka4.data.imvu.com:9092,kafka5.data.imvu.com:9092",
              "value.converter.schema.registry.url": "https://proxy-schema-registy.data.imvu.com:8081",
              "datetime.format.time": "HH:mm:ss",
              "database.password": "++65*bank*ROPE*clean*09++",
              "name": "src_mysql_osCommerce.products_bad_record_20241024",
              "database.history.store.only.monitored.tables.ddl": "true",
              "snapshot.mode": "when_needed",
              "connect.timeout.ms": "45000",
              "transforms.unwrap.delete.handling.mode": "rewrite",
              "transforms.AddPrefix.type": "org.apache.kafka.connect.transforms.RegexRouter",
              "database.history.consumer.security.protocol": "SSL",
              "datetime.format.timestamp": "yyyy-MM-dd HH:mm:ss",
              "topic.prefix": "debezium_exceptions",
              "decimal.handling.mode": "DOUBLE",
              "schema.history.internal.kafka.topic": "cdc_mysql57.debezium_exceptions.debezium_exceptions.products_bad_record.history",
              "transforms.AddPrefix.regex": ".*",
              "datetime.type": "com.imvu.de.DatetimeConverter",
              "value.converter": "io.confluent.connect.avro.AvroConverter",
              "transforms.RenameField.renames": "__deleted:_hoodie_is_deleted",
              "datetime.format.timestamp.zone": "UTC",
              "producer.security.protocol": "SSL",
              "database.server.id": "99769486",
              "database.history.producer.security.protocol": "SSL",
              "database.server.name": "debezium_exceptions",
              "topic.creation.default.retention.ms": "1209600000",
              "datetime.format.date": "yyyy-MM-dd",
              "database.port": "3306",
              "security.protocol": "SSL",
              "database.hostname": "af002644",
              "database.connectionTimeZone": "America/Los_Angeles",
              "transforms.unwrap.add.fields": "op,table,ts_ms,source.ts_ms,source.file,source.pos",
              "table.include.list": "debezium_exceptions.products_bad_record",
              "database.include.list": "debezium_exceptions"
            }}' \
  | jq
done