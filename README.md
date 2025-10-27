# Environnement Data Warehouse (SQL Server + Oracle)

Ce dépôt fournit un exemple d'environnement local pour un datawarehouse composé de :

- un serveur SQL Server (container Docker)
- une base Oracle XE (container Docker)
- des scripts d'initialisation pour créer un schéma / tables d'exemple

Important : SSIS (SQL Server Integration Services) est une technologie Windows et n'est pas disponible dans les images Linux de SQL Server. Vous avez plusieurs options pour disposer d'un "serveur SSIS" :

- Exécuter SSIS sur une machine Windows (VM, WSLg/Windows container) avec SQL Server Data Tools / Integration Services installé. Vous pouvez déployer des packages sur une instance SQL Server Integration Services et utiliser `SSISDB`.
- Utiliser une alternative open-source cross-platform (ex : Apache Airflow, Pentaho / Kettle) pour exécuter des jobs ETL sur Linux.
- Utiliser un service cloud (ex : Azure-SSIS Integration Runtime) si vous travaillez dans Azure.

Ce dépôt prépare l'infrastructure (SQL Server + Oracle) et donne des scripts pour initialiser les bases. Il ne contient pas de moteur SSIS Windows.

Fichiers créés

- `docker-compose.yml` : compose avec les services `mssql` et `oracle`.
- `scripts/init_mssql.sql` : script d'initialisation SQL Server (création DB DW, tables d'exemple).
- `scripts/init_oracle.sql` : script d'initialisation Oracle (création user `dw`, tables d'exemple).
- `scripts/initialize.sh` : script bash pour démarrer les conteneurs et lancer les scripts d'init (requiert Docker).

Comment démarrer (prérequis)

- Docker et Docker Compose installés.
- Sur Linux : assurez-vous d'avoir assez de ressources (mem >= 4GB recommandé pour Oracle XE).

Lancer l'environnement

1) Copier les mots de passe par défaut dans un endroit sécurisé ou mettre à jour `docker-compose.yml` avant d'exécuter.

2) Lancer les conteneurs et l'initialisation :

```bash
chmod +x scripts/initialize.sh
./scripts/initialize.sh
```

3) Connexion aux bases :

- SQL Server :
	- hôte : localhost
	- port : 1433
	- utilisateur : SA
	- mot de passe : Your_strong!Passw0rd
	- DB : DW

- Oracle :
	- hôte : localhost
	- port : 1521
	- service (PDB) : XEPDB1 (vérifier selon l'image)
	- utilisateur : dw / dw_password

Notes et limites

- SSIS : si votre objectif est d'exécuter des packages SSIS, il faudra une machine Windows / Windows container avec SSIS installé ou utiliser Azure-SSIS. Voir la section "Options pour SSIS" ci-dessus.
- Drivers : pour se connecter à Oracle depuis Python, Java ou autre, vous devrez installer le client Oracle (ex: Oracle Instant Client) si nécessaire.

Prochaines suggestions (optionnelles)

- Fournir un conteneur Windows avec SSIS (nécessite hôte Windows / Docker Windows).
- Ajouter un exemple d'ETL (Airflow DAG, script Python) qui copie des données Oracle -> SQL Server pour simuler le rôle d'un package SSIS.
- Ajouter des tests automatisés pour valider la connexion et la création des objets.
# https-github.com-orgs-gitkraken-packages