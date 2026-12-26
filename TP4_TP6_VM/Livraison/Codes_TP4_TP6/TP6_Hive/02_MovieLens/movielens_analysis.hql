-- Révision uniquement. Bases et destinations neuves requises. Lire README.md.
SET hive.query.results.cache.enabled=false;
SET mapreduce.framework.name=yarn;
CREATE DATABASE movielens_revision_exam;
USE movielens_revision_exam;

CREATE EXTERNAL TABLE ratings_ext (
  user_id INT, movie_id INT, rating INT, timestamp_rating BIGINT
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION '/tmp/lab2612/movielens/raw/ratings';

CREATE EXTERNAL TABLE movies_ext (
  movie_id INT, title STRING, genres STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION '/tmp/lab2612/movielens/raw/movies';

CREATE EXTERNAL TABLE users_ext (
  user_id INT, gender STRING, age INT, occupation INT, zip_code STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
STORED AS TEXTFILE
LOCATION '/tmp/lab2612/movielens/raw/users';

CREATE TABLE ratings_orc
STORED AS ORC
AS SELECT user_id, movie_id, rating, timestamp_rating
FROM ratings_ext;

SHOW TABLES;
SELECT COUNT(*) FROM ratings_ext;
SELECT COUNT(*) FROM movies_ext;
SELECT COUNT(*) FROM users_ext;
DESCRIBE FORMATTED ratings_orc;

-- 4.5.3 / Analyses reproductibles en UTC
SET hive.local.time.zone=UTC;
SET hive.query.results.cache.enabled=false;
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
SELECT COUNT(*) AS evaluations, COUNT(DISTINCT user_id) AS utilisateurs, COUNT(DISTINCT movie_id) AS films, AVG(rating) AS moyenne FROM ratings_orc;
SELECT rating,COUNT(*) AS votes FROM ratings_orc GROUP BY rating ORDER BY rating;
CREATE TABLE synthese_films STORED AS ORC AS
SELECT m.movie_id,m.title,m.genres,COUNT(r.rating) AS votes,AVG(r.rating) AS moyenne
FROM movies_ext m JOIN ratings_orc r ON m.movie_id=r.movie_id GROUP BY m.movie_id,m.title,m.genres;
SELECT movie_id,title,votes FROM synthese_films ORDER BY votes DESC,movie_id LIMIT 10;
SELECT movie_id,title,votes,moyenne FROM synthese_films WHERE votes>=100 ORDER BY moyenne DESC,movie_id LIMIT 10;
SELECT user_id,COUNT(*) AS votes FROM ratings_orc GROUP BY user_id ORDER BY votes DESC,user_id LIMIT 10;
SELECT u.age,COUNT(*) AS votes,AVG(r.rating) AS moyenne FROM ratings_orc r JOIN users_ext u ON r.user_id=u.user_id GROUP BY u.age ORDER BY u.age;
SELECT genre,SUM(votes) AS evaluations,SUM(moyenne*votes)/SUM(votes) AS note_moyenne
FROM synthese_films LATERAL VIEW EXPLODE(SPLIT(genres,'[|]')) g AS genre GROUP BY genre ORDER BY genre;
SELECT movie_id,title,votes,moyenne FROM synthese_films WHERE votes>=100 AND ARRAY_CONTAINS(SPLIT(genres,'[|]'),'Action') ORDER BY moyenne DESC,movie_id LIMIT 5;
SELECT YEAR(FROM_UNIXTIME(timestamp_rating)) AS annee,COUNT(*) AS votes FROM ratings_orc GROUP BY YEAR(FROM_UNIXTIME(timestamp_rating)) ORDER BY annee;
-- Plan de la requête sur les notes brutes
EXPLAIN SELECT m.movie_id,m.title,AVG(r.rating) AS moyenne FROM ratings_orc r JOIN movies_ext m ON r.movie_id=m.movie_id GROUP BY m.movie_id,m.title HAVING COUNT(*)>=100 ORDER BY moyenne DESC,m.movie_id LIMIT 10;
SELECT m.movie_id,m.title,AVG(r.rating) AS moyenne FROM ratings_orc r JOIN movies_ext m ON r.movie_id=m.movie_id GROUP BY m.movie_id,m.title HAVING COUNT(*)>=100 ORDER BY moyenne DESC,m.movie_id LIMIT 10;
CREATE TABLE ratings_parquet STORED AS PARQUET AS SELECT * FROM ratings_ext;
DESCRIBE FORMATTED ratings_parquet;
SELECT rating,COUNT(*) AS n FROM ratings_ext GROUP BY rating;
SELECT rating,COUNT(*) AS n FROM ratings_orc GROUP BY rating;
SELECT rating,COUNT(*) AS n FROM ratings_parquet GROUP BY rating;
CREATE TABLE ratings_annee (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) PARTITIONED BY (annee INT) STORED AS ORC;
INSERT OVERWRITE TABLE ratings_annee PARTITION(annee) SELECT user_id,movie_id,rating,timestamp_rating,YEAR(FROM_UNIXTIME(timestamp_rating)) FROM ratings_ext;
SHOW PARTITIONS ratings_annee;
EXPLAIN SELECT AVG(rating) FROM ratings_orc WHERE YEAR(FROM_UNIXTIME(timestamp_rating))=2001;
EXPLAIN SELECT AVG(rating) FROM ratings_annee WHERE annee=2001;
CREATE TABLE ratings_bucketed (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) CLUSTERED BY (user_id) INTO 8 BUCKETS STORED AS ORC;
INSERT OVERWRITE TABLE ratings_bucketed SELECT * FROM ratings_ext;
DESCRIBE FORMATTED ratings_bucketed;
SELECT INPUT__FILE__NAME,COUNT(*) FROM ratings_bucketed GROUP BY INPUT__FILE__NAME;
CREATE TABLE ratings_sorted (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) CLUSTERED BY (movie_id) SORTED BY(movie_id ASC,rating ASC) INTO 8 BUCKETS STORED AS ORC;
INSERT OVERWRITE TABLE ratings_sorted SELECT * FROM ratings_ext;
CREATE TABLE ratings_mix (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) PARTITIONED BY(annee INT) CLUSTERED BY(user_id) INTO 8 BUCKETS STORED AS ORC;
INSERT OVERWRITE TABLE ratings_mix PARTITION(annee) SELECT user_id,movie_id,rating,timestamp_rating,YEAR(FROM_UNIXTIME(timestamp_rating)) FROM ratings_ext;
SHOW PARTITIONS ratings_mix;
EXPLAIN SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_orc WHERE user_id=1 AND YEAR(FROM_UNIXTIME(timestamp_rating))=2000;
SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_orc WHERE user_id=1 AND YEAR(FROM_UNIXTIME(timestamp_rating))=2000;
EXPLAIN SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_annee WHERE user_id=1 AND annee=2000;
SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_annee WHERE user_id=1 AND annee=2000;
EXPLAIN SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_bucketed WHERE user_id=1 AND YEAR(FROM_UNIXTIME(timestamp_rating))=2000;
SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_bucketed WHERE user_id=1 AND YEAR(FROM_UNIXTIME(timestamp_rating))=2000;
EXPLAIN SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_mix WHERE user_id=1 AND annee=2000;
SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_mix WHERE user_id=1 AND annee=2000;
SET mapreduce.job.reduces=2;
SET hive.tez.auto.reducer.parallelism=false;
INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/movielens/tri/users' ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' SELECT user_id,movie_id,rating FROM ratings_orc DISTRIBUTE BY user_id SORT BY user_id,rating DESC;
INSERT OVERWRITE DIRECTORY '/tmp/revision_exam/movielens/tri/films' ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' SELECT movie_id,user_id,rating FROM ratings_orc CLUSTER BY movie_id;
SELECT COUNT(*) AS n,AVG(rating) AS moyenne FROM ratings_bucketed TABLESAMPLE(BUCKET 1 OUT OF 8 ON user_id);
CREATE EXTERNAL TABLE test_annees (movie_id INT) PARTITIONED BY(annee INT) STORED AS TEXTFILE LOCATION '/tmp/revision_exam/movielens/tests' TBLPROPERTIES ('external.table.purge'='false');
ALTER TABLE test_annees ADD IF NOT EXISTS PARTITION(annee=2000);
SHOW PARTITIONS test_annees;
MSCK REPAIR TABLE test_annees;
SHOW PARTITIONS test_annees;
ALTER TABLE test_annees DROP IF EXISTS PARTITION(annee=2001);
SHOW PARTITIONS test_annees;
CREATE TABLE films_test (movie_id INT) STORED AS TEXTFILE;
ALTER TABLE films_test ADD COLUMNS (libelle STRING);
DESCRIBE films_test;
ALTER TABLE films_test CHANGE COLUMN libelle titre STRING;
DESCRIBE films_test;
CREATE TABLE films_complexes STORED AS ORC AS SELECT movie_id,SPLIT(genres,'[|]') AS liste,NAMED_STRUCT('id',movie_id,'titre',title) AS fiche,MAP('titre',title,'genres',genres) AS attributs FROM movies_ext;
SELECT genre,COUNT(*) AS films FROM films_complexes LATERAL VIEW EXPLODE(liste) g AS genre GROUP BY genre ORDER BY genre;
SELECT fiche.id,fiche.titre,attributs['genres'] FROM films_complexes WHERE movie_id<=5;
CREATE VIEW films_100 AS SELECT * FROM synthese_films WHERE votes>=100;
SELECT COUNT(*) AS films_eligibles FROM films_100;

-- Dans une session DbTxnManager avec hive.support.concurrency=true
SET hive.query.results.cache.enabled=false;
USE movielens_revision_exam;
CREATE TABLE IF NOT EXISTS ratings_orc_gerees (user_id INT,movie_id INT,rating INT,timestamp_rating BIGINT) STORED AS ORC TBLPROPERTIES ('transactional'='true','transactional_properties'='insert_only');
DESCRIBE FORMATTED ratings_orc_gerees;
INSERT INTO ratings_orc_gerees SELECT * FROM ratings_ext;
SELECT COUNT(*) AS lignes FROM ratings_orc_gerees;
