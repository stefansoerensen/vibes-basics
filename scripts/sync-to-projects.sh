#!/bin/bash
# Synchronisiert Framework zu allen Projekten

FRAMEWORK_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "🔄 VIBES Framework Sync"
echo "======================="
echo "Framework: $FRAMEWORK_DIR"
echo ""

# Counter
updated=0
skipped=0
errors=0

# Finde alle Projekte mit Framework-Lock
find ../.. -name ".framework-lock.json" -type f 2>/dev/null | while read lockfile; do
    PROJECT_DIR=$(dirname "$lockfile")
    PROJECT_NAME=$(basename "$PROJECT_DIR")
    
    # Skip framework itself
    if [ "$PROJECT_DIR" = "$FRAMEWORK_DIR" ]; then
        continue
    fi
    
    # Check if auto_update is true
    if grep -q '"auto_update": true' "$lockfile" 2>/dev/null; then
        echo "→ Updating $PROJECT_NAME"
        cd "$PROJECT_DIR"
        
        # Add framework remote if not exists
        if ! git remote | grep -q "^framework$"; then
            git remote add framework https://github.com/stefansoerensen/vibes-basics.git
        fi
        
        # Fetch and update
        git fetch framework main --depth=1 2>/dev/null
        git checkout framework/main -- prompts/ security/ 2>/dev/null
        
        if git diff --cached --quiet; then
            echo "  ✓ Already up to date"
            ((skipped++))
        else
            git commit -m "Auto-update: VIBES Framework $(date +%Y-%m-%d)"
            echo "  ✅ Updated"
            ((updated++))
        fi
    else
        echo "⏭️  Skipping $PROJECT_NAME (auto_update disabled)"
        ((skipped++))
    fi
done

echo ""
echo "📊 Summary:"
echo "  Updated: $updated projects"
echo "  Skipped: $skipped projects"
echo "  Errors: $errors projects"
echo ""
echo "✨ Sync complete!"
