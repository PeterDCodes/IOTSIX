#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/load-env.sh"

# Validate required variables
: "${ADMIN_KEY:?ERROR: ADMIN_KEY is not set}"
: "${APISIX_ADMIN_URL:=http://127.0.0.1:9180/apisix/admin}"

echo "Configuration loaded successfully."


# -------------------------------------------------------
# Create APISIX upstream
# -------------------------------------------------------
echo "Creating APISIX upstream: iot-auth-manager"

PAYLOAD=$(cat <<EOF
{
  "name": "iot-auth-manager",
  "type": "roundrobin",
  "nodes": {
    "iot-auth-manager:3000": 1
  }
}
EOF
)

if curl --fail-with-body \
    --silent \
    --show-error \
    -X PUT \
    "${APISIX_ADMIN_URL%/}/upstreams/iot-auth-manager" \
    -H "X-API-KEY: ${ADMIN_KEY}" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD"
then
    echo
    echo "APISIX upstream created successfully."
else
    echo
    echo "ERROR: Failed to create APISIX upstream."
    exit 1
fi


# -------------------------------------------------------
# Create APISIX service
# -------------------------------------------------------
echo "Creating APISIX service: iot-auth-manager"

PAYLOAD=$(cat <<EOF
{
  "name": "iot-auth-manager",
  "upstream_id": "iot-auth-manager",
  "plugins": {
    "jwt-auth": {}
  }
}
EOF
)

if curl --fail-with-body \
    --silent \
    --show-error \
    -X PUT \
    "${APISIX_ADMIN_URL%/}/services/iot-auth-manager" \
    -H "X-API-KEY: ${ADMIN_KEY}" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD"
then
    echo
    echo "APISIX service created successfully."
else
    echo
    echo "ERROR: Failed to create APISIX service."
    exit 1
fi


# -------------------------------------------------------
# Create APISIX route
# -------------------------------------------------------
echo "Creating APISIX route: iot-auth-manager"

PAYLOAD=$(cat <<EOF
{
  "name": "iot-auth-manager",
  "upstream_id": "iot-auth-manager",
  "uri": "/auth/*",
  "vars": [
        ["scheme", "==", "https"]
  ],
  "plugins": {
    "proxy-rewrite": {
      "regex_uri": ["^/auth/(.*)$", "/\$1"]
    }
  }
}
EOF
)

if curl --fail-with-body \
    --silent \
    --show-error \
    -X PUT \
    "${APISIX_ADMIN_URL%/}/routes/iot-auth-manager" \
    -H "X-API-KEY: ${ADMIN_KEY}" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD"
then
    echo
    echo "APISIX route created successfully."
else
    echo
    echo "ERROR: Failed to create APISIX route."
    exit 1
fi
