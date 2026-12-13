#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/scripts/load-env.sh"
cd -- "$repo_root"

: "${ADMIN_KEY:?Set ADMIN_KEY in the repository .env}"
: "${SERVICE_KEY:?Set SERVICE_KEY in the repository .env}"
: "${APISIX_ADMIN_URL:=http://127.0.0.1:9180/apisix/admin}"

for command in docker curl jq openssl; do
    if ! command -v "$command" >/dev/null; then
        printf 'Required command is missing: %s\n' "$command" >&2
        exit 1
    fi
done

docker compose config --quiet
docker info --format '{{.ServerVersion}}' >/dev/null
if ! docker image inspect iot-auth-manager:latest >/dev/null; then
    printf 'Make iot-auth-manager:latest available locally before running make project.\n' >&2
    exit 1
fi

ensure_pair() {
    local first=$1 second=$2 generator=$3
    if [[ -s "$first" && -r "$first" && -s "$second" && -r "$second" ]]; then
        return
    fi
    if [[ -e "$first" || -L "$first" || -e "$second" || -L "$second" ]]; then
        printf 'Both files must be readable and nonempty: %s and %s\n' "$first" "$second" >&2
        exit 1
    fi
    bash "$generator"
}

ensure_pair keys/private.pem keys/public.pem keys/makeKeys.sh
ensure_pair APISIX/tls/server.key APISIX/tls/server.crt APISIX/scripts/self-cert.sh
if [[ ! -r "$PUB_KEY_PATH" || ! -s "$PUB_KEY_PATH" ]]; then
    printf 'Public key is missing, unreadable, or empty: %s\n' "$PUB_KEY_PATH" >&2
    exit 1
fi

docker build -t example-api:latest APISIX/example
docker compose up -d

printf 'Waiting for the APISIX Admin API...\n'
deadline=$((SECONDS + 60))
while ! curl --fail --silent --output /dev/null --max-time 2 \
    -H "X-API-KEY: ${ADMIN_KEY}" "${APISIX_ADMIN_URL%/}/routes"; do
    if (( SECONDS >= deadline )); then
        printf 'APISIX Admin API did not become ready at %s. Check ADMIN_KEY and docker compose logs apisix.\n' \
            "$APISIX_ADMIN_URL" >&2
        exit 1
    fi
    sleep 1
done

bash APISIX/scripts/setup.sh
