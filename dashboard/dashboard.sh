#!/bin/bash
# dashboard.sh — Launch team Kanban dashboard
# Usage: bash dashboard.sh [port]

PORT="${1:-3333}"

echo "📊 Starting Onboarding Dashboard..."
echo "   Conductor view: All PRs, CI status, member activity, PRD progress"
echo "   Developer view: Personal worktree status, assigned issues"
echo ""
echo "Opening at http://localhost:$PORT"
echo "Press Ctrl+C to stop"
echo ""

# Check if Python is available for simple HTTP server
if command -v python3 &>/dev/null; then
    cd dashboard && python3 -m http.server "$PORT"
elif command -v python &>/dev/null; then
    cd dashboard && python -m http.server "$PORT"
else
    echo "❌ Python required to run dashboard server"
    exit 1
fi