# IOTSIX quickstart

You need Docker with Compose, Bash, Make, OpenSSL, `curl`, `jq`, and a PostgreSQL database reachable from Docker.

IOTSIX requires IOT Auth Manager, a separate project maintained by PeterDCodes. Docker Compose pulls the configured image, `ghcr.io/peterdcodes/iot-auth-manager:latest`, during startup. [PeterDCodes/IOT-Auth-Manager](https://github.com/PeterDCodes/IOT-Auth-Manager)

## 1. Configure IOTSIX and prepare PostgreSQL

From the **IOTSIX** root, create your local configuration on your first run.

```sh
cp .env-sample .env
```

- Set `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, and `PGPASSWORD` for your database. Use a host address reachable from Docker. For PostgreSQL on the Docker Desktop host, use `host.docker.internal`.
- Set your own `ADMIN_KEY` and `REGISTRATION_CODE`. Set `SERVICE_KEY` to match the issuer of the JWTs IOT Auth Manager issues for the demo API.
- Initialize the same database using the seeding instructions for your IOT Auth Manager release. If it's already initialized for that release, you can skip seeding. [IOT Auth Manager database seeding](https://github.com/PeterDCodes/IOT-Auth-Manager/blob/v1.0.1/docs/database-seeding.md)

## 2. Run IOTSIX

From the IOTSIX root, run:

```sh
make project
```

This generates any missing JWT and localhost TLS pairs, then uses Compose to pull service images, build the demo API, and start the stack. It provisions APISIX once the Admin API is ready. Look for `Setup completed successfully.` and use `docker compose ps` to check the containers. The local HTTPS gateway listens on `https://localhost:9443`.

See [Project setup scripts](scripts.md) for the startup order and [TLS in APISIX](tls.md) for trusting the local certificate.
