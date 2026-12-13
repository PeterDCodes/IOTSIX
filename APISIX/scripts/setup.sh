#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

run_setup() {
    local name=$1
    local script=$2

    printf '\nSetting up %s...\n' "$name"
    bash "$script_dir/$script"
}

run_setup "auth manager" "setup-auth-manager.sh"
run_setup "consumer" "setup-consumer.sh"
run_setup "example" "setup-demo-routes.sh"
run_setup "MQTT service" "mqtt-service.sh"
run_setup "TLS" "setup-tls.sh"

printf '\nSetup completed successfully.\n'
