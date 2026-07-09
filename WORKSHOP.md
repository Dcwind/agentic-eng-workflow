# Workshop: Agentic Engineering Workflow

A hands-on workshop for adopting **Kun Chen's** agentic engineering workflow — the
**Plan → Implement → Validate** loop, run with a team of AI coding agents.

By the end you will have installed the toolchain, run each tool once, and driven a **complete
loop on a real change** — planning it visually, building it across an isolated worktree, and
gating it through automated validation before it ships.

> **Companion deck:** [presentation.html](presentation.html) · live at
> <https://dcwind.github.io/agentic-eng-workflow/>
> **Full reference:** [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)

---

## Who this is for

Engineers who already use **at least one AI coding agent** (Claude Code, OpenCode, Codex,
Copilot CLI, …) and want to move from "AI autocomplete" to **directing a team of agents**.

**Format:** ~3 hours, hands-on. Works **self-paced** (follow the modules top to bottom) or
**facilitated** (see [Facilitator guide](#facilitator-guide) at the bottom).

**You'll leave with:** the four tools installed, an `AGENTS.md` in a real repo, and one change
taken through the full loop.

---

## Agenda at a glance

| # | Module | Time | You'll do |
|---|--------|------|-----------|
| 0 | Setup & preflight | 20 min | Install prerequisites, run the env check |
| 1 | The mental model | 15 min | Understand manager-of-agents; watch/recap the deck |
| 2 | **Plan** — Lavish | 30 min | Turn an idea into an annotated HTML plan |
| 3 | **Implement** — Treehouse + gnhf | 40 min | Run agents in an isolated worktree; an overnight loop |
| 4 | **Validate** — no-mistakes | 35 min | Gate a change through review/tests/lint/PR/CI |
| 5 | The full loop | 30 min | Drive one real change end-to-end |
| 6 | Going further | 10 min | Environment, voice, remote, team practices |

---

## Module 0 — Setup & preflight (20 min)

**Objective:** every participant has a working toolchain before we start.

### 0.1 Prerequisites

You need: **git**, **Node 18+**, **Go 1.21+** (for treehouse), and **at least one AI agent
CLI** installed and authenticated. On macOS, [Homebrew](https://brew.sh) makes this easy.

```bash
# macOS — install what you're missing
brew install git go node        # runtimes
brew install sst/tap/opencode   # a second, agent-agnostic agent (optional but recommended)
# Claude Code: https://docs.anthropic.com/claude-code  (install & run `claude` once to auth)
```

### 0.2 Run the preflight check

From the repo root:

```bash
./workshop/setup-check.sh
```

It prints a ✅ / ❌ table and install hints. **Green on git, Node, Go, and one agent = you're
ready.** (tmux and a second agent are optional.)

### 0.3 Install the four tools

```bash
npm install -g gnhf                                                    # overnight loop
npx skills add kunchenguid/lavish-axi --skill lavish -g                # HTML plan editor (skill)
curl -fsSL https://kunchenguid.github.io/treehouse/install.sh | sh     # worktree pool
curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | sh   # validation gate
```

> 🔎 **Good habit:** before piping any `install.sh` to a shell, open the URL in a browser and
> skim it. We'll do that together for one of them.

**Checkpoint:** re-run `./workshop/setup-check.sh` — the four tools now show ✅.

---

## Module 1 — The mental model (15 min)

**Objective:** internalize the one idea the rest of the day builds on.

Walk through [the deck](presentation.html) (slides 2–4), then discuss:

- **You are the manager, not the typist.** You own *decisions*; agents own *execution*.
- **Plan quality = autonomy time.** A rich spec buys hours of unattended work; a one-liner
  buys minutes. So we spend our time in **planning** and **validation**, not coding.
- **Delegate outcomes, explain the "why."** When an agent goes wrong, give feedback and let it
  self-correct — resist grabbing the keyboard back.

> 💬 **Discuss (5 min):** Where in your current work do you already act as a "manager of
> agents"? Where do you still grab the keyboard back — and why?

---

## Module 2 — Plan with Lavish (30 min)

**Objective:** produce a plan you can *see and click*, not a wall of markdown.

**Why:** "HTML is the new markdown." A plan rendered as interactive HTML — with mockups and
options — is far easier to review than prose. You click elements and leave inline comments; the
agent iterates without screenshots.

### Steps

1. Pick a small feature idea for a repo you know (e.g. *"add a dark-mode toggle to the
   settings page"*). Keep it to something buildable in ~30 min.
2. Ask your agent to **draft the plan as an HTML artifact** using the `lavish` skill — request
   2–3 options with pros/cons and simple mockups.
3. Open it: `lavish-axi plan.html` — the local editor launches in your browser.
4. **Annotate:** click elements, select text, drop inline comments. Flag the option you want.
5. Let the agent poll your feedback and revise. Iterate until the spec is unambiguous.

**Checkpoint:** you have a `plan.html` that a fresh agent could implement **without asking you
follow-up questions.** That is the bar.

> 💬 **Discuss:** How does clicking-to-comment change the *kind* of feedback you give versus
> typing a paragraph?

---

## Module 3 — Implement with Treehouse + gnhf (40 min)

**Objective:** run agents in isolation, and set one loose on a longer job.

### 3a. Treehouse — an isolated worktree (15 min)

**Why:** parallel agents that share one working directory collide and clobber each other.
Treehouse hands each agent a clean, ready worktree (deps + build cache intact) from a pool.

```bash
cd your-project
treehouse            # 🌳 drops you into a clean pooled worktree
# ...run your agent here to implement the plan from Module 2...
exit                 # 🌳 returns the worktree to the pool
```

**Checkpoint:** run `treehouse status` — you can see the pool and which trees are leased.

### 3b. gnhf — the overnight loop (25 min)

**Why:** big jobs outlast a single context window. `gnhf` loops an agent, making **one small,
committed, documented change per iteration** toward an objective — and rolls back failures.

Try a bounded run so it finishes inside the workshop:

```bash
gnhf --worktree --max-iterations 3 "implement the approved plan in plan.html"
```

Watch the live status: iterations, tokens, commits. When it stops, review:

```bash
git log --oneline            # one commit per successful step
```

**Checkpoint:** you have a branch with **several small commits**, each a coherent step — not one
giant blob. Read the commit messages; that's your agent's work log.

> 💬 **Discuss:** What kinds of tasks are a good fit for an overnight loop? (Hint: think
> *metric-driven* — coverage up, latency down, dead code out.)

---

## Module 4 — Validate with no-mistakes (35 min)

**Objective:** never let unreviewed AI code reach `main`. Build the reflex.

**Why:** in Kun's experience **~68% of AI-written changes had a bug.** `no-mistakes` intercepts
your push and runs an AI validation pipeline — review in a *fresh context*, tests, E2E, lint —
in an isolated worktree. It auto-applies safe fixes, opens the PR, babysits CI, and **escalates
only the judgment calls** to you.

### Steps

1. In your project, one-time setup: `no-mistakes init`
2. Push your Module 3 branch **through the gate** instead of straight to origin:
   ```bash
   git push no-mistakes your-branch
   ```
3. Watch the pipeline run: review → tests → lint → E2E → PR → CI.
4. When it pauses on a **judgment call** (a product decision, an ambiguous change), you decide.
   Everything mechanical it handles itself.

**Checkpoint:** a PR is open with the gate's review notes attached and checks running — and you
can point to at least one thing the gate flagged that you'd otherwise have missed.

> 💬 **Discuss:** Which of your team's review comments are *mechanical* (a gate can own them)
> versus *judgment* (a human must)? That line is where agentic review pays off.

---

## Module 5 — The full loop, end to end (30 min)

**Objective:** stitch it together on one real change, unassisted by the module scaffolding.

Pick a genuinely useful small change in a repo you care about and run the whole loop:

```
1. PLAN      ask agent → plan.html → annotate in lavish → iterate
2. ISOLATE   treehouse            → clean worktree
3. BUILD     agent (or `gnhf`)    → implement the plan
4. VALIDATE  git push no-mistakes → review + tests + lint + PR + CI
5. RETURN    exit                 → worktree back to the pool
```

**Checkpoint (the workshop's real deliverable):** one PR you'd actually merge, produced by the
loop — where your hands were mostly on *planning and validating*, not typing implementation.

> 🏁 **Share-out:** each participant demos their PR in 90 seconds — what the agent did well,
> and the one place your judgment was essential.

---

## Module 6 — Going further (10 min)

You've done the core loop. The rest of Kun's setup deepens it (all optional):

- **The cockpit** — WezTerm + tmux (agent status in each tab title → monitor 5–10 jobs) +
  Neovim for diff review. See [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) Phase 3.
- **Voice-first input** — OpenSuperWhisper (local Whisper, hotkey) to prompt by talking.
- **Remote continuity** — Tailscale + SSH + Mosh to attach to the same tmux from any device.
- **Reproducible machine** — Nix (nix-darwin + home-manager).
- **Team practice** — commit a shared `AGENTS.md` per repo (start from
  [workshop/AGENTS.template.md](workshop/AGENTS.template.md)); make `no-mistakes` the norm for
  AI-authored branches.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `treehouse: command not found` | Go bin dir not on `PATH`. Add `export PATH="$PATH:$(go env GOPATH)/bin"` (or `/usr/local/bin`) to your shell rc. |
| `gnhf` won't start | Run inside a **clean git repo** (`git init`, commit first). Check the agent it targets is installed & authed. |
| lavish editor won't open | It fetches on demand via `npx -y lavish-axi`; ensure Node 18+ and network access. Try `LAVISH_AXI_DEBUG=1`. |
| `git push no-mistakes` rejected | Run `no-mistakes init` in the repo first; confirm the `no-mistakes` remote exists (`git remote -v`). |
| Agent runs but ignores the plan | Your `plan.html` is under-specified. Return to Module 2 — a fresh agent should need *zero* follow-up questions. |

---

## Facilitator guide

**Prep (before the session):**
- Send participants Module 0 **a day early** — installs and first-run auth eat time. Ask them
  to arrive with a green preflight (`./workshop/setup-check.sh`).
- Have a **fallback sandbox repo** ready for anyone without a suitable project of their own.
- Pre-read one `install.sh` yourself so you can lead the "skim before you pipe" moment (0.2).

**Running it:**
- **Timebox hard.** Modules 2–4 are where people rabbit-hole. Use the Checkpoints as the gate
  to move on — "working," not "perfect."
- **Keep everyone on a *small* feature.** The most common failure is scope: a 3-hour feature
  can't complete the loop. Push people toward 30-minute changes.
- **Run the discussions.** The 💬 prompts are where the mental model actually lands; don't skip
  them to save time.
- **Demo live first.** Do Module 2's plan-and-annotate on the projector before turning them
  loose — seeing lavish once removes most confusion.

**Signals it's working:** by Module 4 people stop asking "how do I make the agent do X" and
start asking "how do I *review* what the agent did" — that shift is the whole point.

**Timing knobs:** short on time → make Module 3b (gnhf) a live demo instead of hands-on, and
merge Module 5 into a take-home. Long session → add a second full loop in Module 5 with
*parallel* worktrees so people feel the throughput.

---

## Credits

Presented by **Daniel Ekwuazi**.

Workflow and tooling by [Kun Chen (@kunchenguid)](https://github.com/kunchenguid), from
[*L8 Principal's Agentic Engineering Workflow*](https://www.youtube.com/watch?v=iQyg-KypKAA).
This workshop is an independent teaching adaptation.
