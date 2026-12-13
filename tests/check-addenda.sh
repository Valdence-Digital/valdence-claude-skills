#!/usr/bin/env bash
# Tests of ../check-addenda on fixtures built in a temporary folder. Run: bash tests/check-addenda.sh
set -uo pipefail

script="$(cd "$(dirname "$0")/.." && pwd -P)/check-addenda"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
passed=0; failed=0

# $1 description, $2 expected exit code, $3 a fixed string the output must hold ("" for none), then the command.
expect() {
  local what="$1" code="$2" needle="$3" out status
  shift 3
  out="$("$@" 2>&1)"; status=$?
  if [ "$status" -ne "$code" ]; then
    echo "FAIL $what: exit $status, expected $code"; printf '%s\n' "$out" | sed 's/^/     /'; failed=$((failed + 1)); return
  fi
  if [ -n "$needle" ] && ! printf '%s\n' "$out" | grep -qF -- "$needle"; then
    echo "FAIL $what: output lacks '$needle'"; printf '%s\n' "$out" | sed 's/^/     /'; failed=$((failed + 1)); return
  fi
  echo "ok   $what"; passed=$((passed + 1))
}

# $1 file, $2 frontmatter name, $3 addendum it reads ("" for none)
definition() {
  mkdir -p "$(dirname "$1")"
  {
    printf -- '---\nname: %s\ndescription: a test definition\n---\n\n' "$2"
    [ -z "$3" ] || printf 'Read `.claude/skill-addenda/%s.md` at the root of the project if it exists.\n' "$3"
  } > "$1"
}

# The user's skills and agents: alpha reads its addendum, beta reads none, the agent gamma (file g.md) reads its own.
user="$work/user"
definition "$user/skills/alpha/SKILL.md" alpha alpha
definition "$user/skills/beta/SKILL.md" beta ""
definition "$user/agents/g.md" gamma gamma
run() { "$script" --skills "$user/skills" --agents "$user/agents" "$@"; }

project="$work/project"
mkdir -p "$project"
expect "a project without addenda passes" 0 "nothing to check" run "$project"

mkdir -p "$project/.claude/skill-addenda"
touch "$project/.claude/skill-addenda/alpha.md" "$project/.claude/skill-addenda/gamma.md" \
      "$project/.claude/skill-addenda/README.md"
expect "addenda read by a skill and by an agent named in its frontmatter pass" 0 "gamma.md is read by the agent gamma" \
  run "$project"
expect "--list names nothing when every reader has its addendum" 0 "" run "$project" --list

rm "$project/.claude/skill-addenda/gamma.md"
expect "--list names a reader without its addendum" 0 "agent gamma reads skill-addenda/gamma.md" run "$project" --list
expect "a missing addendum is no fault" 0 "" run "$project"

touch "$project/.claude/skill-addenda/beta.md"
expect "an addendum of a skill that reads none fails" 1 "unread    beta.md" run "$project"
rm "$project/.claude/skill-addenda/beta.md"

touch "$project/.claude/skill-addenda/old-name.md"
expect "an addendum named after no skill fails" 1 "orphan    old-name.md" run "$project"
expect "the hook warns about it" 0 "orphan    old-name.md" run --hook "$project"
expect "the hook names what to do" 0 "propose to rename the file" run --hook "$project"
rm "$project/.claude/skill-addenda/old-name.md"

touch "$project/.claude/skill-addenda/notes.txt"
expect "a file that is not Markdown fails" 1 "stray     notes.txt" run "$project"
rm "$project/.claude/skill-addenda/notes.txt"

expect "the hook says nothing when all is well" 0 "" run --hook "$project"
[ -z "$(run --hook "$project")" ] && { echo "ok   the hook's output is empty"; passed=$((passed + 1)); } \
  || { echo "FAIL the hook printed something on a clean project"; failed=$((failed + 1)); }
expect "the hook reads CLAUDE_PROJECT_DIR" 0 "orphan    zeta.md" \
  env CLAUDE_PROJECT_DIR="$project" bash -c "touch '$project/.claude/skill-addenda/zeta.md'; '$script' --hook --skills '$user/skills' --agents '$user/agents'"
rm "$project/.claude/skill-addenda/zeta.md"

definition "$project/.claude/skills/delta/SKILL.md" delta delta
touch "$project/.claude/skill-addenda/delta.md"
expect "a project's own skill reads its addendum" 0 "delta.md is read by the skill delta" run "$project"

# --repo
repo="$work/repo"
definition "$repo/skills/one/SKILL.md" one one
definition "$repo/skills/two/SKILL.md" two ""
definition "$repo/agents/three.md" three three
printf '# Agents\nskill-addenda/<agent-name>.md\n' > "$repo/agents/README.md"
expect "a repository whose definitions read their own addendum passes" 0 "2 read their own addendum, 1 read none, 0 fault(s)" \
  "$script" --repo "$repo"

definition "$repo/skills/four/SKILL.md" four one
expect "a skill that reads another one's addendum fails" 1 "wrong     skill four reads skill-addenda/one.md" "$script" --repo "$repo"
rm -r "$repo/skills/four"

definition "$repo/skills/five/SKILL.md" fiv ""
expect "a skill whose frontmatter name differs from its folder fails" 1 "its frontmatter name is 'fiv'" "$script" --repo "$repo"
rm -r "$repo/skills/five"

definition "$repo/agents/six.md" sixth sixth
expect "an agent whose frontmatter name differs from its file fails" 1 "its frontmatter name is 'sixth'" "$script" --repo "$repo"
rm "$repo/agents/six.md"

printf -- '---\r\nname: seven\r\n---\r\nRead `.claude/skill-addenda/seven.md`.\r\n' > "$repo/agents/seven.md"
expect "a file with CRLF line ends is read" 0 "agent seven reads skill-addenda/seven.md" "$script" --repo "$repo"

expect "an unknown option is a usage error" 2 "unknown option" "$script" --nope
expect "a folder that does not exist is a usage error" 2 "is not a folder" "$script" "$work/missing"

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
