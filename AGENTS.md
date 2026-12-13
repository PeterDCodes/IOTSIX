# Repository Guidelines

## Project Structure

- `APISIX/` contains the Docker Compose stack, gateway configuration, Bash provisioning scripts, and the custom `mqtt-auth-proxy.lua` stream plugin.
- `APISIX/example/` contains the Express demo upstream and its Dockerfile. The Compose stack consumes IOT Auth Manager as a separate container image.
- `clients/` contains a JavaScript device client, Paho MQTT examples, and a Node-RED example flow. `docs/` contains deployment and configuration guides and architecture PDFs. `keys/makeKeys.sh` generates JWT signing keys.

## Build and Run Locally

Run the following commands from the repository root.

- `cp .env-sample .env` creates the local configuration. Set credentials and point it at a seeded external PostgreSQL database.
- `docker build -t example-api:latest APISIX/example` builds the Express upstream. Make `iot-auth-manager:latest` available locally. On a fresh setup, run `make keys` to create the JWT key pair in `keys/`.
- `docker compose config --quiet` validates Compose configuration. `docker compose up -d` starts the stack.
- `bash APISIX/scripts/self-cert.sh` creates a localhost TLS certificate in `APISIX/tls/`. Once the gateway is ready, run `bash APISIX/scripts/setup.sh` to provision routes, the consumer, and TLS. Provisioning uses `curl` and `jq`.

## Coding Style

Follow the indentation in neighboring code. Use two spaces in YAML and Express handlers, and four spaces in Lua and Python blocks. Use `snake_case` in Lua and Python and kebab-case for Bash script names. Keep JavaScript examples in ES module syntax. Keep local environment files, private keys, and device credentials out of commits.

## Testing

Use manual smoke tests. The Express package's `npm test` script is a placeholder. No automated suite, coverage threshold, or test naming convention is configured. After gateway changes, check device registration and token refresh, make an authenticated HTTPS request, and run `clients/mqtt/mqtt-tls.py` with a valid JWT and the local gateway settings to confirm publishing. Verify that invalid credentials are rejected on affected routes.

## Commits and Pull Requests

Recent commits use short, plain-language subjects such as “Fix spelling errors in README.md”. Describe the behavior changed, include verification steps and results, and link the related issue when applicable.
