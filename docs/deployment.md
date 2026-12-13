# Deploying IOTSIX

IOTSIX uses Apache APISIX as the device-facing gateway for HTTPS APIs and MQTT over TLS. APISIX forwards authentication requests to IOT Auth Manager and verifies JWTs on protected routes. IOT Auth Manager runs as a separate service and owns device credentials and token issuance. [IOT Auth Manager project](https://github.com/PeterDCodes/IOT-Auth-Manager)

## Single-site deployment

Place APISIX between the device network and the upstream services. Use the [quickstart](quickstart.md) to configure the root `.env`, prepare PostgreSQL, and start the Compose stack with `make project`.

```mermaid
flowchart LR
    D[IIoT devices] -->|HTTPS and MQTT over TLS| G[APISIX gateway]
    G -->|Auth route forwarding| A[IOT Auth Manager]
    G -->|Valid JWT required| S[Protected APIs and MQTT broker]
    A --> DB[(PostgreSQL)]
    A -. Signing public key .-> G
```

The HTTPS `/auth/*` route forwards requests to IOT Auth Manager. APISIX applies JWT verification to the protected demo API and MQTT stream route. The included Compose stack publishes HTTPS on port `9443` and binds MQTT over TLS on port `9100` to localhost. For remote devices, bind the MQTT listener to an appropriate device-facing interface and restrict which networks can reach it. [Docker project](docker-project.md) · [MQTT authentication](mqtt-authentication.md)

## Multi-site deployment

### Central authentication service

Run a gateway at each site and route authentication requests to a central IOT Auth Manager. Configure each gateway to trust the central issuer's public key. Registration and token refresh depend on connectivity to the central site. During a WAN outage, a device with a valid token can still use reachable site-local upstreams while that token remains valid.

```mermaid
flowchart TB
    D1[Site A devices] --> G1[Site A gateway] --> S1[Site A upstreams]
    D2[Site B devices] --> G2[Site B gateway] --> S2[Site B upstreams]
    G1 -->|Auth requests| A[Central IOT Auth Manager]
    G2 -->|Auth requests| A
    A -. Signing public key .-> G1
    A -. Signing public key .-> G2
```

### Authentication service at each site

Route each site's auth requests to its own IOT Auth Manager when devices need to obtain tokens during a WAN outage. Configure each gateway with its site's issuer and verification key. If devices need to use tokens across sites, explicitly configure trust for the issuing site's public key and confirm that each destination verifier accepts those tokens. The included provisioning scripts configure a single JWT consumer credential and one MQTT verification key per gateway.

## Production controls

- Expose only the required device-facing TLS listeners and routes. Keep the Admin API, etcd, PostgreSQL, and direct upstream ports on private networks. [TLS in APISIX](tls.md)
- Configure verification with the issuer's public key. Set `SERVICE_KEY` to match the token issuer used by the HTTP JWT consumer and use `PUB_KEY_PATH` for the corresponding public key. Keep the signing private key with IOT Auth Manager.
- Coordinate public-key updates across gateways when changing signing keys. Verify protected routes with a token issued under the new configuration.
- Monitor gateway authentication failures, upstream availability, certificate expiration, and clock synchronization. The included Compose stack runs one APISIX instance and one etcd instance. Plan gateway and configuration-store availability for the site.
