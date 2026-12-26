-- Révision uniquement. Bases et destinations neuves requises. Lire README.md.
SET hive.query.results.cache.enabled=false;
USE banque_revision_exam;
SET hive.txn.manager;
SET hive.strict.managed.tables;
CREATE TABLE transactions_orc_gerees (
 id_transaction BIGINT, id_client INT, date_transaction DATE,
 type_transaction STRING, montant DECIMAL(12,2), canal STRING, statut STRING
) STORED AS ORC TBLPROPERTIES ('transactional'='true','transactional_properties'='insert_only');
DESCRIBE FORMATTED transactions_orc_gerees;
INSERT INTO transactions_orc_gerees SELECT * FROM transactions_ext;
SELECT COUNT(*) AS lignes FROM transactions_orc_gerees;
SELECT type_transaction,SUM(montant) FROM transactions_orc_gerees WHERE statut='VALIDEE' GROUP BY type_transaction;
