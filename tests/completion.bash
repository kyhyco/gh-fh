#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rmdir "$scratch/outside"; rm -f "$scratch/completion.bash"; rmdir "$scratch"' EXIT
mkdir "$scratch/outside"
cd "$scratch/outside"
export GIT_CEILING_DIRECTORIES="$scratch"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo 'Expected to run outside a Git repository' >&2
  exit 1
fi

bash "$root/gh-fh" completion bash > "$scratch/completion.bash"
bash -n "$scratch/completion.bash"

# The extension should leave any existing GitHub CLI completion in place.
complete -W 'repo pr' gh
gh_completion=$(complete -p gh)
# shellcheck source=completions/fh.bash
source "$scratch/completion.bash"
[[ $(complete -p gh) == "$gh_completion" ]]
[[ $(complete -p fh) == 'complete -F __fh_complete fh' ]]

assert_completion() {
  local expected=$1
  shift
  COMP_WORDS=(fh "$@")
  COMP_CWORD=$#
  __fh_complete
  if [[ "${COMPREPLY[*]}" != "$expected" ]]; then
    printf 'For %s: expected "%s", got "%s"\n' \
      "${COMP_WORDS[*]}" "$expected" "${COMPREPLY[*]}" >&2
    return 1
  fi
}

assert_completion 'checkout view pr prune push delete sync remote upgrade version completion' ''
assert_completion 'pr prune' pr
assert_completion 'checkout view' pr ''
assert_completion 'view' pr v
assert_completion 'add delete' remote ''
assert_completion 'delete' remote d
assert_completion 'bash' completion b
assert_completion '' nonexistent
assert_completion '' pr checkout ''

if bash "$root/gh-fh" completion unsupported > /dev/null 2>&1; then
  echo 'Expected an unsupported shell to be rejected' >&2
  exit 1
fi

printf 'Bash completion checks passed\n'
