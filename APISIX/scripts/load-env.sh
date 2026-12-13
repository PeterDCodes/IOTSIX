# Shared configuration for APISIX provisioning.
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
env_file="$repo_root/.env"

if [[ ! -r "$env_file" ]]; then
    printf 'Cannot read environment file: %s\n' "$env_file" >&2
    exit 1
fi

set -a
source "$env_file"
set +a

: "${PUB_KEY_PATH:=keys/public.pem}"
if [[ "$PUB_KEY_PATH" != /* ]]; then
    PUB_KEY_PATH="$repo_root/$PUB_KEY_PATH"
fi
