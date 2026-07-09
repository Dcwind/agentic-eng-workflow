#!/usr/bin/env bash
# Preflight check for the Agentic Engineering Workflow workshop.
# Read-only: it inspects your environment and prints hints. It installs nothing.
set -u

bold=$(printf '\033[1m'); dim=$(printf '\033[2m'); reset=$(printf '\033[0m')
green=$(printf '\033[32m'); red=$(printf '\033[31m'); yellow=$(printf '\033[33m')

ok=0; missing_required=0

row() { # name  status(0/1)  required(req/opt)  hint
  local name="$1" found="$2" req="$3" hint="$4"
  if [ "$found" -eq 0 ]; then
    printf "  ${green}✅ %-14s${reset} %s\n" "$name" "$dim$hint$reset"
    ok=$((ok+1))
  elif [ "$req" = "req" ]; then
    printf "  ${red}❌ %-14s${reset} %s\n" "$name" "$hint"
    missing_required=$((missing_required+1))
  else
    printf "  ${yellow}➖ %-14s${reset} %s\n" "$name" "$dim(optional) $hint$reset"
  fi
}

have() { command -v "$1" >/dev/null 2>&1; }
ver()  { "$@" 2>/dev/null | head -1; }

echo
echo "${bold}Agentic Engineering Workflow — preflight check${reset}"
echo "${dim}Green on git, Node, Go and one agent = ready.${reset}"
echo
echo "${bold}Runtimes${reset}"
have git  && row "git"  0 req "$(ver git --version)"                 || row "git"  1 req "install: brew install git"
have node && row "node" 0 req "$(ver node -v)  (need 18+)"           || row "node" 1 req "install: brew install node"
have npm  && row "npm"  0 req "$(ver npm -v)"                        || row "npm"  1 req "comes with node"
have go   && row "go"   0 req "$(ver go version)  (treehouse needs it)" || row "go" 1 req "install: brew install go"

echo
echo "${bold}Agents${reset} ${dim}(at least one required)${reset}"
agent_found=1
for a in claude opencode codex copilot rovodev pi; do
  if have "$a"; then row "$a" 0 opt "$(ver "$a" --version 2>/dev/null || echo present)"; agent_found=0; fi
done
[ "$agent_found" -ne 0 ] && { row "an agent CLI" 1 req "install one: Claude Code, or 'brew install sst/tap/opencode'"; missing_required=$((missing_required+1)); }

echo
echo "${bold}Workshop tools${reset} ${dim}(installed in Module 0.3)${reset}"
have gnhf        && row "gnhf"        0 opt "$(ver gnhf --version)"      || row "gnhf"        1 opt "npm install -g gnhf"
have treehouse   && row "treehouse"   0 opt "$(ver treehouse --version 2>/dev/null || echo present)" || row "treehouse" 1 opt "curl -fsSL https://kunchenguid.github.io/treehouse/install.sh | sh"
have no-mistakes && row "no-mistakes" 0 opt "present"                   || row "no-mistakes" 1 opt "curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | sh"
row "lavish" 0 opt "fetched on demand via npx (no install needed)"

echo
echo "${bold}Nice to have${reset}"
have tmux && row "tmux" 0 opt "$(ver tmux -V)" || row "tmux" 1 opt "cockpit only: brew install tmux"

echo
if [ "$missing_required" -eq 0 ]; then
  echo "${green}${bold}Ready.${reset} $ok checks passed. Proceed to Module 1."
else
  echo "${red}${bold}Not ready:${reset} $missing_required required item(s) missing above. Install them, then re-run."
  exit 1
fi
