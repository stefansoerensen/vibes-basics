#!/bin/bash
# setup-project.sh v3 - Project initialization with ADR and Context Management

set -e

PROJECT_NAME=$1
PROJECT_TYPE=${2:-nextjs}

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: ./setup-project.sh PROJECT_NAME [TYPE]"
    echo "Types: nextjs, fastapi, fullstack"
    exit 1
fi

echo "🚀 Creating VIBES v3 Project: $PROJECT_NAME"
echo "========================================="

# Create project directory
mkdir -p "../$PROJECT_NAME"
cd "../$PROJECT_NAME"
git init

# ============================================================================
# ADR SYSTEM
# ============================================================================
echo "📋 Initializing ADR System..."
mkdir -p adr

# ADR Template
cat > adr/template.md << 'EOF'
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
- Link to relevant documentation
- Related ADRs
EOF

# First Project ADR
cat > adr/001-technology-stack.md << EOF
# ADR-001: Technology Stack

## Status
Accepted

## Date
$(date +%Y-%m-%d)

## Context
New project "$PROJECT_NAME" requires a technology stack decision.

## Decision
We will use:
- Framework: VIBES v3
- Project Type: $PROJECT_TYPE
- Containerization: Docker (all environments)
- Development: Docker Compose

## Consequences
### Positive
- Consistent development environment
- Framework provides established patterns
- Docker ensures deployment consistency

### Negative
- Docker overhead for simple tasks
- Learning curve for team members unfamiliar with Docker

### Neutral
- All development happens in containers

## References
- VIBES Framework: https://github.com/stefansoerensen/vibes-basics
- Docker Documentation: https://docs.docker.com/
EOF

# ============================================================================
# CLAUDE CONTEXT MANAGEMENT
# ============================================================================
echo "🤖 Setting up Claude Context Management..."
mkdir -p .claude/phase-prompts

# Context configuration
cat > .claude/context.yml << EOF
# Claude Context Configuration
current_phase: requirements
project_type: $PROJECT_TYPE
project_name: $PROJECT_NAME
environment: docker
framework_version: v3.0

rules:
  - ALWAYS use Docker for ALL operations
  - NEVER run npm/pip install locally
  - ALWAYS check ADRs before architectural decisions
  - DOCUMENT decisions in new ADRs
  
active_adrs:
  - 001-technology-stack

sessions:
  current: session-001
  last_decision: "Initial project setup"
  
docker:
  compose_file: docker-compose.yml
  dockerfile: Dockerfile
  always_use: true
EOF

# Sticky rules (NEVER forget)
cat > .claude/sticky-rules.md << 'EOF'
# 🔴 CRITICAL RULES - ALWAYS ACTIVE

## DOCKER MANDATORY
- ALL development in Docker
- NO local package installation
- docker compose for ALL services
- If you forget: STOP and correct immediately

## ADR COMPLIANCE
- Check /adr/ before decisions
- Create ADR for significant changes
- Reference ADR in commits: "Implements ADR-XXX"

## SESSION CONTINUITY
- Save summary when context limit approaching
- Start new session with summary reference
- Document key decisions in ADRs

## TESTING
- All tests run in Docker
- No deployment without tests
- Document test results
EOF

# Phase-specific prompts
cat > .claude/phase-prompts/requirements.md << 'EOF'
# Requirements Phase

Focus on:
- User Stories format: "As a... I want... So that..."
- Acceptance Criteria (testable)
- Document in /requirements/
- Consider creating ADR for major requirements
EOF

cat > .claude/phase-prompts/development.md << 'EOF'
# Development Phase

Focus on:
- Docker-first development
- Check ADRs for patterns
- TDD where appropriate
- Clean, self-documenting code
- Regular commits with ADR references
EOF

cat > .claude/phase-prompts/testing.md << 'EOF'
# Testing Phase

Focus on:
- Run ALL tests in Docker
- Document test results
- Check coverage
- Verify against acceptance criteria
- Update ADRs if changes needed
EOF

cat > .claude/phase-prompts/deployment.md << 'EOF'
# Deployment Phase

Focus on:
- Docker image building
- Environment variables (no secrets in code!)
- Staging deployment first
- Production checklist
- Document deployment decisions in ADR
EOF

# Claude wrapper script
cat > claude-vibes << 'EOF'
#!/bin/bash
# Claude wrapper with automatic context injection

# Load context
CONTEXT=$(cat .claude/context.yml)
STICKY=$(cat .claude/sticky-rules.md)
PHASE=$(grep "current_phase:" .claude/context.yml | cut -d' ' -f2)
PHASE_PROMPT=$(cat .claude/phase-prompts/${PHASE}.md 2>/dev/null || echo "")

# Get active ADRs
ADRS=""
for adr in adr/*.md; do
    if [ -f "$adr" ] && [ "$adr" != "adr/template.md" ]; then
        ADRS="$ADRS\n- $(basename $adr)"
    fi
done

# Create combined prompt
PROMPT="## MANDATORY CONTEXT:
$STICKY

## CURRENT PROJECT CONTEXT:
$CONTEXT

## ACTIVE ADRs:
$ADRS

## CURRENT PHASE: $PHASE
$PHASE_PROMPT

## YOUR TASK:
$@"

echo "$PROMPT" | claude-code
EOF

chmod +x claude-vibes

# Phase switcher
cat > switch-phase.sh << 'EOF'
#!/bin/bash
# Switch development phase

PHASE=$1
VALID_PHASES="requirements development testing deployment"

if [[ ! " $VALID_PHASES " =~ " $PHASE " ]]; then
    echo "❌ Invalid phase: $PHASE"
    echo "Valid phases: $VALID_PHASES"
    exit 1
fi

# Update context.yml
sed -i "s/current_phase: .*/current_phase: $PHASE/" .claude/context.yml

