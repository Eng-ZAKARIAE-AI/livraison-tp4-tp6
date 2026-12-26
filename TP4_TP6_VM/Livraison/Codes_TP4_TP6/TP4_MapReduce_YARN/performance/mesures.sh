set -euo pipefail
cd ~/lab2612/tp4-mapreduce-yarn
id=perf$(date +%m%d%H%M%S)
mkdir "$id"
exec > "$id/protocole.log" 2>&1
set -x
c=tp4-resourcemanager
input=/tp4/entrees/$id
out=/tp4/sorties/$id
chmod a+rx donnees/volume/ventes
chmod a+r src/VentesMagasins.java donnees/volume/ventes/*
wc -l donnees/volume/ventes/*
docker exec "$c" mkdir /tmp/$id
docker cp src/VentesMagasins.java "$c:/tmp/$id/"
docker exec -w /tmp/$id "$c" bash -ec 'javac -version; mkdir classes; javac -encoding UTF-8 -cp "$(hadoop classpath --glob)" -d classes VentesMagasins.java; jar cf ventes.jar -C classes .; jar tf ventes.jar'
docker cp donnees/volume/ventes "$c:/tmp/$id/"
docker exec "$c" hdfs dfs -mkdir -p "$out"
docker exec "$c" hdfs dfs -put /tmp/$id/ventes "$input"
docker exec "$c" hdfs dfs -ls "$input"
docker exec "$c" hdfs getconf -confKey dfs.blocksize
docker exec "$c" hdfs fsck "$input" -files -blocks -locations > "$id/fsck.log" 2>&1
tr -d '\r' < donnees/volume/attendus/ventes.tsv > "$id/attendu.tsv"
cd "$id"
echo 'reducers,combiner,repetition,secondes' > durees.csv
for i in 1 2 3; do for r in 1 2; do for b in true false; do
 n=r$r-$b-$i
 start=$(date +%s)
 docker exec "$c" hadoop jar /tmp/$id/ventes.jar ma.eniad.bigdata.VentesMagasins -Dmapreduce.job.reduces=$r -Dtp4.combiner=$b "$input" "$out/$n" > "$n.log" 2>&1
 echo "$r,$b,$i,$(( $(date +%s) - start ))" >> durees.csv
 docker exec "$c" hdfs dfs -cat "$out/$n/part-r-*" | LC_ALL=C sort > "$n.tsv"
 diff -s attendu.tsv "$n.tsv"
done; done; done
echo FIN