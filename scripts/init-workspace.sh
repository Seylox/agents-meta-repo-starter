#!/usr/bin/env bash
# init-workspace.sh - Bootstrap or sync Level 0 routing files for the workspace.
#
# The workspace root is the parent folder of this repo. The script never writes
# inside the repo; it writes the three Level 0 files next to it.
#
# Modes:
#   init     create workspace.local.yml and AGENTS.md at the workspace root
#            (errors if either already exists). Takes the team from --team, or
#            asks for it in a terminal. Without a terminal and without --team it
#            refuses rather than guess: an agent has to ask the user and pass
#            the answer. Creates CLAUDE.md if missing and prints next steps.
#   sync     refresh active domain list and verify paths; preserves local_notes
#            and the team from existing workspace.local.yml unless --team is
#            given. Creates CLAUDE.md if missing.
#   verify   diff-only; exits non-zero on drift or on an @-include that does
#            not resolve anywhere in the chain; no writes
#   --render print a flattened view of L0 with the whole @-include chain inlined
#
# Reads:
#   <repo>/workspace.yml                 (canonical registry of domains, teams, unrouted repos)
#   workspace filesystem                 (to detect active domains via marker_paths)
#   <workspace-root>/workspace.local.yml (existing team and local_notes, on sync)
#
# Writes:
#   <workspace-root>/workspace.local.yml
#   <workspace-root>/AGENTS.md
#   <workspace-root>/CLAUDE.md           (only if missing; never overwritten)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
META_REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE="$(cd "$META_REPO/.." && pwd)"

WORKSPACE_YML="$META_REPO/workspace.yml"
LOCAL_YML="$WORKSPACE/workspace.local.yml"
L0_AGENTS="$WORKSPACE/AGENTS.md"
L0_CLAUDE="$WORKSPACE/CLAUDE.md"

if ! command -v yq &>/dev/null; then
  echo "error: yq is required (brew install yq, or see https://github.com/mikefarah/yq)" >&2
  exit 1
fi

usage() {
  echo "Usage: $0 {init|sync|verify|--render} [--team <key>|--team none]" >&2
  exit 2
}

mode="${1:-}"
[[ -z "$mode" ]] && usage
shift
TEAM_ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --team)
      [[ $# -ge 2 ]] || { echo "error: --team needs a value (a key from workspace.yml, or none)" >&2; exit 2; }
      TEAM_ARG="$2"; shift 2 ;;
    --team=*) TEAM_ARG="${1#--team=}"; shift ;;
    *) usage ;;
  esac
done

# --- repo folder name check ---
# Every workspace-relative path in workspace.yml and every @-include the script
# writes into L0 starts with the repo folder name. If the clone has a different
# name, the includes would point nowhere. Fail early instead of generating a
# broken L0. (L0 sits at the workspace root, so its includes are workspace-
# relative. Every deeper @-include is resolved relative to the file that
# contains it; see walk_includes below.)

EXPECTED_DIR="$(yq -r '.meta_repo.dir_name' "$WORKSPACE_YML")"
ACTUAL_DIR="$(basename "$META_REPO")"
if [[ "$EXPECTED_DIR" != "$ACTUAL_DIR" ]]; then
  echo "error: this repo must be cloned as '$EXPECTED_DIR' (found '$ACTUAL_DIR')." >&2
  echo "       Rename the folder, or change meta_repo.dir_name and every routing_path in workspace.yml." >&2
  exit 1
fi

# --- workspace.yml accessors ---

domain_keys() {
  yq -r '.domains | keys | .[]' "$WORKSPACE_YML"
}

domain_routing_path() {
  yq -r ".domains.$1.routing_path" "$WORKSPACE_YML"
}

domain_marker_paths() {
  yq -r ".domains.$1.marker_paths[]" "$WORKSPACE_YML"
}

team_keys() {
  yq -r '.teams | keys | .[]' "$WORKSPACE_YML" 2>/dev/null || true
}

