#!/bin/sh
# Starts a server on localhost in a temporary directory, and runs the tests with it.
#
# SARU names the saru to use, and POSTGRES_BIN the directory with the programs of the server.
set -eu
cd "$(dirname "$0")"
saru=${SARU:-saru}
PATH=${POSTGRES_BIN:-$(pg_config --bindir)}:$PATH
dir=$(mktemp -d)
export LC_ALL=C
trap 'pg_ctl -D "$dir/data" -m immediate stop > /dev/null 2>&1 || true; rm -rf "$dir"' EXIT
trap 'exit 1' INT TERM

sh certificates.sh "$dir"
initdb -D "$dir/data" -U postgres -A trust --no-sync --encoding UTF8 --locale C > /dev/null
port=$((20000 + $$ % 20000))
pg_ctl -D "$dir/data" -w -l "$dir/log" -o "-p $port -k $dir -c listen_addresses=localhost -c fsync=off" start > /dev/null
sh prepare.sh "$dir/data" "$dir" -h "$dir" -p "$port" -U postgres
POSTGRES="localhost:$port" POSTGRES_ROOTS="$dir/ca.crt" "$saru" test --strict .. || { cat "$dir/log"; exit 1; }
