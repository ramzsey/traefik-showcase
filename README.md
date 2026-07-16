# Traefik Showcase

Basic Traefik reverse proxy showcase routing traffic to microservices. TLS is enabled.

## Prerequisites

1. Generate TLS certificates:

```bash
./generate-certs.sh
```

This creates a local CA plus edge (`*.localhost`) and backend (`service1`/`service2`/`service3`) certificates under `certs/`.

2. Start:

```bash
docker compose up -d
```
## Access the microservices

| URL | Target |
| --- | --- |
| https://service1.localhost:1011/ | Service 1 |
| https://service2.localhost:1011/ | Service 2 |
| https://service3.localhost:1011/ | Service 3 |

### Inter-service calls (for demonstration purposes only)

| From | URL | Proxies to |
| ---- | --- | ---------- |
| service1 | https://service1.localhost:1011/service2/ | service2 |
| service1 | https://service1.localhost:1011/service3/ | service3 |
| service2 | https://service2.localhost:1011/service1/ | service1 |
| service2 | https://service2.localhost:1011/service3/ | service3 |
| service3 | https://service3.localhost:1011/service1/ | service1 |
| service3 | https://service3.localhost:1011/service2/ | service2 |

## Access Traefik dashboard

| URL | Notes |
| --- | ----- |
| https://traefik.localhost:1011/dashboard/ | Via Traefik routing (HTTPS) |


## Access logs

Every request through Traefik is written as JSON to `logs/access.log` (client IP, host, path, status, headers, router, service, TLS version, etc.).

```bash
tail -f logs/access.log | jq .
tail -f logs/access.log | jq '{ip:.ClientHost, host:.RequestHost, path:.RequestPath, status:.DownstreamStatus}'
``` 

## Stop

```bash
docker compose down
```