team_routing_path() {
  yq -r ".teams.$1.routing_path" "$WORKSPACE_YML"
}

unrouted_keys() {
  yq -r '.unrouted_repos.repos | keys | .[]' "$WORKSPACE_YML" 2>/dev/null || true
}

unrouted_path() {
  yq -r ".unrouted_repos.repos.\"$1\".path" "$WORKSPACE_YML"
}

# --- detection ---

# A domain is active if any of its marker_paths exists as a non-empty directory.
domain_is_active() {
  local key marker
  key="$1"
  while IFS= read -r marker; do
    [[ -z "$marker" ]] && continue
    if [[ -d "$WORKSPACE/$marker" ]] && [[ -n "$(ls -A "$WORKSPACE/$marker" 2>/dev/null)" ]]; then
      return 0
    fi
  done < <(domain_marker_paths "$key")
  return 1
}

active_domains_yaml() {
  local key path any=0
  for key in $(domain_keys); do
    if domain_is_active "$key"; then
      path=$(domain_routing_path "$key")
      printf '  %s:\n    routing_path: "%s"\n' "$key" "$path"
      any=1
    fi
  done
  if [[ $any -eq 0 ]]; then
    printf '  {}\n'
  fi
}

cloned_unrouted_yaml() {
  local key path any=0
  for key in $(unrouted_keys); do
    path=$(unrouted_path "$key")
    if [[ -d "$WORKSPACE/$path" ]]; then
      printf '  %s:\n    path: "%s"\n' "$key" "$path"
      any=1
    fi
  done
  if [[ $any -eq 0 ]]; then
    printf '  {}\n'
  fi
}

# --- team handling ---

read_existing_team() {
  if [[ -f "$LOCAL_YML" ]] && yq -e '.team' "$LOCAL_YML" &>/dev/null; then
    local t
    t=$(yq -r '.team' "$LOCAL_YML")
    [[ "$t" == "null" ]] && t=""
    echo "$t"
  fi
}

# The team is a decision, not a detection. --team wins; a terminal gets a
# prompt; no terminal and no flag is an error, so an agent running this cannot
# end up with team: none by accident. It has to ask the user and pass the answer.
prompt_team() {
  local available choice
  available=$(team_keys | tr '\n' ' ')
  if [[ -n "$TEAM_ARG" ]]; then
    require_known_team "$TEAM_ARG"
    echo "$TEAM_ARG"
    return
  fi
  if [[ -z "$available" ]]; then
    echo "none"
    return
  fi
  if [[ ! -t 0 ]]; then
    echo "error: no terminal to ask which team you are on." >&2
    echo "       Registered teams: $available(or none)." >&2
    echo "       Ask the user, then run: $0 $mode --team <key>   (or --team none)" >&2
    exit 2
  fi
  echo "Available teams: $available(or 'none')" >&2
  read -r -p "Which team are you on? [none]: " choice
  choice="${choice:-none}"
  echo "$choice"
}

# Strict: a team given on the command line must exist in workspace.yml.
require_known_team() {
  local t="$1"
  [[ "$t" == "none" ]] && return 0
  for k in $(team_keys); do
    [[ "$k" == "$t" ]] && return 0
  done
  echo "error: team '$t' is not declared in workspace.yml under 'teams:' (registered: $(team_keys | tr '\n' ' ')or none)" >&2
  exit 1
}

# Lenient: a team read back from workspace.local.yml only warns, so sync and
# verify keep working on a hand-edited file.
validate_team() {
  local t="$1"
  [[ "$t" == "none" || -z "$t" ]] && return 0
  for k in $(team_keys); do
    [[ "$k" == "$t" ]] && return 0
  done
  echo "warning: team '$t' is not declared in workspace.yml under 'teams:'" >&2
  return 1
}

# --- L0 generation ---

