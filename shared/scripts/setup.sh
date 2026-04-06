#!/bin/bash
# setup.sh — Initialize workspace dependencies and environment
# Usage: ./setup.sh

set -e

echo "🚀 Setting up Onboarding Workspace..."

# Check prerequisites
command -v git >/dev/null 2>&1 || { echo "❌ git is required"; exit 1; }
command -v node >/dev/null 2>&1 || echo "⚠️  Node.js not found (optional for JS projects)"
command -v python3 >/dev/null 2>&1 || echo "⚠️  Python not found (optional for Python projects)"
command -v go >/dev/null 2>&1 || echo "⚠️  Go not found (optional for Go projects)"

# Create .env.local template if missing
if [[ ! -f ".env.local" ]]; then
    echo "📝 Creating .env.local template..."
    cat > .env.local << 'EOF'
GITHUB_TOKEN=
NOTION_API_TOKEN=
NOTION_DATABASE_ID=
EOF
    echo "⚠️  Please edit .env.local with your tokens"
fi

# Install shared dependencies
echo "📦 Checking dependencies..."

# Make scripts executable
chmod +x shared/scripts/*.sh 2>/dev/null || true

echo ""
echo "✅ Workspace setup complete!"
echo ""
echo "Next steps:"
echo "  1. Edit .env.local with your tokens"
echo "  2. Run: bash shared/scripts/worktree.sh create <your-name> <feature>"
echo "  3. Start developing in your worktree"