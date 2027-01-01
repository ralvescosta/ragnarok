#!/bin/bash
set -euo pipefail
mariadb -uroot -p"${MARIADB_ROOT_PASSWORD}" <<SQL
CREATE DATABASE IF NOT EXISTS ${RA_DB_LOG_NAME};
GRANT ALL PRIVILEGES ON ${RA_DB_LOG_NAME}.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;
SQL
for f in main.sql web.sql roulette_default_data.sql; do
  mariadb -uroot -p"${MARIADB_ROOT_PASSWORD}" "${MARIADB_DATABASE}" < /sql-files/$f
done
mariadb -uroot -p"${MARIADB_ROOT_PASSWORD}" "${RA_DB_LOG_NAME}" < /sql-files/logs.sql
