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
