# ADR-001: VIBES Framework v3 Architecture

## Status
Accepted

## Date
2024-11-05

## Context
The VIBES Framework needed restructuring to address:
- No structured decision documentation
- Claude Code context loss (especially Docker requirements)
- Destructive framework updates
- No session management for long development cycles
- Unclear process from requirements to deployment

## Decision
Implement v3 architecture with:
1. ADR System (framework + project level)
2. Context Management System with claude-vibes wrapper
3. Safe Update Mechanism with backups
4. Session Management for continuity
5. Docker-First Approach (mandatory)

## Consequences
### Positive
- Consistent Claude context
- Traceable decisions
- Safe updates
- Better continuity

### Negative
- More complex setup
- Learning curve

### Neutral
- More structure to maintain

## References
- Docker best practices
- ADR methodology: https://adr.github.io/
