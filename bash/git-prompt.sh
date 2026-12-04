__link() {   # $1 = url, $2 = текст
  if [ -n "$1" ]; then printf '\e]8;;%s\a%s\e]8;;\a' "$1" "$2"
  else printf '%s' "$2"; fi
}

__git_line() {
  local b base p="" behind ahead sync words=() w

  b=$(git branch --show-current 2>/dev/null) || return
  [ -z "$b" ] && b=$(git rev-parse --short HEAD)

  base=$(git config --get remote.origin.url | sed -E \
    's#^ssh://([^@]+@)?([^/:]+)(:[0-9]+)?/#https://\2/#; s#^[^@/]+@([^:]+):#https://\1/#; s#\.git$##')
  [[ $base == http* ]] || base=
  [[ $base == *gitlab* ]] && p=/-

  git diff --cached --quiet || words+=(staged)
  git diff --quiet || words+=(modified)

  read -r behind ahead < <(git rev-list --left-right --count '@{u}...HEAD' 2>/dev/null)
  if [ -n "$behind" ]; then
    sync=synced
    (( ahead ))  && sync=ahead
    (( behind )) && sync=behind
    (( ahead && behind )) && sync=diverged
    words+=("$sync")
  fi

  printf '\n\e[1;35m[git: '
  __link "${base:+$base$p/tree/$b}" "$b"
  for w in "${words[@]}"; do
    printf ', '
    case $w in
      behind|diverged) __link "${base:+$base$p/compare/$(git merge-base HEAD '@{u}')...$b}" "$w" ;;
      *) printf '%s' "$w" ;;
    esac
  done
  printf ']\e[0m'
}

