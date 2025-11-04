# Docker Templates

## Verfügbare Templates

### Next.js
- Multi-stage Build (dev/prod)
- Optimierte Node Alpine Images
- Hot-Reload in Development
- Non-root User in Production

### FastAPI
- Python 3.11 Slim Base
- PostgreSQL Integration
- Uvicorn mit Auto-Reload
- Production-Ready mit Gunicorn

### Full-Stack
- Frontend (Next.js) + Backend (FastAPI)
- PostgreSQL + Redis
- Nginx Reverse Proxy
- Docker Compose Orchestrierung

## Usage

```bash
# Neues Projekt mit Docker Template
../scripts/setup-project.sh my-app nextjs

# Development
docker compose up -d

# Production Build
docker build --target prod -t my-app:latest .
```

## Best Practices

1. **Multi-stage Builds** - Immer verwenden
2. **Alpine Images** - Wo möglich für kleinere Größe
3. **.dockerignore** - Build Context minimal halten
4. **Health Checks** - In jedem Service
5. **Non-root User** - In Production obligatorisch

## Security

- Keine Secrets in Images
- Docker Scout für Vulnerability Scanning
- Read-only Filesystem wo möglich
- Network Policies definieren
