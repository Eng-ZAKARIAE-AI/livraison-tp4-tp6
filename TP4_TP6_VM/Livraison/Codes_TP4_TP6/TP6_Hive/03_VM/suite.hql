SELECT id_client,id_transaction,montant,INPUT__FILE__NAME AS fichier FROM transactions_bucketed WHERE id_client=100 LIMIT 20;
SELECT id_client,COUNT(*) AS nombre_transactions,COUNT(DISTINCT INPUT__FILE__NAME) AS nombre_fichiers FROM transactions_bucketed GROUP BY id_client HAVING COUNT(DISTINCT INPUT__FILE__NAME)>1;
SELECT id_client,id_transaction,montant FROM transactions_bucketed TABLESAMPLE(BUCKET 1 OUT OF 8 ON id_client) LIMIT 20;
SELECT COUNT(*) AS n,ROUND(AVG(montant),2) AS moyenne FROM transactions_ext WHERE statut='VALIDEE';
SET mapreduce.job.reduces=2;
SET hive.tez.auto.reducer.parallelism=false;
INSERT OVERWRITE DIRECTORY '/tmp/lab2612/tri/tri_local'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' STORED AS TEXTFILE
SELECT id_client,id_transaction,montant FROM transactions_ext WHERE id_client<=100 SORT BY montant DESC;
INSERT OVERWRITE DIRECTORY '/tmp/lab2612/tri/distribution'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' STORED AS TEXTFILE
SELECT id_client,id_transaction,montant FROM transactions_ext WHERE id_client<=100 DISTRIBUTE BY id_client;
