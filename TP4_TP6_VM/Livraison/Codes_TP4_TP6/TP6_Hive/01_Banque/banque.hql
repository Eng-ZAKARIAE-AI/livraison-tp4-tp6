-- Révision uniquement. Bases et destinations neuves requises. Lire README.md.
SHOW DATABASES;
SELECT 1;
SET hive.execution.engine;

CREATE DATABASE banque_revision_exam;
USE banque_revision_exam;
SET hive.query.results.cache.enabled=false;

CREATE EXTERNAL TABLE transactions_ext (
  id_transaction BIGINT,
  id_client INT,
  date_transaction DATE,
  type_transaction STRING,
  montant DECIMAL(12,2),
  canal STRING,
  statut STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/tmp/lab2612/raw/transactions';

SHOW TABLES;
DESCRIBE FORMATTED transactions_ext;
SELECT * FROM transactions_ext LIMIT 10;
SELECT COUNT(*) FROM transactions_ext;

CREATE TABLE transactions_managed (
  id_transaction BIGINT,
  id_client INT,
  date_transaction DATE,
  type_transaction STRING,
  montant DECIMAL(12,2),
  canal STRING,
  statut STRING
)
STORED AS ORC;

INSERT OVERWRITE TABLE transactions_managed
SELECT * FROM transactions_ext;
SELECT COUNT(*) FROM transactions_managed;
DESCRIBE FORMATTED transactions_managed;

CREATE EXTERNAL TABLE test_externe
LIKE transactions_ext
LOCATION '/tmp/lab2612/raw/transactions';
ALTER TABLE test_externe
SET TBLPROPERTIES ('external.table.purge'='false');
DROP TABLE test_externe;

CREATE EXTERNAL TABLE clients (
  id_client INT,
  nom STRING,
  ville STRING,
  segment STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/tmp/lab2612/raw/clients';

-- Les fichiers clients sont déjà dans raw/clients.
SELECT * FROM clients LIMIT 10;
SELECT COUNT(*) FROM clients;

USE banque_revision_exam;
SET hive.query.results.cache.enabled=false;
SET mapreduce.framework.name=yarn;
SET hive.exec.mode.local.auto=false;
SELECT COUNT(*) AS lignes FROM transactions_ext;
SELECT COUNT(*) AS lignes_orc FROM transactions_managed;
SELECT COUNT(*) AS clients FROM clients;
SELECT id_transaction, type_transaction, montant
FROM transactions_ext
LIMIT 10;

SELECT *
FROM transactions_ext
WHERE montant > 10000 AND statut = 'VALIDEE'
LIMIT 20;

SELECT *
FROM transactions_ext
WHERE date_transaction >= '2026-01-01'
  AND date_transaction < '2026-02-01'
LIMIT 20;

SELECT COUNT(*) AS nombre_transactions,
       SUM(montant) AS montant_total,
       ROUND(AVG(montant), 2) AS montant_moyen,
       MIN(montant) AS montant_minimum,
       MAX(montant) AS montant_maximum
FROM transactions_ext
WHERE statut = 'VALIDEE';

SELECT type_transaction, COUNT(*) AS nombre_transactions,
       SUM(montant) AS montant_total
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;

SELECT canal, COUNT(*) AS nombre_transactions
FROM transactions_ext
GROUP BY canal
ORDER BY nombre_transactions DESC;

SELECT id_client, SUM(montant) AS montant_total
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY id_client
HAVING SUM(montant) > 2000000
ORDER BY montant_total DESC;

SELECT COUNT(*) AS total_transactions,
       SUM(CASE WHEN statut = 'REJETEE' THEN 1 ELSE 0 END) AS nombre_rejetees,
       ROUND(100.0 * SUM(CASE WHEN statut = 'REJETEE' THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS taux_rejet
FROM transactions_ext;

SELECT c.ville, COUNT(*) AS nombre_transactions,
       SUM(t.montant) AS montant_total
FROM transactions_ext t
JOIN clients c ON t.id_client = c.id_client
WHERE t.statut = 'VALIDEE'
GROUP BY c.ville
ORDER BY montant_total DESC;

SELECT c.id_client, c.nom, c.ville,
       COUNT(*) AS nombre_transactions,
       SUM(t.montant) AS montant_total
FROM transactions_ext t
JOIN clients c ON t.id_client = c.id_client
WHERE t.statut = 'VALIDEE'
GROUP BY c.id_client, c.nom, c.ville
ORDER BY montant_total DESC
LIMIT 10;

SELECT SUBSTR(CAST(date_transaction AS STRING), 1, 7) AS mois,
       COUNT(*) AS nombre_transactions,
       SUM(montant) AS montant_total
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY SUBSTR(CAST(date_transaction AS STRING), 1, 7)
ORDER BY mois;

CREATE TABLE synthese_transactions
STORED AS ORC
AS
SELECT type_transaction, COUNT(*) AS nombre_transactions,
       SUM(montant) AS montant_total, AVG(montant) AS montant_moyen
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;
SELECT * FROM synthese_transactions;

EXPLAIN
SELECT type_transaction, SUM(montant)
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;

SELECT type_transaction, SUM(montant)
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;

CREATE EXTERNAL TABLE transactions_parquet (
  id_transaction BIGINT,
  id_client INT,
  date_transaction DATE,
  type_transaction STRING,
  montant DECIMAL(12,2),
  canal STRING,
  statut STRING
)
STORED AS PARQUET
LOCATION '/tmp/revision_exam/processed/parquet';

INSERT OVERWRITE TABLE transactions_parquet
SELECT * FROM transactions_ext;
SELECT COUNT(*) FROM transactions_parquet;

SELECT type_transaction, SUM(montant)
FROM transactions_ext
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;
SELECT type_transaction, SUM(montant)
FROM transactions_managed
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;
SELECT type_transaction, SUM(montant)
FROM transactions_parquet
WHERE statut = 'VALIDEE'
GROUP BY type_transaction;

DESCRIBE FORMATTED transactions_ext;
DESCRIBE FORMATTED transactions_managed;
DESCRIBE FORMATTED transactions_parquet;

CREATE EXTERNAL TABLE transactions_partitionnees (
  id_transaction BIGINT,
  id_client INT,
  date_transaction DATE,
  type_transaction STRING,
  montant DECIMAL(12,2),
  canal STRING,
  statut STRING
)
PARTITIONED BY (mois STRING)
STORED AS ORC
LOCATION '/tmp/revision_exam/processed/partitionnees';

SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
INSERT OVERWRITE TABLE transactions_partitionnees
PARTITION (mois)
SELECT id_transaction, id_client, date_transaction, type_transaction,
       montant, canal, statut,
       SUBSTR(CAST(date_transaction AS STRING), 1, 7)
FROM transactions_ext;
SHOW PARTITIONS transactions_partitionnees;

SELECT SUM(montant)
FROM transactions_partitionnees
WHERE mois = '2026-02' AND statut = 'VALIDEE';

EXPLAIN
SELECT SUM(montant)
FROM transactions_managed
WHERE date_transaction >= '2026-02-01'
  AND date_transaction < '2026-03-01'
  AND statut = 'VALIDEE';
EXPLAIN
SELECT SUM(montant)
FROM transactions_partitionnees
WHERE mois = '2026-02' AND statut = 'VALIDEE';

CREATE EXTERNAL TABLE transactions_bucketed (
  id_transaction BIGINT, id_client INT, date_transaction DATE,
  type_transaction STRING, montant DECIMAL(12,2), canal STRING, statut STRING
)
CLUSTERED BY (id_client) INTO 8 BUCKETS
STORED AS ORC
LOCATION '/tmp/revision_exam/processed/bucketed';

INSERT OVERWRITE TABLE transactions_bucketed
SELECT * FROM transactions_ext;
SELECT COUNT(*) FROM transactions_bucketed;
DESCRIBE FORMATTED transactions_bucketed;
SELECT INPUT__FILE__NAME AS fichier, COUNT(*) AS nombre_transactions
FROM transactions_bucketed
GROUP BY INPUT__FILE__NAME;

CREATE EXTERNAL TABLE transactions_bucketed_sorted (
  id_transaction BIGINT, id_client INT, date_transaction DATE,
  type_transaction STRING, montant DECIMAL(12,2), canal STRING, statut STRING
)
CLUSTERED BY (id_client)
SORTED BY (id_client ASC, date_transaction ASC)
INTO 8 BUCKETS
STORED AS ORC
LOCATION '/tmp/revision_exam/processed/bucketed_sorted';
INSERT OVERWRITE TABLE transactions_bucketed_sorted
SELECT * FROM transactions_ext;

CREATE EXTERNAL TABLE transactions_partition_bucket (
  id_transaction BIGINT, id_client INT, date_transaction DATE,
  type_transaction STRING, montant DECIMAL(12,2), canal STRING, statut STRING
)
PARTITIONED BY (mois STRING)
CLUSTERED BY (id_client)
SORTED BY (id_client ASC)
INTO 8 BUCKETS
STORED AS ORC
LOCATION '/tmp/revision_exam/processed/partition_bucket';

INSERT OVERWRITE TABLE transactions_partition_bucket
PARTITION (mois)
SELECT id_transaction, id_client, date_transaction, type_transaction,
       montant, canal, statut,
       SUBSTR(CAST(date_transaction AS STRING), 1, 7)
FROM transactions_ext;
SHOW PARTITIONS transactions_partition_bucket;
SELECT COUNT(*) FROM transactions_partition_bucket;

SELECT id_client, COUNT(*) AS nombre_transactions,
       SUM(montant) AS montant_total
FROM transactions_partition_bucket
WHERE mois = '2026-02' AND id_client = 100 AND statut = 'VALIDEE'
GROUP BY id_client;

SELECT COUNT(*) AS nombre_transactions,
       ROUND(AVG(montant), 2) AS montant_moyen
FROM transactions_bucketed
TABLESAMPLE (BUCKET 1 OUT OF 8 ON id_client)
WHERE statut = 'VALIDEE';

SET mapreduce.job.reduces=2;
SET hive.tez.auto.reducer.parallelism=false;

INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/tri/ordre_global'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
SELECT id_client, id_transaction, montant
FROM transactions_ext
WHERE id_client <= 100
ORDER BY montant DESC;

INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/tri/distribution_tri'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
SELECT id_client, id_transaction, montant
FROM transactions_ext
WHERE id_client <= 100
DISTRIBUTE BY id_client
SORT BY id_client ASC, montant DESC;

INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/tri/cluster'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
SELECT id_client, id_transaction, montant
FROM transactions_ext
WHERE id_client <= 100
CLUSTER BY id_client;

RESET mapreduce.job.reduces;
RESET hive.tez.auto.reducer.parallelism;

CREATE EXTERNAL TABLE test_partitions (
  id_transaction BIGINT,
  montant DECIMAL(12,2)
)
PARTITIONED BY (mois STRING)
STORED AS TEXTFILE
LOCATION '/tmp/revision_exam/tests/partitions'
TBLPROPERTIES ('external.table.purge'='false');

ALTER TABLE test_partitions ADD IF NOT EXISTS PARTITION (mois='2026-01');
SHOW PARTITIONS test_partitions;

SHOW PARTITIONS test_partitions;
MSCK REPAIR TABLE test_partitions;
SHOW PARTITIONS test_partitions;
SELECT * FROM test_partitions;
ALTER TABLE test_partitions DROP IF EXISTS PARTITION (mois='2026-02');

CREATE TABLE transactions_schema_test
STORED AS ORC AS
SELECT id_transaction, id_client, montant
FROM transactions_ext
WHERE id_transaction <= 10;
ALTER TABLE transactions_schema_test
ADD COLUMNS (devise STRING COMMENT 'Devise du montant');
DESCRIBE transactions_schema_test;
SELECT * FROM transactions_schema_test;
ALTER TABLE transactions_schema_test
CHANGE COLUMN devise code_devise STRING;
ALTER TABLE transactions_schema_test
RENAME TO transactions_schema_archive;
DROP TABLE transactions_schema_archive;

CREATE TABLE transactions_complexes (
  id_transaction BIGINT,
  caracteristiques ARRAY<STRING>,
  attributs MAP<STRING,STRING>,
  details STRUCT<id_client:INT,montant:DECIMAL(12,2)>
)
STORED AS ORC;
INSERT OVERWRITE TABLE transactions_complexes
SELECT id_transaction,
       ARRAY(type_transaction, canal),
       MAP('statut', statut, 'canal', canal),
       NAMED_STRUCT('id_client', id_client, 'montant', montant)
FROM transactions_ext
WHERE id_transaction <= 10;
SELECT id_transaction, caracteristiques[0], caracteristiques[1],
       attributs['statut'], details.id_client, details.montant
FROM transactions_complexes;

SELECT t.id_transaction, element
FROM transactions_complexes t
LATERAL VIEW EXPLODE(t.caracteristiques) e AS element;

CREATE VIEW transactions_validees AS
SELECT id_transaction, id_client, date_transaction,
       type_transaction, montant, canal
FROM transactions_ext
WHERE statut = 'VALIDEE';
SELECT type_transaction, COUNT(*) AS nombre, SUM(montant) AS montant_total
FROM transactions_validees
GROUP BY type_transaction;
DROP VIEW transactions_validees;

EXPLAIN SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_managed WHERE id_client=100 AND statut='VALIDEE' AND date_transaction >= '2026-02-01' AND date_transaction < '2026-03-01' GROUP BY id_client;
SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_managed WHERE id_client=100 AND statut='VALIDEE' AND date_transaction >= '2026-02-01' AND date_transaction < '2026-03-01' GROUP BY id_client;

EXPLAIN SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_partitionnees WHERE id_client=100 AND statut='VALIDEE' AND mois='2026-02' GROUP BY id_client;
SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_partitionnees WHERE id_client=100 AND statut='VALIDEE' AND mois='2026-02' GROUP BY id_client;

EXPLAIN SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_bucketed WHERE id_client=100 AND statut='VALIDEE' AND date_transaction >= '2026-02-01' AND date_transaction < '2026-03-01' GROUP BY id_client;
SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_bucketed WHERE id_client=100 AND statut='VALIDEE' AND date_transaction >= '2026-02-01' AND date_transaction < '2026-03-01' GROUP BY id_client;

EXPLAIN SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_partition_bucket WHERE id_client=100 AND statut='VALIDEE' AND mois='2026-02' GROUP BY id_client;
SELECT id_client,COUNT(*) AS n,SUM(montant) AS total FROM transactions_partition_bucket WHERE id_client=100 AND statut='VALIDEE' AND mois='2026-02' GROUP BY id_client;
SELECT id_client,id_transaction,montant,INPUT__FILE__NAME AS fichier FROM transactions_bucketed WHERE id_client=100 LIMIT 20;
SELECT id_client,COUNT(*) AS nombre_transactions,COUNT(DISTINCT INPUT__FILE__NAME) AS nombre_fichiers FROM transactions_bucketed GROUP BY id_client HAVING COUNT(DISTINCT INPUT__FILE__NAME)>1;
SELECT id_client,id_transaction,montant FROM transactions_bucketed TABLESAMPLE(BUCKET 1 OUT OF 8 ON id_client) LIMIT 20;
SELECT COUNT(*) AS n,ROUND(AVG(montant),2) AS moyenne FROM transactions_ext WHERE statut='VALIDEE';
SET mapreduce.job.reduces=2;
SET hive.tez.auto.reducer.parallelism=false;
INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/tri/tri_local'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' STORED AS TEXTFILE
SELECT id_client,id_transaction,montant FROM transactions_ext WHERE id_client<=100 SORT BY montant DESC;
INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/tri/distribution'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' STORED AS TEXTFILE
SELECT id_client,id_transaction,montant FROM transactions_ext WHERE id_client<=100 DISTRIBUTE BY id_client;
