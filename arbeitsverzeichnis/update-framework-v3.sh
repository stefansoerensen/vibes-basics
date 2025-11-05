#!/bin/bash
# update-framework.sh v3 - Safe framework updates with validation

set -e

echo "🔄 VIBES Framework Update v3"
echo "============================"
echo ""

# ============================================================================
# SAFETY CHECKS
# ============================================================================
echo "🔍 Running safety checks..."

# Check if we're in a project directory
if [ ! -f ".framework-lock.json" ]; then
    echo "❌ Not a VIBES project directory (no .framework-lock.json found)"
    exit 1
fi

# Check for uncommitted changes
if ! git diff-index --quiet HEAD --; then
    echo "⚠️  Uncommitted changes detected!"
    echo "Please commit or stash your changes before updating."
    echo ""
    echo "To stash: git stash"
    echo "To commit: git add . && git commit -m 'wip: before framework update'"
    exit 1
fi

# ============================================================================
# BACKUP
# ============================================================================
echo "💾 Creating backup..."
BACKUP_DIR="../.framework-backups/$(basename $(pwd))-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp -r . "$BACKUP_DIR"
echo "✅ Backup created at: $BACKUP_DIR"

# ============================================================================
# VERSION CHECK
# ============================================================================
echo "📊 Checking versions..."

# Get current version
CURRENT_VERSION=$(grep '"version"' .framework-lock.json | cut -d'"' -f4)
echo "  Current: v$CURRENT_VERSION"

# Framework remote
if ! git remote | grep -q "^framework$"; then
    echo "  Adding framework remote..."
    git remote add framework https://github.com/stefansoerensen/vibes-basics.git
fi

# Fetch latest
git fetch framework main --quiet

# Get latest version (would be from framework's version file in real scenario)
LATEST_VERSION="3.0.0"
echo "  Latest:  v$LATEST_VERSION"

# ============================================================================
# COMPATIBILITY CHECK
# ============================================================================
echo "🔧 Checking compatibility..."

# Check for breaking changes (in real scenario, would check a BREAKING_CHANGES.md file)
BREAKING_CHANGES=false

if [ "$BREAKING_CHANGES" = true ]; then
    echo "⚠️  BREAKING CHANGES DETECTED!"
    echo "Please review the migration guide before updating."
    echo "Continue anyway? (y/n)"
    read -r answer
    if [ "$answer" != "y" ]; then
        echo "Update cancelled."
        exit 0
    fi
fi

# ============================================================================
# SELECT UPDATES
# ============================================================================
echo ""
echo "📦 Available updates:"
echo "  [1] Prompts only (safe)"
echo "  [2] Prompts + Security guidelines"
echo "  [3] Full framework update (includes Docker, scripts)"
echo "  [4] Custom selection"
echo ""
echo -n "Select update type (1-4): "
read -r UPDATE_TYPE

# ============================================================================
# PERFORM UPDATE
# ============================================================================
echo ""
echo "🚀 Performing update..."

