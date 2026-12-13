#!/usr/bin/env bash

set -euo pipefail

apisix_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cert_dir="$apisix_dir/tls"
mkdir -p -- "$cert_dir"
openssl req -x509 -newkey rsa:2048 \
  -keyout "$cert_dir/server.key" \
  -out "$cert_dir/server.crt" \
  -days 365 \
  -nodes \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost"
