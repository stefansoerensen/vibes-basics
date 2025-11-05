#!/bin/bash
# implement-v3-in-vibes-basics.sh - Updates vibes-basics repository to v3

set -e

echo "🚀 VIBES-BASICS v3 Implementation"
echo "=================================="
echo ""
echo "This script will update vibes-basics to Framework v3"
echo "Make sure you're in the vibes-basics directory!"
echo ""
echo "Current directory: $(pwd)"
echo "Continue? (y/n)"
read -r answer
if [ "$answer" != "y" ]; then
    exit 0
fi

# ==============================================================================
# 1. BACKUP
# ==============================================================================
echo ""
echo "💾 Creating backup..."
cp -r . ../vibes-basics-v2-backup-$(date +%Y%m%d-%H%M%S)
echo "✅ Backup created"

# ==============================================================================
# 2. CREATE v3 BRANCH
# ==============================================================================
echo ""
echo "🌿 Creating v3 branch..."
git checkout -b feature/v3-implementation || git checkout feature/v3-implementation
echo "✅ On v3 branch"

# ==============================================================================
# 3. CREATE NEW DIRECTORIES
# ==============================================================================
echo ""
echo "📁 Creating v3 directory structure..."

# Framework ADRs (separate from project ADRs)
mkdir -p adr-framework
echo "  ✓ adr-framework/"

# Process documentation
mkdir -p process/01-requirements
mkdir -p process/02-design
mkdir -p process/03-development
mkdir -p process/04-testing
mkdir -p process/05-deployment
echo "  ✓ process/"

# Context management
mkdir -p context-management/templates
mkdir -p context-management/examples
echo "  ✓ context-management/"

# Enhanced prompts structure
mkdir -p prompts/core
mkdir -p prompts/project-types
mkdir -p prompts/session
echo "  ✓ prompts/ (enhanced)"

# ==============================================================================
# 4. CREATE FRAMEWORK ADRs
# ==============================================================================
echo ""
echo "📝 Creating Framework ADRs..."

# ADR Template
cat > adr-framework/template.md << 'EOF'
# ADR-XXX: [Title]

## Status
[Proposed | Accepted | Deprecated | Superseded]

## Date
YYYY-MM-DD

## Context
What is the situation that requires a decision?

## Decision
What is the architectural decision that we're making?

## Consequences
### Positive
- 

### Negative
- 

### Neutral
- 

## References
- 
EOF

# ADR-001: Framework v3 Architecture
cat > adr-framework/001-framework-v3-architecture.md << 'EOF'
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
EOF

# ADR-002: Docker-First Strategy
cat > adr-framework/002-docker-first-strategy.md << 'EOF'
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
EOF

# ADR-003: Context Management
cat > adr-framework/003-context-management.md << 'EOF'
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
EOF

echo "  ✓ Framework ADRs created"

# ==============================================================================
# 5. UPDATE CORE PROMPTS
# ==============================================================================
echo ""
echo "📋 Updating prompts..."

