#!/bin/bash
# Contribute improvements back to framework

FILE=$1
DESCRIPTION=${2:-"Improvement from $(basename $PWD)"}

if [ -z "$FILE" ]; then
    echo "Usage: ./contribute-back.sh <file> [description]"
    echo "Example: ./contribute-back.sh prompts/my-improvement.md 'Better error handling'"
    exit 1
fi

if [ ! -f "$FILE" ]; then
    echo "❌ File not found: $FILE"
    exit 1
fi

FRAMEWORK_REPO="https://github.com/stefansoerensen/vibes-basics.git"
BRANCH="contrib-$(date +%s)"

echo "📤 Contributing back to framework..."
echo "   File: $FILE"
echo "   Description: $DESCRIPTION"

# Create temporary directory
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

# Clone framework
git clone "$FRAMEWORK_REPO" framework
cd framework

# Create branch
git checkout -b "$BRANCH"

# Copy file
cp "$OLDPWD/$FILE" "$FILE"
git add "$FILE"
git commit -m "$DESCRIPTION

Source: $(basename $OLDPWD)
File: $FILE"

echo ""
echo "✅ Branch created: $BRANCH"
echo ""
echo "Next steps:"
echo "1. Push branch:"
echo "   cd $TEMP_DIR/framework"
echo "   git push origin $BRANCH"
echo ""
echo "2. Create Pull Request:"
echo "   https://github.com/stefansoerensen/vibes-basics/compare/$BRANCH"