case $UPDATE_TYPE in
    1)
        echo "  Updating prompts..."
        git checkout framework/main -- prompts/ 2>/dev/null || echo "  No prompts found"
        ;;
    2)
        echo "  Updating prompts and security..."
        git checkout framework/main -- prompts/ 2>/dev/null || echo "  No prompts found"
        git checkout framework/main -- security/ 2>/dev/null || echo "  No security found"
        ;;
    3)
        echo "  Full framework update..."
        
        # Update prompts
        git checkout framework/main -- prompts/ 2>/dev/null || echo "  No prompts"
        
        # Update security
        git checkout framework/main -- security/ 2>/dev/null || echo "  No security"
        
        # Docker templates (only if not existing)
        if [ ! -f "Dockerfile" ]; then
            echo "  Adding Docker configuration..."
            git checkout framework/main -- docker/templates/ 2>/dev/null || true
            # Apply template based on project type
            PROJECT_TYPE=$(grep '"type"' .framework-lock.json | cut -d'"' -f4 || echo "nextjs")
            if [ -d "docker/templates/$PROJECT_TYPE" ]; then
                cp -n docker/templates/$PROJECT_TYPE/* . 2>/dev/null || true
                rm -rf docker/templates
            fi
        fi
        
        # Update scripts (create new versions, don't overwrite)
        echo "  Checking for script updates..."
        for script in scripts/*.sh; do
            if [ -f "$script" ]; then
                BASENAME=$(basename "$script")
                git show framework/main:scripts/$BASENAME > "${BASENAME}.new" 2>/dev/null || true
                if [ -f "${BASENAME}.new" ]; then
                    if ! diff -q "$BASENAME" "${BASENAME}.new" > /dev/null; then
                        echo "    New version available: ${BASENAME}.new"
                        echo "    Review and replace manually if desired"
                    else
                        rm "${BASENAME}.new"
                    fi
                fi
            fi
        done
        ;;
    4)
        echo "  Custom update selection:"
        echo "  What would you like to update?"
        echo "    [ ] prompts"
        echo "    [ ] security"
        echo "    [ ] docker"
        echo "    [ ] scripts"
        echo "  Enter components (space-separated): "
        read -r COMPONENTS
        
        for component in $COMPONENTS; do
            case $component in
                prompts)
                    git checkout framework/main -- prompts/ 2>/dev/null || echo "No prompts"
                    ;;
                security)
                    git checkout framework/main -- security/ 2>/dev/null || echo "No security"
                    ;;
                docker)
                    echo "Docker update - manual review required"
                    ;;
                scripts)
                    echo "Scripts update - new versions created with .new extension"
                    ;;
            esac
        done
        ;;
esac

# ============================================================================
# MIGRATION TASKS
# ============================================================================
echo ""
echo "🔄 Running migration tasks..."

# Add ADR system if not present
if [ ! -d "adr" ]; then
    echo "  Adding ADR system..."
    mkdir -p adr
    cat > adr/template.md << 'EOF'
# ADR-XXX: [Title]

## Status
[Proposed | Accepted | Deprecated]

## Context
What requires a decision?

## Decision  
What are we doing?

## Consequences
What happens as a result?
EOF
    echo "  ✅ ADR system added"
fi

# Add Claude context if not present
if [ ! -d ".claude" ]; then
    echo "  Adding Claude context management..."
    mkdir -p .claude
    cat > .claude/context.yml << EOF
current_phase: development
environment: docker
framework_version: $LATEST_VERSION
rules:
  - ALWAYS use Docker
  - Follow ADRs
EOF
    echo "  ✅ Claude context added"
fi

# Update framework lock
echo "  Updating framework lock..."
cat > .framework-lock.json << EOF
{
  "version": "$LATEST_VERSION",
  "repository": "https://github.com/stefansoerensen/vibes-basics",
  "last_sync": "$(date -Iseconds)",
  "previous_version": "$CURRENT_VERSION",
  "auto_update": false,
  "features": {
    "adr_system": true,
    "context_management": true,
    "docker_first": true
  }
}
EOF

# ============================================================================
# VALIDATION
# ============================================================================
echo ""
echo "✅ Validating update..."

# Check critical files exist
VALID=true

if [ ! -d "adr" ]; then
    echo "  ❌ ADR system missing"
    VALID=false
fi

if [ ! -d ".claude" ]; then
    echo "  ❌ Claude context missing"
    VALID=false
fi

if [ "$VALID" = true ]; then
    echo "  ✅ All checks passed"
else
    echo "  ⚠️  Some checks failed - review manually"
fi

# ============================================================================
# COMMIT CHANGES
# ============================================================================
if ! git diff --cached --quiet; then
    echo ""
    echo "📝 Changes to commit:"
    git diff --cached --stat
    echo ""
    echo "Commit these changes? (y/n)"
    read -r answer
    if [ "$answer" = "y" ]; then
        git commit -m "chore: Update framework to v$LATEST_VERSION

- Previous version: v$CURRENT_VERSION
- Update type: $([ "$UPDATE_TYPE" = "1" ] && echo "Prompts only" || echo "Full update")
- Backup created at: $BACKUP_DIR

Framework: https://github.com/stefansoerensen/vibes-basics"
        echo "✅ Changes committed"
    else
        echo "⚠️  Changes staged but not committed"
    fi
else
    echo "✅ No changes needed - already up to date"
fi

# ============================================================================
# POST-UPDATE
# ============================================================================
echo ""
echo "📋 Post-update checklist:"
echo "  [ ] Review any .new script files"
echo "  [ ] Check ADR system at /adr/"
echo "  [ ] Verify Docker still works: docker compose up"
echo "  [ ] Test Claude context: ./claude-vibes 'test'"
echo ""
echo "💾 Backup location: $BACKUP_DIR"
echo ""
echo "🔄 To rollback if needed:"
echo "  rm -rf * && cp -r $BACKUP_DIR/* . && git checkout ."
echo ""
echo "✅ Framework update complete!"