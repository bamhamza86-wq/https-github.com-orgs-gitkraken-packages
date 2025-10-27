#!/usr/bin/env bash
set -euo pipefail

# Script d'aide pour démarrer les conteneurs et appliquer les scripts d'initialisation.
# Nécessite : docker et docker-compose.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Démarrage des conteneurs..."
docker compose up -d

echo "Attente du démarrage de SQL Server (jusqu'à ~3 minutes)..."
until docker exec mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P 'Your_strong!Passw0rd' -Q 'select 1' >/dev/null 2>&1; do
  echo -n '.'; sleep 5
done
echo "\nSQL Server prêt. Exécution du script d'initialisation..."

docker cp "$ROOT_DIR/scripts/init_mssql.sql" mssql:/init_mssql.sql
docker exec -i mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P 'Your_strong!Passw0rd' -i /init_mssql.sql

echo "Initialisation SQL Server terminée."

echo "Attente du démarrage d'Oracle (cela peut prendre 1-2 minutes)..."
until docker exec oracle bash -c "tnsping || true" | grep -i "TNS Ping" >/dev/null 2>&1 || docker logs oracle 2>&1 | grep -i "Database ready to use" >/dev/null 2>&1; do
  echo -n '.'; sleep 5
done
echo "\nOracle semble prêt. Exécution du script d'initialisation Oracle (via sqlplus)..."

# Copier le script et l'exécuter avec sqlplus (présent dans l'image gvenzl)
docker cp "$ROOT_DIR/scripts/init_oracle.sql" oracle:/init_oracle.sql
docker exec -i oracle bash -c "echo 'exit' > /tmp/finish; sqlplus system/\$ORACLE_PASSWORD@//localhost:1521/XEPDB1 @/init_oracle.sql || true"

echo "Initialisation Oracle terminée (vérifiez les logs si besoin)."

echo "Done. Bases créées : SQL Server (DW) et Oracle (user dw)."

echo "Remarques :
- Pour SSIS : SSIS est une technologie Windows et ne tourne pas dans un conteneur Linux; voir README.md pour options/alternatives."