agents_md_includes() {
  local key path section team
  echo "@workspace.local.yml"
  echo "@$EXPECTED_DIR/AGENTS.md"
  echo "@$EXPECTED_DIR/templates/org-rules.md"
  for key in $(domain_keys); do
    if domain_is_active "$key"; then
      path=$(domain_routing_path "$key")
      section="$path/templates/general-section.md"
      if [[ -f "$WORKSPACE/$section" ]]; then
        echo "@$section"
      fi
    fi
  done
  team="$1"
  if [[ -n "$team" && "$team" != "none" ]]; then
    path=$(team_routing_path "$team")
    section="$path/templates/general-section.md"
    if [[ -f "$WORKSPACE/$section" ]]; then
      echo "@$section"
    fi
  fi
}

extract_local_notes() {
  if [[ -f "$LOCAL_YML" ]] && yq -e '.local_notes' "$LOCAL_YML" &>/dev/null; then
    yq -r '.local_notes' "$LOCAL_YML"
  else
    echo "# Free-form notes preserved across syncs."
  fi
}

generate_local_yml() {
  local team="$1"
  local notes
  notes=$(extract_local_notes)
  cat <<YAML
# Generated by $EXPECTED_DIR/scripts/init-workspace.sh
# Paths are workspace-root-relative.
# Edit 'team' and 'local_notes' freely; other sections are managed by the script.

level_1:
  path: "$EXPECTED_DIR"

active_domains:
$(active_domains_yaml)
team: ${team:-none}

unrouted:
$(cloned_unrouted_yaml)
local_notes: |
$(echo "$notes" | sed 's/^/  /')
YAML
}

generate_agents_md() {
  local team="$1"
  cat <<MD
# Handback Workspace (Level 0)

Generated by $EXPECTED_DIR/scripts/init-workspace.sh.
Local workspace shape (active domains, team, unrouted repos) is in workspace.local.yml.
Routing rules and org-wide guidance are in Level 1 ($EXPECTED_DIR).

MD
  agents_md_includes "$team"
}

# Claude Code reads CLAUDE.md, not AGENTS.md; the redirect makes it load L0.
ensure_claude_md() {
  if [[ ! -f "$L0_CLAUDE" ]]; then
    echo "@AGENTS.md" > "$L0_CLAUDE"
    echo "wrote $L0_CLAUDE"
  fi
}

print_next_steps() {
  cat <<TXT

Next steps:
  1. Turn off per-machine agent memory (for Claude Code: "autoMemoryEnabled": false in ~/.claude/settings.json)
  2. Clone the repos you work on (see $EXPECTED_DIR/domains/<name>/workflows/workspace-setup.md),
     then run: bash $EXPECTED_DIR/scripts/init-workspace.sh sync
  3. Start agent sessions from $WORKSPACE

New here? Read $EXPECTED_DIR/ONBOARDING.md for prerequisites, usage, and a first-week checklist.
TXT
}

# --- @-include chain ---
# The agent harness resolves an @-include relative to the file that contains
# it, not to the workspace root, and drops a path that does not resolve without
# a warning. L0 is at the workspace root, so its includes read as workspace-
# relative; a general-section one level down has to write ../../../ to reach
# templates/patterns/. walk_includes follows the chain the way the harness
# does, to a depth of five, and reports what the harness would drop.
INCLUDE_MAX_DEPTH=5

