# ADR-002: Docker-First Development Strategy

## Status
Accepted

## Date
2024-11-05

## Context
Development environments are inconsistent across team members and deployment environments. Local package installations lead to "works on my machine" problems. Claude Code frequently forgets to use Docker, causing environment mismatches.

## Decision
We enforce a strict Docker-first development strategy:

1. **NO local package installation** - Ever. No `npm install`, `pip install`, `gem install` etc.
2. **ALL development in containers** - Every operation runs in Docker
3. **Docker Compose for orchestration** - All services defined in docker-compose.yml
4. **Immediate correction on violation** - If Docker is forgotten, stop and fix immediately
5. **Multi-stage Dockerfiles** - Separate development, test, and production stages

### Enforcement Mechanisms
- System prompts explicitly state Docker-first
- Claude wrapper injects Docker rules
- ADR referenced in all documentation
- Violation triggers immediate ADR creation

## Consequences

### Positive
- Guaranteed environment consistency
- No dependency conflicts
- Exact development-production parity
- Simplified onboarding (just Docker needed)

### Negative
- Docker Desktop required (resource overhead)
- Slower initial setup
- Some tools harder to use in containers
- Learning curve for Docker

### Neutral
- All projects require docker-compose.yml
- Dockerfile mandatory for all services
- Container orchestration knowledge needed

## Examples

### Correct Approach
```bash
# Development
docker compose up -d
docker compose exec app npm test

# Adding dependencies
docker compose exec app npm install express
docker compose exec app pip install fastapi
```

### NEVER Do This
```bash
# WRONG - Local installation
npm install
python -m pip install
bundle install
```

## References
- Docker best practices: https://docs.docker.com/develop/dev-best-practices/
- ADR-001: Framework v3 Architecture