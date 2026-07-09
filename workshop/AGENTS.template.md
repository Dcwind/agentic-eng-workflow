# AGENTS.md

<!--
  Drop this in a repo root as AGENTS.md, then symlink CLAUDE.md -> AGENTS.md
  so Claude Code and OpenCode share one source of truth:
      ln -s AGENTS.md CLAUDE.md
  Fill every < ... > below. Agents (and the no-mistakes gate) read this to know
  how to run, validate, and stay inside your project's guardrails.
-->

## What this project is
<One or two sentences: what it does, who uses it, the tech stack.>

## How to run / exercise the app
- Install deps: `<e.g. npm install / uv sync / go mod download>`
- Dev server: `<e.g. npm run dev — serves at http://localhost:3000>`
- Entry points: `<key files or routes an agent should start from>`

## How to validate a change  (the no-mistakes gate runs these)
- Tests:      `<e.g. npm test>`
- Typecheck:  `<e.g. npm run typecheck>`
- Lint:       `<e.g. npm run lint>`
- Build:      `<e.g. npm run build>`
- E2E (if any): `<e.g. npm run e2e>`
> A change is not "done" until these pass. Fix failures; don't work around them.

## Conventions
- Naming: `<file / component / test naming rules>`
- Structure: `<where new code goes — features/, packages/, etc.>`
- Style: `<formatter + any rules beyond it>`
- Commits: `<e.g. Conventional Commits; one logical change per commit>`

## Constraints — do NOT
- `<paths/systems agents must not touch — auth, migrations, generated files, infra>`
- `<dependencies that must not be added without approval>`
- `<anything that needs a human decision — pricing, copy, data model, public API>`

## Escalate to a human when
- The change involves a **product decision** (UX, copy, pricing, data retention).
- A test must change **behavior**, not just accommodate a refactor.
- You're unsure whether something is in the "do NOT" list above.
