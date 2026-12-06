#!/usr/bin/env zsh
zero_zero="/Users/henryblair"; zero="${zero_zero}/Documents"; docs="${zero}"; Docs="${zero}"; dl="${zero_zero}/Downloads"; dwnlds=${dl};  dwnld=${dl}; Downloads=${dl}; downloads=${dl};
site="${zero}/henryblair.online";
one="/Library/Informatics"; 
ones="/Users/henryblair/Library/Application Support/BBEdit/Scripts"
zr="${one}/Zsh_repo"; 
two="${one}/Scripts"; 
three="${one}/Projects"; 
four="${three}/uw_new_new"; config_basedir="$four/.config"
five="${zero}/Maimo_Work"; 
six="${zero}/henryblair.online"; rh="${six}"; research_hub="${six}"; 
seven="${dwnlds}/.1"; 
eight='/Users/henryblair/Library/Application Support/Anki2/User 1/collection.media'; 
cpath() {
  local p="${1:-.}"
  printf '%s' "$(cd "$(dirname "$p")" && pwd)/$(basename "$p")" | pbcopy
}
ozp(){
  local -a files=( "${ZSH_PARTS[@]}" file.zshrc )
  local base="https://github.com/beardedbaby1010/Zsh" numb ; local -i i
  for (( i=1; i<=$#files; i++ )); do
    printf "${blue}${_b}  %d) ${_bo}${_t}%s${reset}\n" $i "$files[i]"
  done
  echo ""
  printf "${blue}${_b}  z) ${_bo}${_t}%-13s%s${reset}\n" "Zsh repo"     "$base"
  printf "${blue}${_b}  s) ${_bo}${_t}%-13s%s${reset}\n" "Scripts repo" "${base%/*}/Scripts"
  printf "${reset}${orange}${bold}Selection: ${_bo}${_t}"
  read "numb?${c[21]}" ; echo "${reset}"
  case $numb in
    (<->)   (( numb >= 1 && numb <= $#files )) || return 0
            code_ci -l "$base/blob/main/$files[numb]" ;;
    ([Zz]*) code_ci -l "$base" ;;
    ([Ss]*) code_ci -l "${base%/*}/Scripts" ;;
    (*)     return 0 ;;
  esac
  sleep 0.5 && CH
}
# _ozp_files(){ reply=( "${ZSH_PARTS[@]}" file.zshrc ) }
# _part_pick(){
#   local -a files ; local -i i=0 ; local p n
#   _ozp_files ; files=( $reply ) ; reply=()
#   for p in "${files[@]}"; do
#     printf '%s%2d)%s %s%s%s\n' "${c[309]}" $i "${c[21]}" "${c[534]}" "$p" "${c[21]}"
#     (( i++ ))
#   done
#   print
#   printf '%s  z)%s %-13s%s%s%s\n' "${c[309]}" "${c[21]}" "Zsh repo"     "${c[534]}" "$GH_REPOS[z]" "${c[21]}"
#   printf '%s  s)%s %-13s%s%s%s\n' "${c[309]}" "${c[21]}" "Scripts repo" "${c[534]}" "$GH_REPOS[s]" "${c[21]}"
#   read "n?${c[309]}part #: ${c[21]}"
#   case $n in
#     <->) (( n < $#files )) && reply=( "${files[n+1]}" ) ;;
#     z|s) reply=( "@$GH_REPOS[$n]" ) ;;      # "@" marks a repo URL, not a file
#   esac
# }
# ozp(){
#   setopt localoptions extendedglob
#   local base="$GH_REPOS[z]" p t
#   local -a m=() L files ; local -i i n hit=0
#   _ozp_files ; files=( $reply )
# 
#   case $1 in                                # ozp -z / ozp -s → open repo home
#     -z|-s) code_ci -l "$GH_REPOS[${1#-}]"; sleep 0.5 && CH; return ;;
#   esac
# 
#   if (( ! $# )); then
#     _part_pick
#     case $reply[1] in
#       @*) code_ci -l "${reply[1]#@}"; sleep 0.5 && CH; return ;;   # z / s → repo URL
#       ?*) m=( $reply ) ;;                                          # a file was picked
#       *)  return 0 ;;                                              # Enter, bad number, anything else
#     esac
#   else
#     p=$1 t=$2; m=( ${(M)files:#*${p}*} )
#   fi
#   (( $#m )) || { print -u2 "ozp: no part matches: $1"; return 1 }
# 
#   if [[ -z $t ]]; then
#     for p in "${(u)m[@]}"; do code_ci -l "$base/edit/main/$p"; done
#     sleep 0.5 && CH; return
#   fi
#   local fn_pre='[[:space:]]#(function[[:space:]]##)#' fn_post='[[:space:]]#\(\)*'
#   local al_pre='*alias[[:space:]]##(-[a-zA-Z]##[[:space:]]##)#'
#   for p in "${(u)m[@]}"; do
#     L=( "${(@f)$(gh api -H 'Accept: application/vnd.github.raw+json' "/repos/beardedbaby1010/zsh/contents/$p?ref=main")}" )
#     n=0
#     for (( i=1; i<=$#L; i++ )); do
#       [[ $L[i] == ${~fn_pre}${(b)t}${~fn_post} ]] && { n=i; break }
#     done
#     if (( ! n )); then for (( i=1; i<=$#L; i++ )); do
#       [[ $L[i] == ${~al_pre}${(b)t}=* ]] && { n=i; break }
#     done; fi
#     if (( ! n )); then for (( i=1; i<=$#L; i++ )); do
#       [[ $L[i] == *${(b)t}* ]] && { n=i; break }
#     done; fi
#     (( n )) || continue
#     print -P -- "%F{75}$p%f:%F{222}$n%f  ${L[n]##[[:space:]]#}"
#     code_ci -l "$base/blob/main/$p#L$n"; hit=1
#   done
#   (( hit )) || { print -u2 "ozp: '$t' not found in: ${(j:, :)m}"; return 1 }
#   sleep 0.5 && CH
# }
szp(){
  local -a m=() ; local p
  for p in "$@"; do m+=( ${(M)ZSH_PARTS:#*${p}*} ); done
  (( $#m )) || { print -u2 "szp: no part matches: $*"; return 1 }
  gh_src_all "${(u)m[@]}"
}
folders(){
  debug zero_zero
  printf "${c[309]}\$zero:           ${c[534]}${zero}\n"
  printf "${c[309]}\$docs:           ${c[534]}${docs}\n"
  printf "${c[309]}\$Docs:           ${c[534]}${Docs}\n"
  printf "${c[309]}\$dl:             ${c[534]}${dl}\n"
  printf "${c[309]}\$dwnlds:         ${c[534]}${dwnlds}\n"
  printf "${c[309]}\$dwnld:          ${c[534]}${dwnld}\n"
  printf "${c[309]}\$Downloads:      ${c[534]}${Downloads}\n"
  printf "${c[309]}\$downloads:      ${c[534]}${downloads}\n"
  printf "${c[309]}\$ones:           ${c[534]}${ones}\n"
  printf "${c[309]}\$one:            ${c[534]}${one}\n"
  printf "${c[309]}\$two:            ${c[534]}${two}\n"
  printf "${c[309]}\$three:          ${c[534]}${three}\n"
  printf "${c[309]}\$four:           ${c[534]}${four}\n"
  printf "${c[309]}\$config_basedir: ${c[534]}${config_basedir}\n"
  printf "${c[309]}\$five:           ${c[534]}${five}\n"
  printf "${c[309]}\$six:            ${c[534]}${six}\n"
  printf "${c[309]}\$rh:             ${c[534]}${six}\n"
  printf "${c[309]}\$research_hub:   ${c[534]}${six}\n"
  printf "${c[309]}\$seven:          ${c[534]}${seven}\n"
  printf "${c[309]}\$eight:          ${c[534]}${eight}\n"
}
.kt(){
  open -a terminal && source <(gh api -H "Accept: application/vnd.github.raw+json" "/repos/beardedbaby1010/zsh/contents/file.zshrc?ref=main") && CH
}
esf="https://github.com/beardedbaby1010/zsh/edit/main/file.zshrc"; sf="https://github.com/beardedbaby1010/zsh/blob/main/file.zshrc"; src_file="${sf}"
ozz(){ code_ci -l "${esf}" && sleep 0.5 && CH ; }
# other
export PATH="$HOME/.composio:$PATH"
alias .h="cd ${zero} && CH"
typeset -gA CLR
setopt interactivecomments
export PATH="$HOME/Library/Python/$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')/bin:$PATH"
# unalias gci 2>/dev/null


zcheck(){
  : <<'ABOUT'
  zcheck [-l] [file]   — find the top-level function that forgot its "}"
  `zsh -n` only ever says   parse error near `\n'   at the LAST line of the
  file, because one unclosed { swallows everything after it. zcheck tells you
  WHICH function actually went unclosed.
  How: your house style is one top-level function per column-0 `name(){`,
  closed by a `}` in column 0. Two column-0 openers with no closer between them
  means the first one never closed. Heredoc bodies are skipped, so the python /
  perl / JS blocks (full of stray braces) don't confuse it.
  A line only counts as a real heredoc opener if the tag is the LAST thing on
  the line (optionally followed by trailing whitespace) — this is true of every
  genuine `<<TAG`/`<<'TAG'` redirect in your files, and false for any line that
  merely mentions "<<TAG" as text inside a longer quoted string or comment.
  Usage
    zcheck                    # $zero/source_file.zshrc
    zcheck file.zshrc
    zcheck -l file.zshrc      # also list every top-level function + line no.
  Exit status is 1 when something is unclosed, so it chains:  zcheck && szz
ABOUT
  emulate -L zsh
  local list=0 f="" a
  for a in "$@"; do
    case $a in
      -l|--list) list=1 ;;
      -h|--help) print -r -- 'usage: zcheck [-l] [file]'; return 0 ;;
      -*) print -u2 -r -- "zcheck: unknown option: $a"; return 2 ;;
      *)  f=$a ;;
    esac
  done
  f=${f:-${zero:-$HOME/Documents}/source_file.zshrc}
  [[ -r $f ]] || { print -u2 -r -- "zcheck: cannot read: $f"; return 2 }
  ZC_LIST=$list command perl -ne '
    BEGIN { $bad = 0; $n = 0; $list = $ENV{ZC_LIST}; }
    # inside a heredoc body: skip until the terminator sits alone on a line
    if (defined $tag) { undef $tag if /^[ \t]*\Q$tag\E[ \t]*$/; next }
    # a real heredoc tag is the LAST token on its line; text that merely
    # mentions "<<TAG" mid-string (inside quoted data, comments, docs) has
    # more content after it and is correctly ignored
    $tag = $1 if /(?<!<)<<-?(?!<)[ \t]*(?:["\x27])?(\w+)(?:["\x27])?[ \t]*$/;
    my $net = (tr/{//) - (tr/}//);
    if (/^([A-Za-z_.][\w.]*)[ \t]*\(\)[ \t]*\{/) {
      my $name = $1;
      $n++;
      printf "   line %-6d %s()\n", $., $name if $list;
      if (defined $open) {
        printf "!! line %-6d %s()  is never closed  ->  %s() opens at line %d\n",
               $ol, $open, $name, $.;
        $bad++;
        undef $open;                       # report once, then keep scanning
      }
      ($open, $ol) = ($name, $.) if $net > 0;
    } elsif (/^\}/) {
      undef $open;
    }
    END {
      if (defined $open) {
        printf "!! line %-6d %s()  is never closed  (runs to end of file)\n",
               $ol, $open;
        $bad++;
      }
      printf "\n%s   [%d top-level functions, %d lines]\n",
             $bad ? "$bad unclosed function(s) — add the missing }"
                  : "braces balanced at top level.", $n, $.;
      exit($bad ? 1 : 0);
    }
  ' -- "$f"
}
[[ -r ~/.secrets.zsh ]] && source ~/.secrets.zsh
