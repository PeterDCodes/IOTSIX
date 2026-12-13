# Project setup scripts

Run `make project` from the repository root. Before the first run, copy `.env-sample` to `.env` and configure it, make the `iot-auth-manager:latest` image available locally, and seed the external PostgreSQL database. The scripts require Bash, Docker with Compose, OpenSSL, `curl`, and `jq`. See the [Docker project guide](docker-project.md) for the stack and its prerequisites.

[`load-env.sh`](../APISIX/scripts/load-env.sh) is the shared helper sourced by `project.sh` and by each provisioning script. It finds and exports variables from the root `.env`. It resolves relative `PUB_KEY_PATH` values from the repository root and defaults to `keys/public.pem`.

## Startup order

1. [`APISIX/project.sh`](../APISIX/project.sh) runs the workflow. It loads the environment, checks for `ADMIN_KEY` and `SERVICE_KEY`, validates the Compose configuration, and checks that Docker is running and the IOT Auth Manager image is available.
2. [`keys/makeKeys.sh`](../keys/makeKeys.sh) generates the RSA private and public keys in `keys/` if both are missing. IOT Auth Manager signs JWTs with the private key. The HTTP consumer and MQTT proxy use the public key to verify them.
3. [`self-cert.sh`](../APISIX/scripts/self-cert.sh) generates a self-signed certificate for `localhost` if both TLS files are missing. It writes `server.crt` and `server.key` to `APISIX/tls/`.
4. `project.sh` checks that the configured public key is readable and nonempty, builds `example-api:latest`, and starts the stack with `docker compose up -d`.
5. `project.sh` polls the APISIX Admin API's `/routes` endpoint using `ADMIN_KEY`, with a roughly 60-second deadline. Once the request succeeds, it hands off to [`setup.sh`](../APISIX/scripts/setup.sh).

## Gateway provisioning order

`setup.sh` runs the following scripts in sequence and stops when one fails. The scripts write configuration through the APISIX Admin API at `APISIX_ADMIN_URL`, which defaults to `http://127.0.0.1:9180/apisix/admin`.

| Order | Script | What it configures |
| --- | --- | --- |
| 1 | [`setup-auth-manager.sh`](../APISIX/scripts/setup-auth-manager.sh) | Creates the upstream for `iot-auth-manager:3000`, a service with the `jwt-auth` plugin, and the HTTPS `/auth/*` route. The route strips the `/auth` prefix before forwarding. |
| 2 | [`setup-consumer.sh`](../APISIX/scripts/setup-consumer.sh) | Configures the `iot-device-consumer` APISIX consumer for RS256 JWT verification using `SERVICE_KEY` and the configured public key. |
| 3 | [`setup-demo-routes.sh`](../APISIX/scripts/setup-demo-routes.sh) | Creates the demo upstream and the JWT-protected `/example` route. The route uses the service from step 1 and forwards to `example-api:3000/`. |
| 4 | [`mqtt-service.sh`](../APISIX/scripts/mqtt-service.sh) | Creates the stream route on port `9100` with the `mqtt-auth-proxy` plugin and the configured public key. The upstream defaults to Mosquitto on port `1883`. |
| 5 | [`setup-tls.sh`](../APISIX/scripts/setup-tls.sh) | Registers the TLS certificate and key as the `server-tls` resource for `TLS_SNI`, which defaults to `localhost`. |

## Reruns and targeted commands

`make project` reuses readable, nonempty key and certificate pairs. If a pair is incomplete, setup stops before starting Compose. If provisioning fails partway through, fix the reported error and rerun `make project`. Provisioning writes to the same named resources on each run, and resources written before the failure stay in place.

- Run `bash APISIX/scripts/setup.sh` to provision a running gateway using the existing certificate and keys.
- Run `make apisix-setup` to regenerate the localhost TLS pair and then provision a running gateway.
- Run `make keys` to generate the JWT pair directly. This overwrites the existing key files.
