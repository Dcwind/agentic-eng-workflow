# Agentic Engineering Workflow

A phased, machine-ready plan for adopting **[Kun Chen's](https://github.com/kunchenguid)**
(ex-Meta L8 principal engineer) agentic engineering workflow — the setup he uses to ship
~30–40 PRs/day by *managing a team of AI agents* instead of writing code by hand.

Based on his talk **[L8 Principal's Agentic Engineering Workflow](https://www.youtube.com/watch?v=iQyg-KypKAA)**.

## The idea

Spend your time **planning** and **validating**, not coding. A rich plan buys *hours* of
autonomous agent work; a one-line prompt buys *minutes*. The loop:

```
   PLAN              →   IMPLEMENT              →   VALIDATE
   (Lavish)              (Treehouse + gnhf)         (no-mistakes)
   annotate an HTML      parallel worktrees +       review in a fresh context,
   plan in-browser       overnight commit loops     tests, lint, PR, CI
```

## The tools (all free, MIT, agent-agnostic)

| Tool | What it does |
|---|---|
| **[lavish-axi](https://github.com/kunchenguid/lavish-axi)** | Review & annotate agent-generated HTML plans locally |
| **[gnhf](https://github.com/kunchenguid/gnhf)** | "Good night, have fun" — long-running loop, one committed change per step |
| **[treehouse](https://github.com/kunchenguid/treehouse)** | Pool of ready-to-use git worktrees for parallel agents |
| **[no-mistakes](https://github.com/kunchenguid/no-mistakes)** | Validation gate: review + tests + lint + PR + CI before code ships |

## What's here

- **[presentation.html](presentation.html)** — an 11-slide overview of the workflow. Live at
  <https://dcwind.github.io/agentic-eng-workflow/>.
- **[WORKSHOP.md](WORKSHOP.md)** — a hands-on ~3-hour workshop (self-paced or facilitated) that
  walks a group from zero to one real change shipped through the full loop. Includes a preflight
  script ([workshop/setup-check.sh](workshop/setup-check.sh)) and an
  [`AGENTS.md` template](workshop/AGENTS.template.md).
- **[IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)** — the full phased plan: prerequisites,
  exact install commands, config files, risk/rollback notes, and the daily loop. Wired for
  **Claude Code + OpenCode**.

## Run it as a workshop

```bash
git clone https://github.com/Dcwind/agentic-eng-workflow.git
cd agentic-eng-workflow
./workshop/setup-check.sh          # verify your environment (installs nothing)
open WORKSHOP.md                   # then follow the modules
```

## Recommended adoption order

1. **Phases 0–2** — the four tools + `AGENTS.md`/`CLAUDE.md` conventions + a sandbox repo.
   ~80% of the value, low risk.
2. **Phase 3** — WezTerm + tmux + Neovim cockpit.
3. **Phase 4** — Nix dotfiles, voice input, remote access.

## Credits

Presented by **Daniel Ekwuazi**.

Workflow and tooling by [Kun Chen (@kunchenguid)](https://github.com/kunchenguid).
This repo is an independent adaptation plan, not affiliated with the author.
