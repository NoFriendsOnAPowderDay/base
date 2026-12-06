#!/usr/bin/env zsh
# file.zshrc — loader. Fetches every part in parallel, sources them in order.
typeset -ga ZSH_PARTS=(
     _zer.zsh
     _one.zsh
     _sev.zsh
     _two.zsh
     _thr.zsh
     _fiv.zsh
     _fou.zsh
     _six.zsh
   )
# gh_src_all part [part ...] — fetch all at once, then syntax-check and source in order.
# No `emulate -L` here on purpose: it would undo any setopt the parts make.
gh_src_all(){
  local _g_base="/repos/NoFriendsOnAPowderDay/base/contents" _g_ref=${GH_SRC_REF:-main}
  local _g_tmp _g_f _g_rc=0
  local -i _g_i=0
  _g_tmp=$(mktemp -d /tmp/gh_src_all.XXXXXX) || return 1
  (   # subshell = no job-control noise from the & jobs
    for _g_f in "$@"; do
      (( _g_i++ ))
      command gh api -H "Accept: application/vnd.github.raw+json" \
        "$_g_base/$_g_f?ref=$_g_ref" > "$_g_tmp/$_g_i" 2> "$_g_tmp/$_g_i.err" &
    done
    wait
  )
  _g_i=0
  for _g_f in "$@"; do
    (( _g_i++ ))
    if [[ ! -s $_g_tmp/$_g_i ]]; then
      print -u2 -r -- "gh_src_all: fetch failed: $_g_f  $(<$_g_tmp/$_g_i.err)"
      _g_rc=1; continue
    fi
    if (( ${GH_SRC_CHECK:-1} )) && ! zsh -n "$_g_tmp/$_g_i" 2>/dev/null; then
      print -u2 -r -- "gh_src_all: syntax error in $_g_f — skipped:"
      zsh -n "$_g_tmp/$_g_i" 2>&1 | sed "s|$_g_tmp/$_g_i|$_g_f|" >&2
      _g_rc=1; continue
    fi
    source "$_g_tmp/$_g_i" || { print -u2 -r -- "gh_src_all: $_g_f returned nonzero"; _g_rc=1 }
  done
  rm -rf "$_g_tmp"
  return $_g_rc
}
gh_src(){ gh_src_all "$@" ; }          # single file, same checks
szz(){ gh_src file.zshrc && CH ; }      # reload everything
szp(){                                  # reload matching parts:  szp video  /  szp colors core
  local -a m=() ; local p
  for p in "$@"; do m+=( ${(M)ZSH_PARTS:#*${p}*} ); done
  (( $#m )) || { print -u2 "szp: no part matches: $*"; return 1 }
  gh_src_all "${(u)m[@]}"
}
gh_src_all "${ZSH_PARTS[@]}"

cloner() {
  local repo="${1:-zsh}";  local dest="${2:-clone}"; local cong="${dest}/Conglomerate.zsh"; mkdir -p "${dest}"; touch ${cong}
  _process_files() {
    printf '#!/usr/bin/env zsh' > ${cong} && printf "\n# Conglomerated Script Generated on $(date)" >> "${cong}"
    for f in "${dest}"/**/*.(zshrc|zsh|sh|py)(N.); do
      if [[ $f == ${cong} ]]; 
        then echo "Skipping src file."; 
        else echo "Copying ${f:t} to ${cong:t}" && printf "\n# ════════════════════════════════════════════════════════════════════════════════════ \n# File: ${f:t} \n# ──────────────────────────────────────────────────────────────────────────────────── \n\n" >> "${cong}" && cat "${f}" >> "${cong}"
      fi
    done
  }
  if (( $# == 0 )); then
    gh repo clone beardedbaby1010/Zsh "${indv}/Zsh"
    gh repo clone beardedbaby1010/Scripts "${indv}/Scripts"
    _process_files
  elif (( $# == 1 )); then
    gh repo clone "beardedbaby1010/${1}" "${indv}/${1}" && _process_files
  elif (( $# == 2 )); then
    gh repo clone "beardedbaby1010/${repo}" "${indv}/${repo}" && _process_files
  fi
  if [[ -f "${cong}" ]]; then open "${cong}"; else echo "Error: Conglomerate file was not created."; fi
}
