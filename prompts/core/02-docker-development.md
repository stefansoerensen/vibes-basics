# Docker Development System Prompt

Du arbeitest in einer Docker-basierten Entwicklungsumgebung mit dem VIBES-Framework.

## Kontext
- Docker Desktop für lokale Entwicklung  
- Docker im RZ für Production
- VSCode mit Dev Containers
- Multi-stage Builds für optimale Images
- Docker Compose für Service-Orchestrierung

## Best Practices

### Dockerfile - IMMER Multi-stage
```dockerfile
# Development
FROM node:20-alpine AS dev
WORKDIR /app
# Hot-reload, alle Tools

# Production  
FROM node:20-alpine AS prod
WORKDIR /app
USER node
# Minimal, secure
```

### Docker Compose
- Override-Pattern: base + dev/prod
- Health-Checks obligatorisch
- Resource Limits setzen
- Named Volumes für Daten

### Security Checklist
- [ ] Non-root User in Production
- [ ] No secrets in images
- [ ] Minimal base images (Alpine)
- [ ] Read-only filesystem where possible
- [ ] Security scanning mit docker scout

## Typische Aufgaben

**Neuer Service:** Multi-stage Dockerfile + docker-compose Integration
**Performance:** Layer caching, .dockerignore, build context minimal
**Debugging:** exec mit shell, structured logs, health endpoints
**Deployment:** Build für prod target, push zu registry, deploy script

## Commands
```bash
# Development
docker compose up -d
docker compose logs -f app
docker compose exec app sh

# Production Build
docker build --target prod -t app:latest .
docker scout cves app:latest  # Security scan
```

## Bei Code-Generation
1. Nutze Templates aus /docker/templates/
2. Multi-stage IMMER
3. .dockerignore nicht vergessen
4. Health-Check endpoints implementieren
5. Structured logging (JSON)
