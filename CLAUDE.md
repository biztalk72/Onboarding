# CLAUDE.md — Onboarding Workspace

> This file is automatically loaded by Claude Code when launched in this workspace.
> It defines the team's context, conventions, and AI interaction rules.

---

## 🏗 Project Overview

**Team Size**: 3–5 members
**Stack**: Polyglot (Node.js / Python / Go — check individual project READMEs)
**Repo Pattern**: GitHub Worktree per member/feature
**Doc Source of Truth**: Notion PRD → synced to this repo

---

## 👤 Role Context

When starting a session, Claude Code will ask for your role:
- **Conductor (PO)**: Full project visibility, cross-team coordination
- **Developer**: Feature-scoped, personal worktree focus

Tell Claude Code: *"I am [name], working as [Conductor|Developer] on [feature/project]"*

---

## 📁 Workspace Structure

```
Onboarding/
├── main/                    # Canonical repo (read-heavy, PR target)
├── worktrees/
│   ├── alice-auth-feature/  # Alice's worktree
│   ├── bob-api-refactor/    # Bob's worktree
│   └── .../
├── shared/
│   ├── scripts/             # Shared tooling (worktree.sh, setup.sh)
│   └── templates/           # PR templates, issue templates
├── dashboard/               # Kanban dashboard source
├── .github/workflows/       # CI/CD pipelines
└── CLAUDE.md                # ← You are here
```

---

## 🤖 Claude Code — Superpowers Configuration

### Active MCP Servers
| Server | Purpose | Command |
|--------|---------|---------|
| `github` | PR review, issue lookup, branch status | `mcp github list-prs` |
| `filesystem` | Cross-worktree file access | automatic |
| `notion` | Read/sync PRD from Notion | `mcp notion get-prd <id>` |

### Useful Claude Code Slash Commands (team-defined)
- `/sync-prd` — Pull latest PRD from Notion and update local docs
- `/check-status` — Show all worktree statuses + open PRs
- `/start-feature <name>` — Create worktree + branch + PR draft
- `/run-ci` — Trigger CI pipeline locally via act

---

## 📐 Development Conventions

### Branch Naming
```
feature/<member>/<short-description>   # Feature work
fix/<member>/<issue-number>-<desc>     # Bug fixes
chore/<member>/<task>                  # Maintenance
```

### Commit Messages (Conventional Commits)
```
feat(auth): add OAuth2 login flow
fix(api): handle null response from payment gateway
chore(deps): bump express to 4.19.2
docs(readme): update local setup instructions
```

### PR Rules
- Minimum 1 reviewer (cross-team)
- CI must pass before merge
- Vulnerability scan must be clean
- Link Notion PRD page in PR body

---

## 🔄 Pipeline: Dev → Test → Vuln → Build → Deploy

```
git push → GitHub Actions triggers:
  ├── [test]  pnpm test / pytest / go test
  ├── [lint]  ESLint / ruff / golangci-lint
  ├── [vuln]  npm audit / trivy / snyk
  ├── [build] Docker multi-stage build
  └── [notify] Slack/Notion status update
```

---

## 🧠 AI Interaction Guidelines

**When asking Claude Code for help:**
1. State the feature context: *"I'm working on the auth module in my worktree"*
2. Specify the language/framework: *"This is a Next.js 14 app"*
3. Reference the PRD: *"According to Notion PRD section 3.2..."*
4. Ask for tests: *"Write tests alongside the implementation"*

**Claude Code will NOT:**
- Commit directly to `main`
- Modify another member's worktree without explicit permission
- Skip vulnerability checks before suggesting a library

---

## 📊 Dashboard

Run the team Kanban dashboard:
```bash
bash scripts/dashboard.sh
# Opens at http://localhost:3333
```

Conductor view shows: All PRs, CI status, member activity, Notion PRD progress
Developer view shows: Personal worktree status, assigned issues, local CI results

---

## 🔑 Required Tokens (set in .env.local)

```bash
GITHUB_TOKEN=          # GitHub PAT (repo + workflow scopes)
NOTION_API_TOKEN=      # Notion Integration token
NOTION_DATABASE_ID=    # PRD database ID
```