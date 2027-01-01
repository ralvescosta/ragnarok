#!/bin/bash
set -euo pipefail
cd /rathena

: "${RA_DB_HOST:=db}" "${RA_DB_PORT:=3306}" "${RA_DB_NAME:=ragnarok}" "${RA_DB_LOG_NAME:=ragnarok_logs}"
: "${RA_DB_USER:=ragnarok}" "${RA_DB_PASSWORD:=ragnarok}" "${RA_SERVER_IP:=127.0.0.1}" "${RA_SERVER_NAME:=LocalRO}"
: "${RA_NEW_ACCOUNT:=yes}"

mkdir -p conf/import
cp -n conf/import-tmpl/* conf/import/ 2>/dev/null || true

cat > conf/import/inter_conf.txt <<CONF
login_server_ip: ${RA_DB_HOST}
login_server_port: ${RA_DB_PORT}
login_server_id: ${RA_DB_USER}
login_server_pw: ${RA_DB_PASSWORD}
login_server_db: ${RA_DB_NAME}
char_server_ip: ${RA_DB_HOST}
char_server_port: ${RA_DB_PORT}
char_server_id: ${RA_DB_USER}
char_server_pw: ${RA_DB_PASSWORD}
char_server_db: ${RA_DB_NAME}
map_server_ip: ${RA_DB_HOST}
map_server_port: ${RA_DB_PORT}
map_server_id: ${RA_DB_USER}
map_server_pw: ${RA_DB_PASSWORD}
map_server_db: ${RA_DB_NAME}
ipban_db_ip: ${RA_DB_HOST}
ipban_db_port: ${RA_DB_PORT}
ipban_db_id: ${RA_DB_USER}
ipban_db_pw: ${RA_DB_PASSWORD}
ipban_db_db: ${RA_DB_NAME}
web_server_ip: ${RA_DB_HOST}
web_server_port: ${RA_DB_PORT}
web_server_id: ${RA_DB_USER}
web_server_pw: ${RA_DB_PASSWORD}
web_server_db: ${RA_DB_NAME}
log_db_ip: ${RA_DB_HOST}
log_db_port: ${RA_DB_PORT}
log_db_id: ${RA_DB_USER}
log_db_pw: ${RA_DB_PASSWORD}
log_db_db: ${RA_DB_LOG_NAME}
CONF

cat > conf/import/login_conf.txt <<CONF
bind_ip: 0.0.0.0
new_account: ${RA_NEW_ACCOUNT}
CONF

cat > conf/import/char_conf.txt <<CONF
server_name: ${RA_SERVER_NAME}
bind_ip: 0.0.0.0
char_ip: ${RA_SERVER_IP}
login_ip: 127.0.0.1
CONF

cat > conf/import/map_conf.txt <<CONF
bind_ip: 0.0.0.0
map_ip: ${RA_SERVER_IP}
char_ip: 127.0.0.1
CONF

until mariadb -h"${RA_DB_HOST}" -P"${RA_DB_PORT}" -u"${RA_DB_USER}" -p"${RA_DB_PASSWORD}" "${RA_DB_NAME}" -e 'select 1' >/dev/null 2>&1; do
  echo "waiting for database..."; sleep 2
done

./login-server & sleep 2
./char-server & sleep 2
./map-server &
wait -n
exit $?
