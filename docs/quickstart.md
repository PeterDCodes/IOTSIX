# IOTSIX quickstart

You need Docker with Compose, Bash, Make, OpenSSL, `curl`, `jq`, and a PostgreSQL database reachable from Docker.

## 1. Make the IOT Auth Manager image available

**IOTSIX requires the `iot-auth-manager:latest` image locally.** IOT Auth Manager is a separate GitHub project maintained by PeterDCodes. Use its latest compatible stable release. If the release provides a container image, pull the release image and tag it locally as `iot-auth-manager:latest`. Otherwise, check out the release in the IOT Auth Manager repository and run this from that repository's root. [PeterDCodes/IOT-Auth-Manager](https://github.com/PeterDCodes/IOT-Auth-Manager) · [Releases](https://github.com/PeterDCodes/IOT-Auth-Manager/releases)

```sh
docker build -t iot-auth-manager:latest .
```

The local `:latest` tag is the name IOTSIX checks for, even when the image comes from a versioned release.

## 2. Configure IOTSIX and prepare PostgreSQL

From the **IOTSIX** root, create your local configuration on your first run.

```sh
cp .env-sample .env
```

- Set `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, and `PGPASSWORD` for your database. Use a host address reachable from Docker. For PostgreSQL on the Docker Desktop host, use `host.docker.internal`.
- Set your own `ADMIN_KEY` and `REGISTRATION_CODE`. Set `SERVICE_KEY` to match the issuer of the JWTs IOT Auth Manager issues for the demo API.
- Initialize the same database using the seeding instructions for your IOT Auth Manager release. If it's already initialized for that release, you can skip seeding. [IOT Auth Manager database seeding](https://github.com/PeterDCodes/IOT-Auth-Manager/blob/v1.0.1/docs/database-seeding.md)

## 3. Run IOTSIX

From the IOTSIX root, run:

```sh
make project
```

This generates any missing JWT and localhost TLS pairs, builds the demo API, starts Compose, and provisions APISIX. Look for `Setup completed successfully.` and use `docker compose ps` to check the containers. The local HTTPS gateway listens on `https://localhost:9443`.

See [Project setup scripts](scripts.md) for the startup order and [TLS in APISIX](tls.md) for trusting the local certificate.
