#!/bin/sh
# Prepares a server for tests/live: its users, how each of them has to sign in, and TLS.
#
#   prepare.sh DATA CERTIFICATES [PSQL ARGUMENTS]
#
# DATA is the directory of the server, which runs, and CERTIFICATES one with server.crt
# and server.key.
set -eu
data=$1
certificates=$2
shift 2

cp "$certificates/server.crt" "$certificates/server.key" "$data/"
chmod 600 "$data/server.key"
cat > "$data/pg_hba.conf" <<'END'
local all all trust
host all plain all password
host all old all md5
host all all all scram-sha-256
END
psql -v ON_ERROR_STOP=1 -q "$@" <<'END'
set password_encryption = 'scram-sha-256';
create role ann login password 'secret' in role pg_signal_backend;
create role plain login password 'secret';
set password_encryption = 'md5';
create role old login password 'secret';
create database shop owner ann;
alter system set ssl = on;
select pg_reload_conf();
END
