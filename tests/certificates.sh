#!/bin/sh
# Makes an authority and a certificate that it gives to localhost: certificates.sh DIRECTORY
set -eu
cd "$1"
key="ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 2"
openssl req -x509 -newkey $key -subj /CN=authority -keyout ca.key -out ca.crt \
  -addext "keyUsage=critical,keyCertSign" 2> /dev/null
openssl req -x509 -newkey $key -subj /CN=localhost -keyout server.key -out server.crt \
  -CA ca.crt -CAkey ca.key -addext "subjectAltName=DNS:localhost" \
  -addext "basicConstraints=critical,CA:FALSE" 2> /dev/null