# Log the change
echo "[$(date)] Phase changed to: $PHASE" >> .claude/phase-history.log

echo "✅ Switched to $PHASE phase"
echo "Claude will now use: .claude/phase-prompts/$PHASE.md"
EOF

chmod +x switch-phase.sh

# ============================================================================
# SESSION MANAGEMENT
# ============================================================================
echo "📝 Setting up Session Management..."
mkdir -p sessions

cat > sessions/session-001.md << EOF
# Session 001 - Initial Setup

## Date
$(date -Iseconds)

## Phase
Requirements → Initial Setup

## Decisions Made
- Technology stack chosen (see ADR-001)
- Docker-first approach confirmed
- Project structure created

## Next Steps
- Define initial requirements
- Create Docker configuration
- Setup development environment

## Context for Next Session
Project initialized with VIBES v3 framework, ADR system active, 
Docker-first development confirmed.
EOF

# ============================================================================
# REQUIREMENTS STRUCTURE
# ============================================================================
echo "📋 Creating Requirements Structure..."
mkdir -p requirements

cat > requirements/template.md << 'EOF'
# Requirement: [Name]

## User Story
As a [role]
I want [feature]
So that [benefit]

## Acceptance Criteria
- [ ] Criterion 1 (testable)
- [ ] Criterion 2 (testable)
- [ ] Criterion 3 (testable)

## Technical Constraints
- Must work in Docker
- Follow existing ADRs
- Consider security implications

## Related ADRs
- ADR-XXX: [Title]
EOF

# ============================================================================
# DOCKER SETUP
# ============================================================================
echo "🐳 Setting up Docker configuration..."

# Get Docker template from framework
git remote add framework https://github.com/stefansoerensen/vibes-basics.git
git fetch framework main --depth=1 2>/dev/null || true

# Try to get Docker templates
git checkout framework/main -- docker/templates/$PROJECT_TYPE/ 2>/dev/null || true

if [ -d "docker/templates/$PROJECT_TYPE" ]; then
    cp -r docker/templates/$PROJECT_TYPE/* .
    cp -r docker/templates/$PROJECT_TYPE/.* . 2>/dev/null || true
    rm -rf docker
    echo "✅ Docker templates applied"
else
    echo "⚠️  No Docker template found, creating basic setup..."
    
    # Basic docker-compose.yml
    cat > docker-compose.yml << EOFDOCKER
version: '3.8'

services:
  app:
    build:
      context: .
      target: development
    volumes:
      - .:/app
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
EOFDOCKER
fi

# ============================================================================
# GIT SETUP
# ============================================================================
echo "📦 Initializing Git repository..."

# Framework reference
cat > .framework-lock.json << EOF
{
  "version": "3.0.0",
  "repository": "https://github.com/stefansoerensen/vibes-basics",
  "last_sync": "$(date -Iseconds)",
  "auto_update": false,
  "features": {
    "adr_system": true,
    "context_management": true,
    "session_tracking": true,
    "docker_first": true
  }
}
EOF

# Gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
__pycache__/
*.pyc

# Environment
.env
.env.local
.env.*.local

# Build
dist/
build/
.next/
*.egg-info/

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Logs
*.log
logs/

# Session temporaries
sessions/*.tmp
.claude/*.tmp

# Docker
docker-compose.override.yml
EOF

# Initial commit
git add .
git commit -m "feat: Initialize project with VIBES v3

- ADR system initialized with ADR-001
- Claude context management configured
- Session tracking enabled
- Docker-first setup
- Requirements structure created

Implements: VIBES Framework v3"

# ============================================================================
# FINAL OUTPUT
# ============================================================================
echo ""
echo "✅ Project '$PROJECT_NAME' created successfully!"
echo ""
echo "📁 Project Structure:"
echo "  /adr/              - Architecture Decision Records"
echo "  /sessions/         - Session Management"
echo "  /.claude/          - Context Management"
echo "  /requirements/     - Project Requirements"
echo ""
echo "🤖 Claude Integration:"
echo "  Use: ./claude-vibes 'your task'"
echo "  NOT: claude-code (missing context!)"
echo ""
echo "📝 Current Phase: requirements"
echo "  Switch: ./switch-phase.sh [requirements|development|testing|deployment]"
echo ""
echo "🐳 Docker:"
echo "  Start: docker compose up -d"
echo "  Logs:  docker compose logs -f"
echo ""
echo "📚 Next Steps:"
echo "  1. cd ../$PROJECT_NAME"
echo "  2. Review ADR-001"
echo "  3. Create first requirement in /requirements/"
echo "  4. Use ./claude-vibes for AI assistance"
echo ""
echo "⚠️  REMEMBER: ALWAYS use Docker, NEVER install packages locally!"