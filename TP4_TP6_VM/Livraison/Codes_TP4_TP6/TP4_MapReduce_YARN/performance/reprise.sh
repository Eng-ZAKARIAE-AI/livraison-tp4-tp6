set -euo pipefail
cd ~/lab2612/tp4-mapreduce-yarn/perf1226113905
test "$(wc -l < durees.csv)" -eq 10
test ! -e reprise.log
cp r1-false-3.log incident-client.log
curl -fsS localhost:8088/ws/v1/cluster/apps/application_1798284432542_0014 > application_0014.json
exec >> protocole.log 2>&1
set -x
c=tp4-resourcemanager
id=perf1226113905
input=/tp4/entrees/$id
out=/tp4/sorties/$id-reprise
docker exec "$c" hdfs dfs -mkdir "$out"
i=3
for r in 1 2; do for b in true false; do
 if [[ "$r-$b" == 1-true ]]; then continue; fi
 n=r$r-$b-$i
 start=$(date +%s)
 docker exec "$c" hadoop jar /tmp/$id/ventes.jar ma.eniad.bigdata.VentesMagasins -Dmapreduce.job.reduces=$r -Dtp4.combiner=$b "$input" "$out/$n" > "$n-suite.log" 2>&1
 cp "$n-suite.log" "$n.log"
 echo "$r,$b,$i,$(( $(date +%s) - start ))" >> durees.csv
 docker exec "$c" hdfs dfs -cat "$out/$n/part-r-*" | LC_ALL=C sort > "$n.tsv"
 diff -s attendu.tsv "$n.tsv"
done; done
echo FIN