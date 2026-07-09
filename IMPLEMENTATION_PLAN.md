# Agentic Engineering Workflow — Implementation Plan

Adapting **Kun Chen's** (ex-Meta L8, [@kunchenguid](https://github.com/kunchenguid)) agentic
engineering workflow to this machine. Wired for **Claude Code + OpenCode** (agent-agnostic).

> Status: **PLAN ONLY — nothing installed yet.** Review, then approve the phases you want.

---

## 0. The workflow we're building toward

A three-phase loop, driven by voice, run in parallel — you act as the *manager* of a team of agents:

```
   PLAN                 IMPLEMENT                 VALIDATE
   (Lavish)      →      (Treehouse + gnhf)   →    (no-mistakes)
   annotate HTML        parallel worktrees        review in fresh context,
   plan, click &        + overnight commit         tests, lint, PR, CI,
   comment              loops                       escalate judgment calls
```

**Principle:** spend your time in *planning* and *validation*, not coding. A rich plan buys
*hours* of autonomous agent work; a one-line prompt buys *minutes*.

---

## 1. Machine baseline (already verified)

| Requirement | Status | Notes |
|---|---|---|
| Node | ✅ v22.19.0 | for gnhf, lavish |
| npm | ✅ 10.9.3 | |
| pnpm | ✅ 8.15.9 | for building from source if needed |
| Homebrew | ✅ 6.0.6 | to install Go, tmux, opencode |
| git | ✅ 2.42.0 | worktree support present |
| Claude Code | ✅ 2.1.193 | primary agent |
| **Go** | ❌ MISSING | **required by treehouse** |
| **tmux** | ❌ MISSING | only needed for the terminal-env layer |
| **OpenCode** | ❌ MISSING | agent-agnostic fallback |

Working directory `~/Documents/projects/agentic-eng-worlflow` is **empty and not a git repo**.

---

## Phase 0 — Prerequisites

Installs the two missing runtimes and the second agent. No system config touched.

```bash
# Go — required by treehouse
brew install go

# OpenCode — the agent-agnostic fallback agent (Kun uses this for non-Anthropic models)
brew install sst/tap/opencode      # or: npm i -g opencode-ai

# (Optional, only if doing the terminal-env layer later)
# brew install tmux
```

**Verify:** `go version`, `opencode --version`.

**Risk:** low. All user-space installs via Homebrew. Rollback: `brew uninstall go opencode`.

---

## Phase 1 — Install the four "axi" tools

All MIT-licensed, free, agent-agnostic.

### 1a. gnhf — "good night, have fun" (long-running commit loop)
```bash
npm install -g gnhf
gnhf --version
```
Config at `~/.gnhf/config.yml`:
```yaml
agent: claude            # default agent
maxConsecutiveFailures: 3
preventSleep: true
# Optional: pin OpenCode args, model overrides, commit style
agentArgsOverride:
  opencode: []
commitMessage:
  preset: conventional
```

### 1b. treehouse — worktree pool (parallel agents)
```bash
brew install go                      # if not already (Phase 0)
curl -fsSL https://kunchenguid.github.io/treehouse/install.sh | sh
treehouse init                       # creates treehouse.toml in a repo
```
User config `~/.config/treehouse/config.toml`:
```toml
max_trees = 8                        # start conservative; Kun uses 16
# root = "$HOME/worktrees"
[hooks]
# post_create = ["./scripts/setup.sh"]   # e.g. install deps in each worktree
```

### 1c. lavish — HTML plan editor + Claude Code skill
```bash
# Install as a global Claude Code skill (recommended)
npx skills add kunchenguid/lavish-axi --skill lavish -g
# CLI is fetched on demand via npx; no global install strictly needed
```
Skill lets Claude render a plan as interactive HTML you annotate in-browser.

### 1d. no-mistakes — validation gate (git-push proxy)
```bash
curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | sh
# then, per-repo:
no-mistakes init                     # configures the push gate
```
Triggers three ways: `git push no-mistakes <branch>`, the `no-mistakes` TUI, or the
`/no-mistakes` agent skill.

