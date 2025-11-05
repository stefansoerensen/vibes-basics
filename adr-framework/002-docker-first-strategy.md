# ADR-002: Docker-First Development Strategy

## Status
Accepted

## Date
2024-11-05

## Context
Inconsistent development environments cause "works on my machine" problems.

## Decision
Enforce strict Docker-first development:
- NO local package installation
- ALL development in containers
- Docker Compose for orchestration
- Immediate correction on violations

## Consequences
### Positive
- Environment consistency
- Development-production parity

### Negative
- Docker overhead
- Learning curve

## References
- ADR-001: Framework v3 Architecture
