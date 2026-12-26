SET hive.query.results.cache.enabled=false;
USE movielens_lab2612;
CREATE TABLE IF NOT EXISTS ratings_orc_gerees (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) STORED AS ORC TBLPROPERTIES ('transactional'='true','transactional_properties'='insert_only');
DESCRIBE FORMATTED ratings_orc_gerees;
INSERT INTO ratings_orc_gerees SELECT * FROM ratings_ext;
SELECT COUNT(*) AS lignes FROM ratings_orc_gerees;
