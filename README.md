# IOTSIX

IOTSIX is an Apache APISIX gateway stack for industrial IoT. It routes HTTPS requests to upstream APIs and MQTT connections to a broker, handles TLS, and verifies JWTs at the gateway.

Device registration, device authentication, credential management, and JWT issuance and distribution are handled by IOT Auth Manager, a separate PeterDCodes GitHub project that IOTSIX runs as a container. See that project for the authentication contract and device API. [PeterDCodes/IOT-Auth-Manager](https://github.com/PeterDCodes/IOT-Auth-Manager)

## Overview

- **HTTPS APIs.** APISIX verifies tokens on protected routes through its built-in `jwt-auth` plugin.
- **MQTT over TLS.** The custom `mqtt-auth-proxy` plugin verifies tokens before forwarding connections to the broker.
- **Gateway extensions.** APISIX plugins can add logging, monitoring, and other gateway capabilities.

<img width="2100" height="822" alt="image" src="https://github.com/user-attachments/assets/7f8a3fdc-2b71-4cb5-a56c-f8f78aa25441" />

## Directory structure

- `APISIX/` contains gateway configuration, provisioning scripts, the MQTT plugin, and the demo API.
- `clients/` contains example clients for HTTP and MQTT.
- `docs/` contains setup and deployment guides.

## Setup

Configure the root `.env` and prepare PostgreSQL for IOT Auth Manager, then run `make project` from the repository root. Docker Compose pulls the IOT Auth Manager image and starts it alongside APISIX. [IOTSIX quickstart](docs/quickstart.md)

## Documentation

- [IOTSIX quickstart](docs/quickstart.md) - Configure the environment and database, then run `make project`.
- [Docker project setup](docs/docker-project.md) - Compose services, port mappings, and PostgreSQL setup.
- [Project setup scripts](docs/scripts.md) - Startup order and each script’s role.
- [Deployment](docs/deployment.md) - single-site and multi-site IIoT deployment models, capabilities, and operational limits.
- [MQTT authentication through APISIX](docs/mqtt-authentication.md) - shared JWT authentication for HTTP APIs and MQTT, and private broker access.
- [TLS in APISIX](docs/tls.md) - HTTPS for IOT Auth Manager, MQTT over TLS, and certificate trust.
