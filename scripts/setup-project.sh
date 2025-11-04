#!/bin/bash
# Setup neues Projekt mit VIBES-Framework

set -e

PROJECT_NAME=$1
PROJECT_TYPE=${2:-nextjs}  # nextjs, fastapi, fullstack

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: ./setup-project.sh PROJECT_NAME [TYPE]"
    echo "Types: nextjs, fastapi, fullstack"
    exit 1
fi

echo "🚀 Creating VIBES project: $PROJECT_NAME"
echo "   Type: $PROJECT_TYPE"

# Projekt-Verzeichnis erstellen
mkdir -p "../$PROJECT_NAME"
cd "../$PROJECT_NAME"
git init

# Framework als Git Remote hinzufügen
git remote add framework https://github.com/stefansoerensen/vibes-basics.git
git fetch framework main --depth=1

# Framework-Dateien holen (selective)
echo "📥 Fetching framework files..."
git checkout framework/main -- prompts/ 2>/dev/null || true
git checkout framework/main -- security/ 2>/dev/null || true

# Docker-Template kopieren
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
FRAMEWORK_DIR="$(dirname "$SCRIPT_DIR")"

if [ -d "$FRAMEWORK_DIR/docker/templates/$PROJECT_TYPE" ]; then
    echo "📋 Copying Docker templates..."
    cp -r "$FRAMEWORK_DIR/docker/templates/$PROJECT_TYPE/"* .
    cp -r "$FRAMEWORK_DIR/docker/templates/$PROJECT_TYPE/".* . 2>/dev/null || true
fi

# Framework-Lock erstellen
cat > .framework-lock.json << LOCK
{
  "version": "$(git rev-parse framework/main 2>/dev/null || echo '1.0.0')",
  "last_sync": "$(date -Iseconds)",
  "auto_update": true,
  "type": "$PROJECT_TYPE"
}
LOCK

# Update-Script erstellen
cat > update-framework.sh << 'SCRIPT'
#!/bin/bash
echo "🔄 Checking for framework updates..."
git fetch framework main
git checkout framework/main -- prompts/ security/
if git diff --cached --quiet; then
    echo "✓ Framework ist aktuell"
else
    git commit -m "Framework-Update: $(date +%Y-%m-%d)"
    echo "✅ Framework aktualisiert!"
    git diff HEAD~1 --stat
fi
SCRIPT

chmod +x update-framework.sh

# Claude-Context erstellen
mkdir -p .claude
cat > .claude/project.md << CLAUDE
# $PROJECT_NAME

## Framework
Verwendet vibes-basics von https://github.com/stefansoerensen/vibes-basics

## Type
$PROJECT_TYPE

## Docker Commands
- Development: \`docker compose up\`
- Build: \`docker compose build\`
- Production: \`docker build --target prod -t $PROJECT_NAME .\`

## Framework Updates
Run \`./update-framework.sh\` für Framework-Updates
CLAUDE

# Gitignore
cat > .gitignore << 'GITIGNORE'
# Dependencies
node_modules/
__pycache__/
*.pyc
.env
.env.local

# Build outputs
.next/
dist/
build/

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db
GITIGNORE

git add .
git commit -m "Initial setup with VIBES framework ($PROJECT_TYPE)"

echo ""
echo "✅ Project $PROJECT_NAME created successfully!"
echo ""
echo "Next steps:"
echo "  cd ../$PROJECT_NAME"
echo "  docker compose up -d"
echo "  code ."
echo ""
echo "Claude Code usage:"
echo "  claude-code"
echo "  > 'Implement user authentication'"