**Risk:** low–medium. These are third-party install scripts piped to a shell — worth reading
each `install.sh` before running (I can fetch and show them first). Rollback: uninstall the
npm/brew packages and delete `~/.gnhf`, `~/.config/treehouse`.

---

## Phase 2 — Project conventions (`AGENTS.md` + `CLAUDE.md`)

The agents read one shared instructions file. Since we're on Claude Code + OpenCode, create a
single `AGENTS.md` and symlink `CLAUDE.md → AGENTS.md` so both agents share it.

Contents to author (per project):
- **How to run/exercise the app** (dev server, entry points)
- **Validation procedure** — exact test/lint/typecheck/build commands no-mistakes should run
- **Naming & structure conventions**
- **Constraints** — what agents must *not* touch, product decisions that need a human

Plus a starter sample repo (`git init` a throwaway project) to rehearse the full
plan → implement → validate loop end-to-end before using it on real work.

**Risk:** none. Just files.

---

## Phase 3 — Terminal environment (OPTIONAL, more invasive)

Only if you want Kun's actual cockpit. Bigger change to your daily terminal.

- **tmux** — `brew install tmux`; config with agent-left / editor-right panes, one tab per
  task, **agent status shown in the tab title** (monitor 5–10 jobs at a glance).
- **WezTerm** — `brew install --cask wezterm`; frameless minimal config.
- **Neovim** — `brew install neovim`; lazy.nvim + `oil.nvim`, `neogit`, `snacks.nvim` for
  file browsing, diff review, and search.

**Risk:** medium — changes your terminal/editor habits. Fully reversible (uninstall casks,
remove dotfiles). Recommend adopting *after* Phase 1–2 are comfortable.

---

## Phase 4 — Full parity (OPTIONAL, system-level)

- **Nix (nix-darwin + home-manager)** — reproducible declarative machine config. Highest
  power, steepest learning curve, touches system state. Consider only if you want Kun's
  exact reproducible setup.
- **OpenSuperWhisper** — free local Whisper voice input via hotkey (his primary input).
- **Tailscale + SSH + Mosh** — private mesh to attach to tmux sessions from laptop/phone.

**Risk:** high (Nix especially). Independent of the rest — can be added any time.

---

## The daily loop, once installed

```bash
cd myproject
treehouse                    # 1. drop into a clean pooled worktree
# 2. PLAN: ask Claude for a plan; use the lavish skill to render it as HTML,
#          annotate in-browser, iterate until the spec is solid
# 3. IMPLEMENT: let the agent build; for big/overnight jobs:
gnhf "implement the approved plan in PLAN.md"    # commits one step at a time
# 4. VALIDATE:
git push no-mistakes my-branch        # review + tests + lint + PR + CI in fresh context
exit                                  # return the worktree to the pool
```

Run several of these in parallel across tabs; check tab titles for status.

---

## Recommended order

1. **Phase 0 + 1 + 2** — the agentic tools + conventions + a sandbox project. ~80% of the
   value, low risk, doable in one sitting.
2. **Phase 3** — terminal env, once the loop feels natural.
3. **Phase 4** — Nix / voice / remote, if/when you want full parity.

---

## Open decisions for you

- **Read install scripts first?** I can fetch each `install.sh` and show it before running.
- **Sample project** — spin up a throwaway repo to rehearse, or wire this into a real project?
- **max_trees / gnhf caps** — how many parallel agents does your hardware comfortably run?

## Sources
- Video: [L8 Principal's Agentic Engineering Workflow](https://www.youtube.com/watch?v=iQyg-KypKAA)
- Interview writeup: [creatoreconomy.so](https://creatoreconomy.so/p/how-this-ex-meta-l8-engineer-ships-40-prs-a-day-with-ai-kun-chen) · [bytebytego](https://blog.bytebytego.com/p/an-ex-meta-l8s-agentic-engineering)
- Tools: [gnhf](https://github.com/kunchenguid/gnhf) · [no-mistakes](https://github.com/kunchenguid/no-mistakes) · [lavish-axi](https://github.com/kunchenguid/lavish-axi) · [treehouse](https://github.com/kunchenguid/treehouse) · [dotfiles](https://github.com/kunchenguid/dotfiles)
