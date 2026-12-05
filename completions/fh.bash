# Bash completion for the documented fh alias.
__fh_complete() {
  local current=${COMP_WORDS[COMP_CWORD]-}
  local options candidate
  COMPREPLY=()

  if (( COMP_CWORD == 1 )); then
    options='checkout view pr prune push delete sync remote upgrade version completion'
  elif (( COMP_CWORD == 2 )); then
    case "${COMP_WORDS[1]}" in
      pr) options='checkout view' ;;
      remote) options='add delete' ;;
      completion) options='bash' ;;
      *) return 0 ;;
    esac
  else
    return 0
  fi

  while IFS= read -r candidate; do
    COMPREPLY+=("$candidate")
  done < <(compgen -W "$options" -- "$current")
}

complete -F __fh_complete fh
