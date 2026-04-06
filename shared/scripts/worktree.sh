#!/bin/bash
# worktree.sh — Manage git worktrees for team members
# Usage: ./worktree.sh <create|list|remove> [options]

set -e

# Get workspace root (parent of shared/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WORKTREES_DIR="$WORKSPACE_ROOT/worktrees"
MAIN_DIR="$WORKSPACE_ROOT/main"

create_worktree() {
    local member="$1"
    local branch="$2"
    local worktree_path="$WORKTREES_DIR/${member}-${branch}"

    if [[ -z "$member" || -z "$branch" ]]; then
        echo "Usage: $0 create <member> <branch-name>"
        exit 1
    fi

    cd "$MAIN_DIR"
    git worktree add "$worktree_path" -b "feature/${member}/${branch}" 2>/dev/null || \
        git worktree add "$worktree_path" -b "fix/${member}/${branch}" 2>/dev/null || \
        git worktree add "$worktree_path"

    echo "✓ Worktree created: $worktree_path"
    echo "  Branch: feature/${member}/${branch}"
}

list_worktrees() {
    echo "Active Worktrees:"
    echo "-----------------"
    cd "$MAIN_DIR"
    git worktree list
}

remove_worktree() {
    local name="$1"
    local worktree_path="$WORKTREES_DIR/$name"

    if [[ -z "$name" ]]; then
        echo "Usage: $0 remove <worktree-name>"
        exit 1
    fi

    cd "$MAIN_DIR"
    git worktree remove "$worktree_path" --force
    echo "✓ Worktree removed: $name"
}

case "${1:-}" in
    create)  create_worktree "$2" "$3" ;;
    list)    list_worktrees ;;
    remove)  remove_worktree "$2" ;;
    *)
        echo "Usage: $0 {create|list|remove}"
        echo ""
        echo "Commands:"
        echo "  create <member> <branch>  Create a new worktree"
        echo "  list                      List all worktrees"
        echo "  remove <name>             Remove a worktree"
        exit 1
        ;;
esac