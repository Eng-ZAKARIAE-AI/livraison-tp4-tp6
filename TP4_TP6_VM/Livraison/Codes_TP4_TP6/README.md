# Codes des TP4 et TP6
Zakariae El Haddouchi  |  Pr. Nabil Alami

## TP4 · MapReduce et YARN
Les trois programmes Java sont dans src. Le guide Docker et les scripts supposent le cluster du dépôt. Les petits jeux sont dans donnees et les résultats VM dans references. Les durées concernent le jeu de volume distinct.

## TP6 · Hive
Les dossiers 01 et 02 contiennent les versions de révision présentées en annexe. Elles utilisent des bases neuves et les données HDFS de la VM. Lire le guide avant toute exécution. Le dossier 03 conserve les étapes historiques de la VM, y compris les reprises. Ne pas les enchaîner. Les vérifications de 04 supposent les sorties et les chemins du projet original.

Les écritures OVERWRITE et les suppressions de tables de test nécessitent des destinations isolées. Pour les tables gérées, utiliser une session DbTxnManager avec hive.support.concurrency=true.

[Dépôt GitHub](https://github.com/Eng-ZAKARIAE-AI/livraison-tp4-tp6/)

## Index des fichiers

- [TP4_MapReduce_YARN/compose.yarn.yaml](./TP4_MapReduce_YARN/compose.yarn.yaml)
- [TP4_MapReduce_YARN/config/mapred-site.xml](./TP4_MapReduce_YARN/config/mapred-site.xml)
- [TP4_MapReduce_YARN/config/yarn-site.xml](./TP4_MapReduce_YARN/config/yarn-site.xml)
- [TP4_MapReduce_YARN/donnees/texte.txt](./TP4_MapReduce_YARN/donnees/texte.txt)
- [TP4_MapReduce_YARN/donnees/transactions.csv](./TP4_MapReduce_YARN/donnees/transactions.csv)
- [TP4_MapReduce_YARN/donnees/variantes.txt](./TP4_MapReduce_YARN/donnees/variantes.txt)
- [TP4_MapReduce_YARN/donnees/ventes.csv](./TP4_MapReduce_YARN/donnees/ventes.csv)
- [TP4_MapReduce_YARN/performance/durees.csv](./TP4_MapReduce_YARN/performance/durees.csv)
- [TP4_MapReduce_YARN/README.md](./TP4_MapReduce_YARN/README.md)
- [TP4_MapReduce_YARN/references/transactions.tsv](./TP4_MapReduce_YARN/references/transactions.tsv)
- [TP4_MapReduce_YARN/references/ventes.tsv](./TP4_MapReduce_YARN/references/ventes.tsv)
- [TP4_MapReduce_YARN/references/wordcount-hadoop.tsv](./TP4_MapReduce_YARN/references/wordcount-hadoop.tsv)
- [TP4_MapReduce_YARN/references/wordcount-java.tsv](./TP4_MapReduce_YARN/references/wordcount-java.tsv)
- [TP4_MapReduce_YARN/scripts/compiler.sh](./TP4_MapReduce_YARN/scripts/compiler.sh)
- [TP4_MapReduce_YARN/scripts/executer.sh](./TP4_MapReduce_YARN/scripts/executer.sh)
- [TP4_MapReduce_YARN/scripts/generer_volume.py](./TP4_MapReduce_YARN/scripts/generer_volume.py)
- [TP4_MapReduce_YARN/src/TransactionsFinancieres.java](./TP4_MapReduce_YARN/src/TransactionsFinancieres.java)
- [TP4_MapReduce_YARN/src/VentesMagasins.java](./TP4_MapReduce_YARN/src/VentesMagasins.java)
- [TP4_MapReduce_YARN/src/WordCountTP4.java](./TP4_MapReduce_YARN/src/WordCountTP4.java)
- [TP6_Hive/01_Banque/banque.hql](./TP6_Hive/01_Banque/banque.hql)
- [TP6_Hive/01_Banque/banque_geree.hql](./TP6_Hive/01_Banque/banque_geree.hql)
- [TP6_Hive/02_MovieLens/movielens_analysis.hql](./TP6_Hive/02_MovieLens/movielens_analysis.hql)
- [TP6_Hive/03_VM/banque2.hql](./TP6_Hive/03_VM/banque2.hql)
- [TP6_Hive/03_VM/banque3.hql](./TP6_Hive/03_VM/banque3.hql)
- [TP6_Hive/03_VM/banque_complete.hql](./TP6_Hive/03_VM/banque_complete.hql)
- [TP6_Hive/03_VM/gestionfilm.hql](./TP6_Hive/03_VM/gestionfilm.hql)
- [TP6_Hive/03_VM/movielens_analysis.hql](./TP6_Hive/03_VM/movielens_analysis.hql)
- [TP6_Hive/03_VM/schemafinal.hql](./TP6_Hive/03_VM/schemafinal.hql)
- [TP6_Hive/04_Controles/verification_films.py](./TP6_Hive/04_Controles/verification_films.py)
- [TP6_Hive/04_Controles/verification_tris.py](./TP6_Hive/04_Controles/verification_tris.py)
- [TP6_Hive/Guide_Hive.md](./TP6_Hive/Guide_Hive.md)