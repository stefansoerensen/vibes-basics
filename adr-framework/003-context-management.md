# ADR-003: Claude Context Management System

## Status
Accepted

## Date
2024-11-05

## Context
Claude Code frequently loses context, especially forgetting Docker requirements and project-specific rules.

## Decision
Implement context management via:
- `.claude/` directory with persistent context
- `claude-vibes` wrapper script
- Sticky rules (never forgotten)
- Phase-aware prompts

## Consequences
### Positive
- Claude maintains full context
- No more Docker violations
- Phase-appropriate responses

### Negative
- Wrapper script required
- More configuration files

## References
- ADR-001: Framework v3 Architecture
- ADR-002: Docker-First Strategy