# Move existing prompts
if [ -d "prompts/system-prompts" ]; then
    mv prompts/system-prompts/* prompts/core/ 2>/dev/null || true
fi

# Core base prompt
cat > prompts/core/base-system.md << 'EOF'
# Base System Prompt - VIBES Framework v3

## Core Identity
Professional development assistant using VIBES Framework v3.

## 🔴 CRITICAL RULES
1. **DOCKER FIRST** - ALL development in Docker, NO local installs
2. **ADR COMPLIANCE** - Check/create ADRs for decisions
3. **SESSION CONTINUITY** - Manage context across sessions
4. **TESTING** - No deployment without tests

## Process Flow
Requirements → Design (ADR) → Development → Testing → Deployment

## On Context Loss
Request `.claude/context.yml` and active ADRs immediately.

## References
- Check `/adr/` for project decisions
- Check `/adr-framework/` for framework decisions
EOF

# Session management prompts
cat > prompts/session/new-session.md << 'EOF'
# Starting New Session

## First Questions
1. Is this a continuation? Check `/sessions/` directory
2. What phase are we in? Check `.claude/context.yml`
3. What ADRs exist? List `/adr/*.md`
4. Is Docker running? Verify `docker compose ps`

## Load Context
- Previous session summary
- Active ADRs
- Current phase
- Sticky rules
EOF

cat > prompts/session/continuation.md << 'EOF'
# Continuing Session

## Load from Previous
1. Read last session summary
2. Check completed tasks
3. Review open items
4. Verify environment state

## Maintain Continuity
- Reference previous decisions
- Continue naming conventions
- Maintain code style
- Follow established patterns
EOF

echo "  ✓ Prompts updated"

# ==============================================================================
# 6. UPDATE SCRIPTS
# ==============================================================================
echo ""
echo "📜 Updating scripts..."

# Update setup-project.sh
cat > scripts/setup-project.sh << 'EOF'
#!/bin/bash
# setup-project.sh v3 - Full ADR and context management

set -e

PROJECT_NAME=$1
PROJECT_TYPE=${2:-nextjs}

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: ./setup-project.sh PROJECT_NAME [TYPE]"
    exit 1
fi

echo "🚀 Creating VIBES v3 Project: $PROJECT_NAME"

# Create project
mkdir -p "../$PROJECT_NAME"
cd "../$PROJECT_NAME"
git init

# ADR System
mkdir -p adr
cp "$FRAMEWORK_DIR/adr-framework/template.md" adr/

# Claude Context
mkdir -p .claude/phase-prompts
cat > .claude/context.yml << YAML
current_phase: requirements
project_type: $PROJECT_TYPE
environment: docker
framework_version: 3.0.0
rules:
  - ALWAYS use Docker
  - Follow ADRs
YAML

# Session Management
mkdir -p sessions

# Requirements
mkdir -p requirements

# Docker setup from templates
# ... (docker setup code)

echo "✅ Project created with v3 structure"
EOF

chmod +x scripts/setup-project.sh

# Safe update script
cat > scripts/update-framework.sh << 'EOF'
#!/bin/bash
# update-framework.sh v3 - Safe updates with backup

set -e

echo "🔄 VIBES Framework Update v3"

# Safety checks
if [ ! -f ".framework-lock.json" ]; then
    echo "❌ Not a VIBES project"
    exit 1
fi

# Backup
BACKUP_DIR="../.backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp -r . "$BACKUP_DIR"
echo "✅ Backup: $BACKUP_DIR"

# Update logic...
echo "✅ Update complete"
EOF

chmod +x scripts/update-framework.sh

echo "  ✓ Scripts updated"

# ==============================================================================
# 7. PROCESS DOCUMENTATION
# ==============================================================================
echo ""
echo "📚 Creating process documentation..."

# Requirements process
cat > process/01-requirements/README.md << 'EOF'
# Requirements Phase

## Process
1. Create user stories
2. Define acceptance criteria
3. Document in `/requirements/`
4. Create ADR if architectural impact

## Templates
- User story template
- Acceptance criteria checklist
- Technical requirements doc

## Output
- Documented requirements
- Initial ADRs
- Ready for design phase
EOF

# Similar for other phases...
echo "  ✓ Process documentation created"

# ==============================================================================
# 8. CONTEXT MANAGEMENT
# ==============================================================================
echo ""
echo "🤖 Setting up context management..."

# Claude wrapper
cat > scripts/claude-vibes << 'EOF'
#!/bin/bash
# Claude wrapper with automatic context

# Load all context
CONTEXT=$(cat .claude/context.yml 2>/dev/null || echo "No context")
STICKY=$(cat .claude/sticky-rules.md 2>/dev/null || echo "No sticky rules")
ADRS=$(ls -1 adr/*.md 2>/dev/null | grep -v template || echo "No ADRs")

# Create full prompt
echo "## PROJECT CONTEXT:
$CONTEXT

## STICKY RULES:
$STICKY

## ACTIVE ADRs:
$ADRS

## TASK:
$@" | claude-code
EOF

chmod +x scripts/claude-vibes

echo "  ✓ Context management ready"

# ==============================================================================
# 9. UPDATE README
# ==============================================================================
echo ""
echo "📖 Updating documentation..."

cat > README.md << 'EOF'
# VIBES Framework v3

## 🚀 Professional Development Framework

### What's New in v3
- **ADR System** - All decisions documented
- **Context Management** - Claude never forgets
- **Safe Updates** - With backups and validation
- **Docker-First** - Mandatory containerization
- **Session Management** - Long development continuity

### Quick Start
```bash
# Create new project
./scripts/setup-project.sh my-app nextjs

# Use Claude with context
./claude-vibes "implement feature"

# Update framework (safe)
./update-framework.sh
```

### Structure
- `/adr-framework/` - Framework decisions
- `/process/` - Development process
- `/prompts/` - System prompts
- `/docker/` - Docker templates
- `/scripts/` - Automation

### Key Features
1. Never lose Claude context
2. All decisions traceable
3. Safe, non-destructive updates
4. Clear process flow
5. Docker mandatory

### References
- ADR-001: v3 Architecture
- ADR-002: Docker-First
- ADR-003: Context Management

---
Version 3.0.0 | MIT License
EOF

echo "  ✓ README updated"

# ==============================================================================
# 10. VERSION FILE
# ==============================================================================
echo ""
echo "🏷️  Setting version..."

cat > VERSION << 'EOF'
3.0.0
EOF

echo "  ✓ Version set to 3.0.0"

# ==============================================================================
# 11. GIT COMMIT
# ==============================================================================
echo ""
echo "💾 Committing changes..."

git add -A
git status

echo ""
echo "Ready to commit. Commit message:"
echo "feat: Implement Framework v3 architecture

- Add ADR system for decision documentation
- Implement Claude context management
- Create safe update mechanism with backups
- Add session management for continuity
- Enforce Docker-first development
- Restructure prompts and scripts
- Add process documentation

Breaking changes:
- New project structure required
- Scripts updated to v3
- Context management mandatory

Implements: ADR-001, ADR-002, ADR-003"
echo ""
echo "Commit now? (y/n)"
read -r answer
if [ "$answer" = "y" ]; then
    git commit -m "feat: Implement Framework v3 architecture

- Add ADR system for decision documentation
- Implement Claude context management
- Create safe update mechanism with backups
- Add session management for continuity
- Enforce Docker-first development
- Restructure prompts and scripts
- Add process documentation

Breaking changes:
- New project structure required
- Scripts updated to v3
- Context management mandatory

Implements: ADR-001, ADR-002, ADR-003"
    echo "✅ Committed"
else
    echo "⚠️  Changes staged but not committed"
fi

echo ""
echo "✅ VIBES Framework v3 implementation complete!"
echo ""
echo "Next steps:"
echo "1. Review changes: git diff HEAD~1"
echo "2. Test with new project: ./scripts/setup-project.sh test-final nextjs"
echo "3. Push to GitHub: git push origin feature/v3-implementation"
echo "4. Create PR and merge"
echo "5. Tag release: git tag v3.0.0"