# walk_includes <file> <depth> <mode>
#   render: print the file with every @-include inlined, recursively
#   check:  print one line per @-include that does not resolve; no content
walk_includes() {
  local file="$1" depth="$2" mode="$3"
  local dir line path target tdir
  dir="$(dirname "$file")"
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ ^@(.+)$ ]]; then
      path="${BASH_REMATCH[1]}"
      if tdir="$(cd "$dir/$(dirname "$path")" 2>/dev/null && pwd)"; then
        target="$tdir/$(basename "$path")"
      else
        target="$dir/$path"
      fi
      if [[ ! -f "$target" ]]; then
        if [[ "$mode" == "render" ]]; then
          echo "<!-- MISSING @-include $path (in ${file#"$WORKSPACE"/}, resolves to ${target#"$WORKSPACE"/}) -->"
        else
          echo "unresolved @-include $path in ${file#"$WORKSPACE"/}"
        fi
      elif [[ $depth -ge $INCLUDE_MAX_DEPTH ]]; then
        if [[ "$mode" == "render" ]]; then
          echo "<!-- SKIPPED @-include $path (in ${file#"$WORKSPACE"/}, deeper than $INCLUDE_MAX_DEPTH) -->"
        else
          echo "@-include $path in ${file#"$WORKSPACE"/} is deeper than $INCLUDE_MAX_DEPTH and will not load"
        fi
      elif [[ "$mode" == "render" ]]; then
        echo
        echo "<!-- BEGIN @-include $path (${target#"$WORKSPACE"/}) -->"
        walk_includes "$target" $((depth + 1)) render
        echo "<!-- END @-include $path -->"
        echo
      else
        walk_includes "$target" $((depth + 1)) check
      fi
    elif [[ "$mode" == "render" ]]; then
      echo "$line"
    fi
  done < "$file"
}

render_flattened() {
  if [[ ! -f "$L0_AGENTS" ]]; then
    echo "error: $L0_AGENTS does not exist; run 'init' first." >&2
    exit 1
  fi
  walk_includes "$L0_AGENTS" 0 render
}

case "$mode" in
  init)
    if [[ -f "$LOCAL_YML" || -f "$L0_AGENTS" ]]; then
      echo "error: workspace.local.yml or AGENTS.md already exists at $WORKSPACE." >&2
      echo "use 'sync' to refresh in place." >&2
      exit 1
    fi
    team=$(prompt_team)
    validate_team "$team" || true
    generate_local_yml "$team" > "$LOCAL_YML"
    generate_agents_md "$team" > "$L0_AGENTS"
    echo "wrote $LOCAL_YML"
    echo "wrote $L0_AGENTS"
    ensure_claude_md
    print_next_steps
    ;;
  sync)
    if [[ -n "$TEAM_ARG" ]]; then
      require_known_team "$TEAM_ARG"
      team="$TEAM_ARG"
    else
      team=$(read_existing_team)
      [[ -z "$team" ]] && team="none"
    fi
    validate_team "$team" || true
    generate_local_yml "$team" > "$LOCAL_YML"
    generate_agents_md "$team" > "$L0_AGENTS"
    echo "synced $LOCAL_YML"
    echo "synced $L0_AGENTS"
    ensure_claude_md
    ;;
  verify)
    drift=0
    team=$(read_existing_team)
    [[ -z "$team" ]] && team="none"
    new_local=$(generate_local_yml "$team")
    new_agents=$(generate_agents_md "$team")
    if [[ ! -f "$LOCAL_YML" ]]; then
      echo "drift: $LOCAL_YML missing"
      drift=1
    elif ! diff -q <(echo "$new_local") "$LOCAL_YML" &>/dev/null; then
      echo "drift: $LOCAL_YML"
      drift=1
    fi
    if [[ ! -f "$L0_AGENTS" ]]; then
      echo "drift: $L0_AGENTS missing"
      drift=1
    elif ! diff -q <(echo "$new_agents") "$L0_AGENTS" &>/dev/null; then
      echo "drift: $L0_AGENTS"
      drift=1
    fi
    if [[ -f "$L0_AGENTS" ]]; then
      while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        echo "drift: $line"
        drift=1
      done < <(walk_includes "$L0_AGENTS" 0 check)
    fi
    if [[ ! -f "$L0_CLAUDE" ]]; then
      echo "drift: $L0_CLAUDE missing (run 'sync' to create it)"
      drift=1
    fi
    [[ $drift -eq 0 ]] && echo "no drift detected"
    exit $drift
    ;;
  --render)
    render_flattened
    ;;
  *)
    usage
    ;;
esac
