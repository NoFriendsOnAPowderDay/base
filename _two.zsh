#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                              GitHub Tools                                ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
gh_owner="beardedbaby1010"
typeset -gA gh_repos=(
  Zsh      "${zr:-${one}/Zsh_repo}"
  Scripts  "${two}"
)
gh_clones="$HOME/.cache/gh_repos"          # any other repo gets cloned here when it's needed
_gh_usage_helper_(){
  local name="$1" how="$2"; shift 2
  local -a num=() txt=(); local -i i k
  while (( $# )); do num+=("$1"); txt+=("${(r:80:)2}"); shift 2; done
  _gh_tbl(){  # _gh_tbl k → steps 1..k-1 plain, step k blinking (k past the end = all plain)
    _printf red "\nINSTRUCTIONS FOR ${name}:"
    _printf dgrey bold "\n╔════════════════════════════════════════════════════════════════════════════════════╗"
    for (( i=1; i<=${#num}; i++ )); do
      (( i > $1 )) && break
      _printf dgrey bold "\n║ "
      if (( i == $1 )); then _printf white blink "${num[i]}"; _printf white _blo " ${txt[i]}"
      else _printf dgrey _bo "${num[i]} ${txt[i]}"; fi
      _printf dgrey bold "║"
    done
    _printf bold dgrey "\n╚════════════════════════════════════════════════════════════════════════════════════╝"
    echo
  }
  if [[ $how == quick ]]; then printf '\e[H\e[J'; _gh_tbl $(( ${#num} + 1 ))
  else for (( k=1; k<=${#num}+1; k++ )); do printf '\e[H\e[J' && _gh_tbl $k && (( k <= ${#num} )) && sleep 1.2; done; fi
#   unfunction _gh_tbl
}      # _gh_usage_helper_ name quick|slow "1." "step one" "2." "step two" …  → editor()-style table
_gh_ask_helper_(){
  if [[ $mode == dry ]]; then
    _echo dgrey "  ◦ dry run — that's the plan, nothing was changed. same command + -go does it."; return 1
  fi
  [[ $mode == go ]] && return 0
  local yn; read "yn?${c[309]}  $1 [Y/n] ${c0}"
  [[ -z $yn || $yn == [Yy]* ]] && return 0
  _echo dgrey "  nothing done."; return 1
}        # _gh_ask_helper_ "question?" → 0 = go ahead.  -dry stops here, -go never asks
_gh_flags_helper_(){
  local fn="$1" ok=" $2 " want; shift 2
  while (( $# )); do
    want=""
    case $1 in
      -h|-help|--help)          help=slow ;;
      -q)                       help=quick ;;
      -fn|-fnc|-func|-function) want=fn;      type=func; item="$2" ;;
      -f|-file)                 want=f;       type=file; item="$2" ;;
      -d|-dir)                  want=d;       type=dir;  item="$2" ;;
      -dest)                    want=dest;    dest="$2" ;;
      -into)                    want=into;    into="$2" ;;
      -in)                      want=in;      sub="${2%/}" ;;
      -out)                     want=out;     out="$2" ;;
      -alph|-top|-bottom)       want=loc;     loc="$1" ;;
      -replace)                 want=replace; replace=1 ;;
      -keep)                    want=keep;    keep=1 ;;
      -open)                    want=open;    open=1 ;;
      -dry|-n)                  mode=dry ;;
      -go|-y)                   mode=go ;;
      -*)                       _printf red "$fn: no flag called $1\n"; return 1 ;;
      *)                        left+=("$1") ;;
    esac
    if [[ -n $want ]]; then
      [[ $ok == *" $want "* ]] || { _printf red "$fn: $1 doesn't do anything in $fn\n"; return 1 }
      if [[ $want == (fn|f|d|dest|into|in|out) ]]; then
        [[ -n $2 && $2 != -* ]] || { _printf red "$fn: $1 needs a name after it\n"; return 1 }
        shift
      fi
    fi
    shift
  done
  return 0
}      # _gh_flags_helper_ fn "flags it takes" "$@" → ONE flag set for all 4 tools (fills the caller's locals + left)
_gh_repo_helper_(){
  local r="$1" k
  for k in ${(k)gh_repos}; do [[ ${r:l} == ${k:l} ]] && r=$k; done     # Zsh = zsh
  REPO=$r
  if [[ -d ${gh_repos[$r]}/.git ]]; then REPLY=${gh_repos[$r]}; return 0; fi
  gh repo view "$gh_owner/$r" >/dev/null 2>&1 || return 2
  REPLY="${gh_repos[$r]:-$gh_clones/$r}"
  [[ -d $REPLY/.git ]] && return 0
  mkdir -p "${REPLY:h}" && gh repo clone "$gh_owner/$r" "$REPLY" -- -q || { print -u2 "could not clone $r"; return 1 }
}       # _gh_repo_helper_ Zsh → REPLY = its local copy (clones it if it has to). 2 = not on github
_gh_sync_helper_(){
  local dir="$1" n
  if [[ $mode == dry ]]; then                                          # dry: only look
    git -C $dir fetch -q 2>/dev/null
    n=$(git -C $dir rev-list --count HEAD..@{u} 2>/dev/null)
    (( n )) && _echo dgrey "  your copy is $n commit(s) behind github — a real run pulls them first"
    [[ -n $(git -C $dir status --porcelain --untracked-files=no) ]] && _echo dgrey "  $dir has uncommitted edits — a real run stops until they're uploaded or restored"
    return 0
  fi
  if [[ -n $(git -C $dir status --porcelain --untracked-files=no) ]]; then
    print -u2 "$dir has edits that aren't committed yet:"
    git -C $dir status --short --untracked-files=no >&2
    _echo dgrey "  send them up:  gh_upload -dest ${REPO}     or undo one:  git -C $dir restore <file>"
    return 1
  fi
  git -C $dir pull -q --ff-only 2>/dev/null || { print -u2 "couldn't pull $dir  (git -C $dir pull --ff-only to see why)"; return 1 }
}       # _gh_sync_helper_ dir → pull github's latest first (dry: only look)
_gh_push_helper_(){
  local dir="$1" msg="$2"
  git -C $dir diff --cached --quiet && { _echo dgrey "  nothing changed — nothing to push"; return 0 }
  git -C $dir commit -q -m "$msg" || return 1
  if ! git -C $dir pull -q --rebase --autostash 2>/dev/null; then
    git -C $dir rebase --abort 2>/dev/null
    print -u2 "github has a different change to the same lines. your commit is saved on your mac."
    _echo dgrey "  fix:  cd $dir && git pull --rebase      (gh_tutorials → conflicts)"; return 1
  fi
  git -C $dir push -q 2>/dev/null || { print -u2 "push failed  (git -C $dir push to see why)"; return 1 }
  _echo green "  ✔ pushed: $msg"
}       # _gh_push_helper_ dir "message" → commit what's staged, catch up with github, push
_gh_web_helper_(){ gh api "/repos/$gh_owner/$1/contents/${2// /%20}" >/dev/null 2>&1 ; }        # _gh_web_helper_ repo path → is it on github?
_gh_url_helper_(){ REPLY="https://github.com/$gh_owner/$1/blob/main/${2// /%20}${3:+#L$3}" ; }        # _gh_url_helper_ repo path [line] → REPLY = its github link
_gh_trash_helper_(){ mv -- "$1" "$HOME/.Trash/${1:t}_$(date +%Y%m%d_%H%M%S)" && _echo dgrey "  old ${1:t} → Trash" ; }      # _gh_trash_helper_ path → ~/.Trash/name_<time> (recoverable)
_gh_newrepo_helper_(){
  local name="$1" d="$gh_clones/$1" s; shift
  [[ -e $d ]] && { print -u2 "$d already exists — pick another name"; return 1 }
  mkdir -p $d
  for s in "$@"; do if [[ -d $s ]]; then cp -R "$s"/. $d/; else cp -p "$s" $d/; fi; done
  git -C $d init -q -b main && git -C $d add -A && git -C $d commit -q -m "First commit" &&
    (cd $d && gh repo create "$gh_owner/$name" --private --source=. --push >/dev/null) ||
    { print -u2 "could not make $name on github"; return 1 }
  _echo green "  ✔ new private repo: https://github.com/$gh_owner/$name    (your copy: $d)"
}    # _gh_newrepo_helper_ name file/folder … → brand new private repo with those in it
_gh_def_helper_(){
  python3 - "$@" <<'EOF'
import re, sys
name = sys.argv[1]
# a definition starts at column 1: optional "function ", the exact name, then ()
start = re.compile(r'(?:function\s+)?' + re.escape(name) + r'\s*\(\)')
 
# heredoc bodies are text, not code: a "tmp(){" inside one is NOT a function
heredoc = re.compile(r'(?<!<)<<(-?)\s*([\'"]?)([A-Za-z_][A-Za-z0-9_]*)\2')
def heredoc_lines(lines):                     # → set of line indexes (0-based) inside heredocs
    inside, waiting = set(), []
    for i, line in enumerate(lines):
        if waiting:
            inside.add(i)
            dash, tag = waiting[0]
            if (line.lstrip("\t") if dash else line) == tag:
                waiting.pop(0)
            continue
        if not line.lstrip().startswith("#"):
            waiting += [(d == "-", t) for d, _, t in heredoc.findall(line)]
    return inside
 
def block(text):
    lines = text.splitlines()
    skip = heredoc_lines(lines)
    for s, line in enumerate(lines):
        if s not in skip and start.match(line):
            break
    else:
        return None
    depth, entered = 0, False
    for i in range(s, len(lines)):
        if i in skip:
            continue
        opens, closes = lines[i].count("{"), lines[i].count("}")
        if opens:
            entered = True
        depth += opens - closes
        if entered and depth <= 0:
            return "\n".join(lines[s:i + 1])
    return None
 
for text in sys.argv[2:]:                      # (the heredoc IS stdin, so texts come as arguments)
    found = block(text)
    if found:
        sys.stdout.write(found + "\0")
EOF
}        # _gh_def_helper_ name text1 text2 … → each name(){ … } block found, NUL-separated
_gh_func_helper_(){
  local name="$1" now k blk
  local -a hist=() found=()
  (( $+functions[$name] )) || return 1
  now=$(functions -- $name)
  zmodload zsh/parameter 2>/dev/null
  for k in ${(Onk)history}; do                                         # newest first, last 200 that mention it
    [[ ${history[$k]} == *${name}* ]] && hist+=("${history[$k]}")
    (( ${#hist} >= 200 )) && break
  done
  if (( ${#hist} )); then
    found=( "${(@0)$(_gh_def_helper_ $name "${hist[@]}")}" )
    for blk in $found; do                                              # the newest one that IS the current version
      if [[ $(zsh -fc "$blk"$'\n'"functions -- $name" 2>/dev/null) == "$now" ]]; then
        REPLY=$blk; FROM="your history (your comments + spacing kept)"; return 0
      fi
    done
  fi
  REPLY=$now; FROM="this terminal (Zsh_repo's tidied copy — no comments)"
}       # _gh_func_helper_ name → REPLY = the function as you typed it (history), else zsh's copy
_gh_spot_helper_(){
  local out
  out="$(python3 - "$1" "$2" "$3" <<'EOF'
import re, shlex, sys
file_path, name, loc = sys.argv[1:4]
try:
    with open(file_path, encoding="utf-8", errors="ignore") as f:
        lines = f.read().splitlines()
except OSError:
    sys.exit(1)                                 # zsh prints the message
while lines and not lines[-1].strip():          # trailing blank lines don't count
    lines.pop()
n = len(lines)
 
# heredoc bodies are text, not code: a "tmp(){" inside one is NOT a function
heredoc = re.compile(r'(?<!<)<<(-?)\s*([\'"]?)([A-Za-z_][A-Za-z0-9_]*)\2')
def heredoc_lines(lines):                     # → set of line indexes (0-based) inside heredocs
    inside, waiting = set(), []
    for i, line in enumerate(lines):
        if waiting:
            inside.add(i)
            dash, tag = waiting[0]
            if (line.lstrip("\t") if dash else line) == tag:
                waiting.pop(0)
            continue
        if not line.lstrip().startswith("#"):
            waiting += [(d == "-", t) for d, _, t in heredoc.findall(line)]
    return inside
skip = heredoc_lines(lines)
 
def emit(s, e, why):                            # → S=… E=… WHY=… for zsh to eval
    print(f"S={s}\nE={e}\nWHY={shlex.quote(why)}")
    sys.exit(0)
 
def end_of(i):                                  # 1-based start line → 1-based last line (counts braces)
    depth, seen = 0, False
    for k in range(i - 1, n):
        if k in skip:
            continue
        opens, closes = lines[k].count("{"), lines[k].count("}")
        if opens:
            seen = True
        depth += opens - closes
        if seen and depth <= 0:
            return k + 1
    return n
 
# only top-level functions count: the name starts at column 1 (nested helpers are indented)
me_def = re.compile(r'(?:function\s+)?' + re.escape(name) + r'\s*\(\)')
any_def = re.compile(r'(?:function\s+)?([A-Za-z_.][A-Za-z0-9_.-]*)\s*\(\)')
 
# 1. already in the file → swap the old one out
for i in range(1, n + 1):
    if i - 1 not in skip and me_def.match(lines[i - 1]):
        emit(i, end_of(i), f"replaces the old {name}() at line {i}")
 
# 2. new → where it was asked to go
if loc == "-top":
    i = 1
    while i <= n and lines[i - 1].strip():     # skip the shebang + header comments …
        i += 1
    while i <= n and not lines[i - 1].strip(): # … and the blank lines after them
        i += 1
    emit(i, i - 1, f"at the top (line {i})")
if loc == "-bottom":
    emit(n + 1, n, "at the bottom")
 
key = lambda s: re.sub(r'^[_.]+', '', s.lower())   # rdl < _rdla < rdlsrt
for i in range(1, n + 1):
    m = None if i - 1 in skip else any_def.match(lines[i - 1])
    if m and key(m.group(1)) > key(name):
        while i > 1 and lines[i - 2].lstrip().startswith("#"):   # keep that function's comment with it
            i -= 1
        emit(i, i - 1, f"alphabetically, right before {m.group(1)}() (line {i})")
emit(n + 1, n, "alphabetically — it's last, so the bottom")
EOF
)" || { print -u2 "couldn't read $1"; return 1 }
  eval "$out"
}       # _gh_spot_helper_ file name -alph|-top|-bottom → S E (lines to swap; E=S-1 means insert) + WHY
_gh_show_helper_(){
  python3 - "$1" "$2" "$3" "$4" "${c[534]}" "${c[250]}" "${c[110]}" "${c0}" <<'EOF'
import sys
file_path, s, e, text = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
grey, green, red, off = sys.argv[5:9]
with open(file_path, encoding="utf-8", errors="ignore") as f:
    lines = f.read().splitlines()
while lines and not lines[-1].strip():
    lines.pop()
new = text.rstrip("\n").split("\n")
 
for line in lines[max(s - 3, 0):s - 1]:          # 2 lines above the spot
    print(f"{grey}      {line}{off}")
for line in new[:6]:                              # the function going in (first 6 lines)
    print(f"{green}    + {line}{off}")
if len(new) > 6:
    print(f"{green}    + … {len(new) - 6} more lines{off}")
if e >= s:                                        # swapping: say what goes out
    print(f"{red}    − the old one (lines {s}–{e}){off}")
    after = e
else:
    after = s - 1
for line in lines[after:after + 2]:               # 2 lines below the spot
    print(f"{grey}      {line}{off}")
EOF
}       # _gh_show_helper_ file S E "text" → the spot, before vs after (for the plan)
_gh_write_helper_(){
  local file="$1" bak err
  if [[ $file == *.(zsh|sh|zshrc) ]] && ! err=$(zsh -n $file 2>&1); then             # already broken? say so, change nothing
    print -u2 "${file:t} already has a syntax error, before any change:"
    print -u2 "  ${err//$file/${file:t}}"
    print -u2 "fix that first (gh_tutorials → undo), then run gh_add again — nothing was changed"; return 1
  fi
  bak=$(mktemp); cp -p $file $bak
  python3 - "$file" "$2" "$3" "$4" <<'EOF' || { cp -p $bak $file; rm -f $bak; return 1 }
import sys
file_path, s, e = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
new = sys.argv[4].rstrip("\n").split("\n") if sys.argv[4].strip() else []   # (heredoc IS stdin → text is an argument; "" = cut)
with open(file_path, encoding="utf-8") as f:
    lines = f.read().splitlines()
while lines and not lines[-1].strip():
    lines.pop()
if s > len(lines):                       # bottom: one blank line, then it
    lines += [""] + new
elif e == s - 1:                         # insert: it, then one blank line
    lines[s - 1:s - 1] = new + [""]
else:                                    # swap out the old one ("" = just cut it)
    lines[s - 1:e] = new
    if not new and s - 1 < len(lines) and not lines[s - 1].strip() and (s < 2 or not lines[s - 2].strip()):
        del lines[s - 1]                     # cutting leaves no double blank line
with open(file_path, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
EOF
  if [[ $file == *.(zsh|sh|zshrc) ]] && ! zsh -n $file 2>/dev/null; then
    cp -p $bak $file; rm -f $bak; print -u2 "that broke the file's syntax — put it back the way it was"; return 1
  fi
  rm -f $bak
}      # _gh_write_helper_ file S E "text" → swap/insert ("" = cut), then zsh -n; undoes itself if it breaks
# Add new to GH
gh_add(){
  emulate -L zsh
  setopt extendedglob
  local -a _helpers=(gh_add_usage)
  {
    gh_add_usage(){
      _gh_usage_helper_ gh_add "${1:-slow}" \
        "1." "WHAT:   -fn NAME (defined in this terminal) · -f FILE · -d FOLDER" \
        "2." "REPO:   -dest Scripts  (default Zsh — a new name makes a new private repo)" \
        "3." "INTO:   -into _fou.zsh = the file a function goes in (default _thr.zsh)" \
        "4." "WHERE:  -alph (default) · -top · -bottom   ·   -in old = a folder in the repo" \
        "5." "MODE:   -dry = only show the plan · -go = do it, no question (at the end)" \
        "6." "EXTRA:  -replace = overwrite a file/folder already there · -open = browser"
      echo "${c[309]}  examples:${c0}
    gh_add -fn _rdla -dry
    gh_add -fn _rdla -go
    gh_add -fn tnx_x -dest Scripts -into tnx_master.sh -bottom -go
    gh_add -f ~/Desktop/notes.zsh -in old
    gh_add -d ~/Documents/site -dest Website            ${c[534]}# → new private repo 'Website'${c0}"
    }
    # ---- arguments: the shared flags (_gh_flags_helper_); leftovers fill in order: item, repo, file, where ----
    local type="" item="" dest="" into="" sub="" out="" loc="" mode="" help="" replace=0 keep=0 open=0 file="" rel=""
    local -a left=()
    _gh_flags_helper_ gh_add "fn f d dest into in loc replace open" "$@" || { gh_add_usage quick; return 1 }
    [[ -n $help ]] && { gh_add_usage $help; return 0 }
    set -- "${left[@]}"
    [[ -z $item ]] && { item="$1"; (( $# )) && shift }
    [[ -z $dest ]] && { dest="$1"; (( $# )) && shift }
    [[ -z $into ]] && { into="$1"; (( $# )) && shift }
    [[ -z $loc  ]] && { loc="$1";  (( $# )) && shift }
    dest="${dest:-Zsh}"; file="${sub:+$sub/}${into:-_thr.zsh}"; loc="${loc:--alph}"
    [[ -n $item ]] || { gh_add_usage quick; return 1 }
    [[ $loc == (-alph|-top|-bottom) ]] || { _printf red "gh_add: where = -alph, -top or -bottom (not '$loc')\n"; return 1 }
    if [[ -z $type ]]; then                                         # no -fnc/-f/-dir: figure it out
      if   [[ -d $item ]]; then type=dir
      elif [[ -f $item ]]; then type=file
      elif (( $+functions[$item] )); then type=func
      else _printf red "gh_add: '$item' isn't a function in this terminal, a file, or a folder\n"; return 1; fi
    fi
    # ---- the thing ----
    local text src
    if [[ $type == func ]]; then
      _gh_func_helper_ $item || { _printf red "gh_add: run (define) $item first, then: gh_add -fn $item\n"; return 1 }
      text="$REPLY"
    else
      [[ -e $item ]] || { _printf red "gh_add: can't find $item\n"; return 1 }
      src="${item:A}"
    fi
    # ---- the repo (or a new one) ----
    local dir rc tmp line target
    _gh_repo_helper_ $dest; rc=$?; dir="$REPLY"; dest="$REPO"
    if (( rc == 2 )); then
      _echo bold blue "gh_add: no repo called '$dest' on github yet"
      echo "${c[309]}  plan: ${c[23]}make private repo $gh_owner/$dest with ${${src:-$file}:t} in it${c0}"
      _gh_ask_helper_ "make it?" || return 0
      if [[ $type == func ]]; then
        tmp=$(mktemp -d); print -r -- '#!/usr/bin/env zsh'$'\n'"$text" > $tmp/$file
        _gh_newrepo_helper_ $dest $tmp/$file; rc=$?; rm -rf $tmp; return $rc
      fi
      _gh_newrepo_helper_ $dest $src; return $?
    fi
    (( rc )) && return 1
    _gh_sync_helper_ $dir || return 1
    # ---- a function: into a file ----
    if [[ $type == func ]]; then
      target="$dir/$file"
      _echo bold blue "gh_add: $item() → $dest/$file"
      if [[ ! -f $target ]]; then
        echo "${c[309]}  plan: ${c[23]}$dest has no $file yet — make it, with $item() in it${c0}"
        _gh_ask_helper_ "push it?" || return 0
        print -r -- '#!/usr/bin/env zsh'$'\n'"$text" > $target; line=2
      else
        _gh_spot_helper_ $target $item $loc
        echo "${c[309]}  plan: ${c[23]}$WHY${c0}"
        echo "${c[309]}  from: ${c[23]}$FROM${c0}"
        _gh_show_helper_ $target $S $E "$text"
        _gh_ask_helper_ "push it?" || return 0
        _gh_write_helper_ $target $S $E "$text" || return 1
        line=$S; [[ $WHY == *bottom* ]] && (( line++ ))
      fi
      git -C $dir add -- $file && _gh_push_helper_ $dir "gh_add: $item() → $file" || return 1
      _gh_url_helper_ $dest $file $line
    # ---- a file or folder: into the repo ----
    else
      rel="${sub:+$sub/}${src:t}"; target="$dir/$rel"               # -in old → old/name
      [[ $src == $target ]] && { _printf red "gh_add: ${src:t} is already in your $dest folder — send it up with:  gh_upload $src\n"; return 1 }
      _echo bold blue "gh_add: ${src:t} → $dest/$rel"
      if [[ -e $target ]] && (( ! replace )); then
        _printf red "gh_add: $dest already has $rel — add -replace, or use gh_upload\n"; return 1
      fi
      (( replace )) && [[ -e $target ]] && echo "${c[309]}  plan: ${c[23]}replaces the $rel that's there${c0}"
      _gh_ask_helper_ "push it?" || return 0
      [[ -e $target ]] && git -C $dir rm -rq --ignore-unmatch -- $rel && rm -rf -- $target
      mkdir -p ${target:h} && cp -Rp -- $src $target && git -C $dir add -A -- $rel && _gh_push_helper_ $dir "gh_add: $rel" || return 1
      if [[ $dest == Zsh && -z $sub && ${src:e} == zsh ]] && (( ! ${ZSH_PARTS[(Ie)${src:t}]} )); then
        _echo dgrey "  to load it in every terminal: add ${src:t} to ZSH_PARTS in file.zshrc"
      fi
      _gh_url_helper_ $dest $rel; [[ $type == dir ]] && REPLY="${REPLY/\/blob\//\/tree\/}"
    fi
    local url="$REPLY"                                              # (_echo below reuses REPLY)
    _gh_web_helper_ $dest ${rel:-$file} && _echo green "  ✔ checked: it's on github.com"
    echo "  ${c[314]}$url${c0}"
    (( open )) && open "$url"
    return 0
  } always {
    unfunction ${_helpers} 2>/dev/null
  }
}   # gh_add -fn rdla / -f file -dest Scripts / -d folder / gh_add -h (instructions)
# Upload to gh
gh_upload(){  # gh_upload (every change in ${one}/Zsh_repo) · gh_upload -f file … · gh_upload -h (instructions)
  emulate -L zsh
  setopt extendedglob
  local -a _helpers=(gh_upload_usage _up_stat)
  {
    gh_upload_usage(){
      _gh_usage_helper_ gh_upload "${1:-slow}" \
        "1." "WHAT:   nothing = every change in your Zsh_repo copy · -f FILE · -d FOLDER · -fn NAME" \
        "2." "REPO:   a file in one of your copies → that repo · else -dest REPO (default Zsh)" \
        "3." "INTO:   -fn NAME -into _fou.zsh = swap that function in that file" \
        "4." "WHERE:  -in old = into that folder in the repo  (default: same spot / top level)" \
        "5." "MODE:   -dry = only show the plan · -go = do it, no question (at the end)" \
        "6." "EXTRA:  -open = open it on github.com afterwards"
      echo "${c[309]}  examples:${c0}
    gh_upload -dry                         ${c[534]}# what did I change in ${one}/Zsh_repo?${c0}
    gh_upload -go                          ${c[534]}# send all of it${c0}
    gh_upload -f \$one/Zsh_repo/_thr.zsh -go
    gh_upload -f ~/Desktop/_two.zsh        ${c[534]}# replaces Zsh/_two.zsh with this copy${c0}
    gh_upload -fn sfs -into _fou.zsh  ${c[534]}# the edited sfs() replaces the old one${c0}
    gh_upload -f \$two/tnx_master.sh -dest Scripts -in old -go"
    }
    _up_stat(){  # _up_stat "numstat lines" → changed +a −b / unchanged
      local a=0 b=0 l
      for l in ${(f)1}; do (( a += ${${${(z)l}[1]}/-/0}, b += ${${${(z)l}[2]}/-/0} )); done   # a - means a binary file → 0
      (( a + b )) && REPLY="changed +$a −$b" || REPLY="unchanged"
    }
    # ---- arguments: the shared flags (_gh_flags_helper_) ----
    local type="" item="" dest="" into="" sub="" out="" loc="" mode="" help="" replace=0 keep=0 open=0 f abs r k dir rc
    local -a left=() items=() a=()
    _gh_flags_helper_ gh_upload "fn f d dest into in open" "$@" || { gh_upload_usage quick; return 1 }
    [[ -n $help ]] && { gh_upload_usage $help; return 0 }
    if [[ $type == func ]]; then                                     # a function: gh_add swaps the old one out in place
      a=(-fn $item -dest ${dest:-Zsh}); [[ -n $into ]] && a+=(-into $into); [[ -n $sub ]] && a+=(-in $sub)
      [[ -n $mode ]] && a+=(-$mode); (( open )) && a+=(-open)
      gh_add "${a[@]}"; return $?
    fi
    if [[ -n $item ]]; then                                          # -f/-d given: leftovers = the repo, then its name in the repo (like gh_add)
      items=("$item")
      for f in $left; do
        if   [[ ${f:A} == ${item:A} ]]; then continue                  # the same file again (you're in its folder)
        elif [[ -z $dest ]]; then dest="$f"
        elif [[ -z $into ]]; then into="$f"
        else _printf red "gh_upload: don't know what '$f' is for\n"; return 1; fi
      done
    else
      items=("${left[@]}")
      [[ -n $into ]] && (( ${#items} > 1 )) && { _printf red "gh_upload: -into names ONE file — give one\n"; return 1 }
    fi
    # ---- no files given: everything that changed in that repo's copy ----
    if (( ! ${#items} )); then
      _gh_repo_helper_ ${dest:-Zsh} || { _printf red "gh_upload: no repo called '${dest:-Zsh}'\n"; return 1 }
      dir="$REPLY"; dest="$REPO"
      [[ -n $(git -C $dir status --porcelain) ]] || { _echo dgrey "nothing changed in $dir — nothing to upload"; return 0 }
      _echo bold blue "gh_upload: every change in $dir → $dest"
      echo "${c[534]}    (M = changed · ?? = new · D = deleted)${c0}"
      git -C $dir status --short | sed 's/^/    /'
      _gh_ask_helper_ "upload all of it?" || return 0
      git -C $dir add -A
      _gh_push_helper_ $dir "gh_upload: ${(j:, :)${(f)$(git -C $dir diff --cached --name-only)}}" || return 1
      echo "  ${c[314]}https://github.com/$gh_owner/$dest${c0}"; (( open )) && open "https://github.com/$gh_owner/$dest"
      return 0
    fi
    # ---- files given: sort them into repos (inside a copy = that repo, else -dest) ----
    local -a P_repo=() P_src=() P_rel=() P_copy=()
    for f in $items; do
      abs="${f:A}"
      [[ -e $abs ]] || { _printf red "gh_upload: can't find $f\n"; continue }
      k=""
      local -i blen=0                                                    # copies inside copies: the longest (most specific) path wins
      for r in ${(k)gh_repos}; do [[ $abs == ${gh_repos[$r]}/* ]] && (( ${#gh_repos[$r]} > blen )) && { k=$r; blen=${#gh_repos[$r]} }; done
      if [[ -n $k && -z $sub && ( -z $into || $into == ${abs:t} ) && ( -z $dest || ${dest:l} == ${k:l} ) ]]; then
        P_repo+=($k); P_src+=("$abs"); P_rel+=("${abs#${gh_repos[$k]}/}"); P_copy+=(0)
      else
        P_repo+=(${dest:-Zsh}); P_src+=("$abs"); P_rel+=("${sub:+$sub/}${into:-${abs:t}}"); P_copy+=(1)
      fi
    done
    (( ${#P_src} )) || return 1
    # ---- one repo at a time: plan, ask, copy in, push, check ----
    local -i i; local -a todo=() rels=() srcs=()
    for r in ${(u)P_repo}; do
      _gh_repo_helper_ $r; rc=$?; dir="$REPLY"
      if (( rc == 2 )); then
        srcs=(); for (( i=1; i<=${#P_src}; i++ )); do [[ $P_repo[i] == $r ]] && srcs+=("$P_src[i]"); done
        _echo bold blue "gh_upload: no repo called '$r' yet"
        echo "${c[309]}  plan: ${c[23]}make private repo $gh_owner/$r with ${(j:, :)${srcs:t}}${c0}"
        _gh_ask_helper_ "make it?" && _gh_newrepo_helper_ $r "${srcs[@]}"
        continue
      fi
      (( rc )) && continue
      _echo bold blue "gh_upload: → $REPO"
      todo=()
      for (( i=1; i<=${#P_src}; i++ )); do
        [[ $P_repo[i] == $r ]] || continue
        if (( P_copy[i] )); then
          if [[ -e $dir/$P_rel[i] ]]; then _up_stat "$(git diff --no-index --numstat -- $dir/$P_rel[i] $P_src[i] 2>/dev/null)"; else REPLY=new; fi
          echo "    ${c[23]}${P_src[i]/#$HOME/~}${c[534]}  →  ${c[23]}$REPO/$P_rel[i]   ${c[534]}($REPLY)${c0}"
        else
          if git -C $dir ls-files --error-unmatch -- $P_rel[i] >/dev/null 2>&1; then _up_stat "$(git -C $dir diff --numstat HEAD -- $P_rel[i])"; else REPLY=new; fi
          echo "    ${c[23]}$REPO/$P_rel[i]   ${c[534]}($REPLY)${c0}"
        fi
        [[ $REPLY == unchanged ]] || todo+=($i)
      done
      (( ${#todo} )) || { _echo dgrey "  github already has these versions — nothing to upload"; continue }
      _gh_ask_helper_ "upload to $REPO?" || continue
      rels=()
      for i in $todo; do
        if (( P_copy[i] )); then
          mkdir -p "$dir/${P_rel[i]:h}"; [[ -d $P_src[i] ]] && rm -rf -- "$dir/$P_rel[i]"
          cp -Rp -- "$P_src[i]" "$dir/$P_rel[i]" || continue
        fi
        rels+=("$P_rel[i]")
      done
      git -C $dir add -A -- "${rels[@]}" && _gh_push_helper_ $dir "gh_upload: ${(j:, :)${rels:t}}" || continue
      for f in $rels; do _gh_web_helper_ $REPO $f && _echo green "  ✔ checked: $REPO/$f is on github.com"; done
      _gh_url_helper_ $REPO $rels[1]; echo "  ${c[314]}$REPLY${c0}"; (( open )) && open "$REPLY"
    done
    return 0
  } always {
    unfunction $_helpers 2>/dev/null
  }
}
# Remove from gh
gh_rm(){  # gh_rm -f a.sh · gh_rm -d old_folder -dest Scripts · gh_rm -fn h.b · gh_rm -h (instructions)
  emulate -L zsh
  setopt extendedglob
  local -a _helpers=(gh_rm_usage)
  {
    gh_rm_usage(){
      _gh_usage_helper_ gh_rm "${1:-slow}" \
        "1." "WHAT:   -f FILE · -d FOLDER (path in the repo, or just the name) · -fn NAME" \
        "2." "REPO:   -dest Scripts  (default Zsh)" \
        "3." "INTO:   -fn NAME -into _thr.zsh = which file  (default: wherever it is)" \
        "4." "KEEP:   -keep = off github, but still on your mac" \
        "5." "MODE:   -dry = only show the plan · -go = do it, no question (at the end)" \
        "6." "AFTER:  checks github.com it's gone · history keeps it (gh_tutorials → undo)"
      echo "${c[309]}  examples:${c0}
    gh_rm -f a.sh b.zsh -dry               ${c[534]}# what would go?${c0}
    gh_rm -f a.sh b.zsh -go
    gh_rm -d old_figures -dest Scripts     ${c[534]}# a whole folder${c0}
    gh_rm -fn h.b -dry                     ${c[534]}# cut the function h.b() out of its file${c0}
    gh_rm -f notes.txt -keep"
    }
    # ---- arguments: the shared flags (_gh_flags_helper_) ----
    local type="" item="" dest="" into="" sub="" out="" loc="" mode="" help="" replace=0 keep=0 open=0 f S E WHY
    local -a left=() names=() paths=() hits=() all=() cand=() cut=()
    _gh_flags_helper_ gh_rm "fn f d dest into keep" "$@" || { gh_rm_usage quick; return 1 }
    [[ -n $help ]] && { gh_rm_usage $help; return 0 }
    names=("${left[@]}"); [[ -n $item && $type != func ]] && names+=("$item")
    [[ $type == func ]] || (( ${#names} )) || { gh_rm_usage quick; return 1 }
    # ---- the repo ----
    _gh_repo_helper_ ${dest:-Zsh} || { _printf red "gh_rm: no repo called '${dest:-Zsh}'\n"; return 1 }
    local dir="$REPLY"; dest="$REPO"
    _gh_sync_helper_ $dir || return 1
    # ---- a function: cut it out of its file (-into FILE, else whichever file has it) ----
    if [[ $type == func ]]; then
      if [[ -n $into ]]; then cand=($into); else cand=( ${(M)${(f)"$(git -C $dir ls-files)"}:#*.(zsh|sh|zshrc)} ); fi
      for f in $cand; do
        [[ -f $dir/$f ]] || { _printf red "gh_rm: $dest has no $f\n"; return 1 }
        _gh_spot_helper_ $dir/$f $item -alph || return 1
        (( E >= S )) && hits+=("$f:$S:$E")                            # E ≥ S = it's there (lines S–E)
      done
      (( ${#hits} )) || { _printf red "gh_rm: no $item() in ${into:-any file in $dest}\n"; return 1 }
      (( ${#hits} == 1 )) || { _printf red "gh_rm: $item() is in more than one file — say which with -into:\n"; print -rl -- "    "${^hits%%:*}; return 1 }
      f=${hits[1]%%:*}; S=${${hits[1]#*:}%%:*}; E=${hits[1]##*:}
      _echo bold blue "gh_rm: take $item() out of $dest/$f"
      echo "${c[309]}  plan: ${c[23]}cut lines $S–$E${c0}"
      cut=( "${(@f)$(sed -n "${S},${E}p" $dir/$f)}" )
      print -rl -- "${c[110]}    − "${^cut[1,6]}"${c0}"
      (( ${#cut} > 6 )) && echo "${c[110]}    − … $(( ${#cut} - 6 )) more lines${c0}"
      _gh_ask_helper_ "remove it?" || return 0
      _gh_write_helper_ $dir/$f $S $E "" || return 1
      git -C $dir add -- $f && _gh_push_helper_ $dir "gh_rm: $item() from $f" || return 1
      _gh_url_helper_ $dest $f; echo "  ${c[314]}$REPLY${c0}"
      (( $+functions[$item] )) && _echo dgrey "  this terminal still knows $item() until you open a new one (or: unfunction $item)"
      return 0
    fi
    # ---- what exactly: a path, a folder, or a name found anywhere ----
    all=( ${(f)"$(git -C $dir ls-files)"} )
    for f in $names; do
      f="${f%/}"
      if (( ${all[(Ie)$f]} )); then paths+=("$f"); continue; fi           # exact path
      hits=( ${(M)all:#$f/*} )
      (( ${#hits} )) && { paths+=("$f"); continue }                           # a folder
      hits=( ${(M)all:#(*/|)$f} )                                           # just the name
      if   (( ${#hits} == 1 )); then paths+=("$hits[1]")
      elif (( ${#hits} == 0 )); then _printf red "gh_rm: '$f' isn't in $dest\n"
      else _printf red "gh_rm: '$f' is in more than one place — give the path:\n"; print -rl -- "    "${^hits}; fi
    done
    (( ${#paths} )) || return 1
    # ---- plan, ask, remove, push, check ----
    _echo bold blue "gh_rm: take these off $dest$( (( keep )) && print -n ' (your mac copies stay)'):"
    print -rl -- "    ${c[23]}"${^paths}"${c0}"
    _gh_ask_helper_ "remove them?" || return 0
    if (( keep )); then git -C $dir rm -rq --cached -- "${paths[@]}"; else git -C $dir rm -rq -- "${paths[@]}"; fi || return 1
    _gh_push_helper_ $dir "gh_rm: ${(j:, :)paths}" || return 1
    for f in $paths; do
      if _gh_web_helper_ $dest $f; then _printf red "  ✘ $f still shows on github.com — look:  gh browse -R $gh_owner/$dest\n"
      else _echo green "  ✔ checked: $f is gone from github.com"; fi
    done
    (( keep )) && _echo dgrey "  still in $dir — add them to .gitignore so a later 'git add -A' doesn't bring them back"
    return 0
  } always {
    unfunction $_helpers 2>/dev/null
  }
}
# Downlod from gh
gh_dwnld(){  # gh_dwnld -f _thr.zsh · gh_dwnld -f tnx_master.sh -dest Scripts · gh_dwnld -d Scripts · gh_dwnld -h
  emulate -L zsh
  setopt extendedglob
  local -a _helpers=(gh_dwnld_usage)
  {
    gh_dwnld_usage(){
      _gh_usage_helper_ gh_dwnld "${1:-slow}" \
        "1." "WHAT:   -f FILE (or Zsh/_two.zsh) · -d REPO (all of it) · -fn NAME → Terminal" \
        "2." "REPO:   -dest Scripts = the repo it comes from  (default Zsh)" \
        "3." "INTO:   -fn NAME -into _two.zsh = only look in that file  (default: every file)" \
        "4." "WHERE:  -out ~/Desktop = where it lands on your mac  (default \$two)" \
        "5." "MODE:   -dry = only show the plan · -go = do it, no question (at the end)" \
        "6." "EXTRA:  never overwrites anything — unless -replace (old one → Trash)"
      echo "${c[309]}  examples:${c0}
    gh_dwnld -f _thr.zsh _one.zsh -go
    gh_dwnld -f tnx_master.sh -dest Scripts
    gh_dwnld -d Zsh -out ~/Desktop         ${c[534]}# the whole Zsh repo, as a folder${c0}
    gh_dwnld -f Zsh/_two.zsh -replace -dry ${c[534]}# would it overwrite anything?${c0}
    gh_dwnld -fn h.b                       ${c[534]}# github's h.b() → loaded in this terminal${c0}"
    }
    # ---- arguments: the shared flags (_gh_flags_helper_) ----
    local type="" item="" dest="" into="" sub="" out="" loc="" mode="" help="" replace=0 keep=0 open=0
    local from to f repo rpath dst tmp dir blk text="" where=""
    local -a left=() items=() P_repo=() P_path=() P_out=() P_act=() cand=() show=()
    _gh_flags_helper_ gh_dwnld "fn f d dest into out replace" "$@" || { gh_dwnld_usage quick; return 1 }
    [[ -n $help ]] && { gh_dwnld_usage $help; return 0 }
    from="$dest"; to="${out:-${zr}}"
    # ---- a function: github's version → this terminal ----
    if [[ $type == func ]]; then
      _gh_repo_helper_ ${dest:-Zsh} || { _printf red "gh_dwnld: no repo called '${dest:-Zsh}'\n"; return 1 }
      dir="$REPLY"; dest="$REPO"
      git -C $dir fetch -q 2>/dev/null
      if [[ -n $into ]]; then cand=($into); else cand=( ${(M)${(f)"$(git -C $dir ls-tree -r --name-only origin/main)"}:#*.(zsh|sh|zshrc)} ); fi
      for f in $cand; do
        blk="$(_gh_def_helper_ $item "$(git -C $dir show origin/main:$f 2>/dev/null)")"
        [[ -n $blk ]] || continue
        [[ -n $where ]] && { _printf red "gh_dwnld: $item() is in $where and $f — say which with -into\n"; return 1 }
        where=$f; text="${blk%$'\0'}"
      done
      [[ -n $text ]] || { _printf red "gh_dwnld: no $item() in ${into:-any file in $dest}\n"; return 1 }
      _echo bold blue "gh_dwnld: $item() from $dest/$where → this terminal"
      show=( "${(@f)text}" )
      print -rl -- "${c[250]}    + "${^show[1,6]}"${c0}"
      (( ${#show} > 6 )) && echo "${c[250]}    + … $(( ${#show} - 6 )) more lines${c0}"
      (( $+functions[$item] )) && echo "${c[309]}  plan: ${c[23]}replaces the $item() this terminal has now${c0}"
      _gh_ask_helper_ "load it?" || return 0
      eval "$text" || return 1
      print -rn -- "$text" | pbcopy 2>/dev/null
      _echo green "  ✔ $item() is loaded in this terminal (also copied — ⌘V pastes it)"
      return 0
    fi
    items=("${left[@]}"); [[ -n $item ]] && items+=("$item")
    (( ${#items} )) || { gh_dwnld_usage quick; return 1 }
    # ---- plan: what each item is, where it lands, and is something already there ----
    _echo bold blue "gh_dwnld: → ${to/#$HOME/~}"
    for f in $items; do
      if   [[ $f == */* ]]; then repo="${f%%/*}"; rpath="${f#*/}"                        # Zsh/_two.zsh
      elif [[ -n $from ]];  then repo="$from";    rpath="$f"                             # -dest Zsh _two.zsh
      elif gh repo view "$gh_owner/$f" >/dev/null 2>&1; then repo="$f"; rpath=""        # Scripts (a whole repo)
      else                       repo="Zsh";      rpath="$f"; fi                         # _two.zsh
      for r in ${(k)gh_repos}; do [[ ${repo:l} == ${r:l} ]] && repo=$r; done
      if [[ -z $rpath ]]; then
        if   [[ -n $out ]];               then dst="$to/$repo"            # -out given → there
        elif [[ -n ${gh_repos[$repo]} ]]; then dst="${gh_repos[$repo]}"   # a repo you have a copy of → that copy
        else                                   dst="$to/$repo"; fi        # anything else → $two/REPO
      else
        dst="$to/${rpath:t}"
        _gh_web_helper_ $repo $rpath || { _printf red "    ✘ $repo has no $rpath  (a folder? download the whole repo)\n"; continue }
      fi
      if [[ ! -e $dst ]]; then P_act+=(new);  echo "    ${c[23]}$repo${rpath:+/$rpath}  ${c[534]}→  ${c[23]}${dst:t}   ${c[534]}(new)${c0}"
      elif (( replace ));  then P_act+=(swap); echo "    ${c[23]}$repo${rpath:+/$rpath}  ${c[534]}→  ${c[23]}${dst:t}   ${c[110]}(replaces yours — old one → Trash)${c0}"
      else echo "    ${c[23]}$repo${rpath:+/$rpath}  ${c[534]}→  ${c[23]}${dst:t}   ${c[534]}(already there — left alone; add -replace)${c0}"; continue; fi
      P_repo+=($repo); P_path+=("$rpath"); P_out+=("$dst")
    done
    (( ${#P_out} )) || { _echo dgrey "  nothing to download"; return 0 }
    _gh_ask_helper_ "download?" || return 0
    # ---- do it ----
    mkdir -p $to || return 1
    local -i i
    for (( i=1; i<=${#P_out}; i++ )); do
      repo=$P_repo[i]; rpath=$P_path[i]; dst=$P_out[i]
      if [[ -z $rpath ]]; then
        [[ $P_act[i] == swap ]] && _gh_trash_helper_ $dst
        gh repo clone "$gh_owner/$repo" $dst -- -q && _echo green "  ✔ $repo → $dst" || _printf red "  ✘ couldn't download $repo\n"
      else
        tmp=$(mktemp)
        if gh api -H "Accept: application/vnd.github.raw+json" "/repos/$gh_owner/$repo/contents/$rpath" > $tmp 2>/dev/null; then
          [[ $P_act[i] == swap ]] && _gh_trash_helper_ $dst
          mv -- $tmp $dst && _echo green "  ✔ $repo/$rpath → $dst"
        else
          rm -f $tmp; _printf red "  ✘ couldn't download $repo/$rpath\n"
        fi
      fi
    done
    return 0
  } always {
    unfunction $_helpers 2>/dev/null
  }
}
gh_download(){ gh_dwnld ${@} ; }
(( $+aliases[github_tutorials] )) && unalias github_tutorials
github_tutorials(){
  comment(){
'    :
    # Prints commented git / gh lessons, same layout as coding_tutorials.
    # git  = the version-control tool (works on your Mac, no internet needed)
    # gh   = GitHubs own command (talks to github.com: repos, PRs, browser)
'
  }
  _gh_A_gh_add(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  A. gh_add — put something NEW on github (a function, a file, or a folder)          ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  What it does, in git words:  pull → put it in place → git add → git commit → git push
  Every command has 3 modes:   (nothing) = show plan + ask     -dry = plan only     -go = just do it
 
  1. A FUNCTION  — define it in Terminal first (paste it, press Return), THEN name it:
       _rdla(){ ls -la ; }
       gh_add -fn _rdla -dry             # plan: "alphabetically, right before rdlsrt() (line 9)"
       gh_add -fn _rdla -go              # → Zsh/_thr.zsh, pushed, link printed
     It copies the version you TYPED (from history), so your comments and spacing come too.
     Already in the file? It REPLACES the old one in place — that's how you update a function.
 
  2. WHERE IT GOES   (these 4 slots fill in order if you skip the flags)
       gh_add  -fn NAME   -dest REPO   -into FILE    -alph | -top | -bottom
                          (Zsh)        (_thr.zsh)  (-alph)
       gh_add tnx_x Scripts tnx_master.sh -bottom  =  gh_add -fn tnx_x -dest Scripts -into tnx_master.sh -bottom
     -alph ignores leading underscores:  rdl  →  _rdla  →  rdlsrt
 
  3. A FILE or FOLDER  → top level of the repo (default Zsh)
       gh_add -f ~/Desktop/notes.zsh
       gh_add -d ~/Documents/site              # a folder = a subfolder of the Zsh repo
       gh_add -f notes.zsh -in old             # → Zsh/old/notes.zsh
       gh_add -f notes.zsh -replace            # it's already there? -replace overwrites
     A new .zsh in Zsh → it reminds you to add it to ZSH_PARTS in file.zshrc.
 
  4. A REPO THAT DOESN'T EXIST YET → it makes a new PRIVATE repo with that name
       gh_add -d ~/Documents/site -dest Website -dry        # see it first
HEREDOC
  }
  _gh_B_gh_upload(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  B. gh_upload — send your EDITED copies up (replaces what github has)               ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  gh_add = something new.   gh_upload = a newer version of something.
 
  1. NOTHING GIVEN  → every change in ${one}/Zsh_repo (or -dest Scripts → $two)
       gh_upload -dry                 # M = changed · ?? = new · D = deleted
       gh_upload -go                  # = git add -A && git commit && git push
  2. A FILE INSIDE ONE OF YOUR COPIES → that repo, same spot
       gh_upload -f ${one}/Zsh_repo/_thr.zsh -go
       gh_upload -f $two/tnx_master.sh -go               # $two is the Scripts copy
  3. A FILE ANYWHERE ELSE → copied over the one in the repo
       gh_upload -f ~/Desktop/_two.zsh                   # replaces Zsh/_two.zsh
       gh_upload -f ~/Desktop/x.py -dest Scripts -in old # → Scripts/old/x.py
  4. A FUNCTION YOU EDITED IN TERMINAL → swapped in place (same as gh_add -fn)
       gh_upload -fn sfs -into _fou.zsh
  The plan says per file:  (new)  ·  (changed +12 −3)  ·  (unchanged → skipped)
  After pushing it asks github.com whether each file is really there (✔ checked).
 
  If github changed the same lines meanwhile, it stops and keeps your commit on your mac:
       cd ${one}/Zsh_repo && git pull --rebase       then lesson N (error messages → conflicts)
HEREDOC
  }
  _gh_C_gh_rm(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  C. gh_rm — take files / folders OFF github                                         ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  In git words:  git rm NAME → git commit → git push → then it checks github.com it's gone
 
  gh_rm -f a.sh b.zsh -dry           # which files would go? (nothing changes)
  gh_rm -f a.sh b.zsh -go            # gone from the Zsh repo — ✔ checked on github.com
  gh_rm -d old_figures -dest Scripts # a whole folder, from Scripts
  gh_rm -f tools/a.sh                # the path, when two files share a name
  gh_rm -f notes.txt -keep           # off github, but the file stays on your mac
                                       (= git rm --cached; then put it in .gitignore — lesson O)
  NAME can be the path in the repo or just the file name (if only one file has it).
  gh_rm -fn h.b -dry                 # a FUNCTION: cut h.b(){…} out of whichever file has it
  gh_rm -fn h.b -into _thr.zsh     #   (-into when two files define it)
 
  Changed your mind?  Nothing is lost — it's still in the history (lessons J + L):
       git -C ${one}/Zsh_repo log --oneline -- a.sh            # find the commit before it went
       git -C ${one}/Zsh_repo restore --source=<sha>^ a.sh     # bring it back, then gh_upload
HEREDOC
  }
  _gh_D_gh_dwnld(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  D. gh_dwnld — bring files / whole repos DOWN from github (into $two)               ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  It NEVER overwrites anything you already have — unless you say -replace.
 
  gh_dwnld -f _thr.zsh _one.zsh -go      # files from Zsh (default) → $two
  gh_dwnld -f Zsh/_two.zsh                   # repo/file says where it's from
  gh_dwnld -f tnx_master.sh -dest Scripts    # or -dest REPO
  gh_dwnld -d Scripts -out ~/Desktop         # a repo name = the WHOLE repo, as a folder
  gh_dwnld -f Zsh/_two.zsh -replace -dry     # would it overwrite? (old one → Trash)
  gh_dwnld -fn h.b                           # github's h.b() → loaded in this terminal (+ copied)
 
  The plan says per item:  (new)  ·  (already there — left alone)  ·  (replaces yours)
 
  The 4 tools together:
    new thing → github          gh_add             edited thing → github     gh_upload
    thing off github            gh_rm              github → this mac         gh_dwnld
  Each: -dry to look first, -go to just do it, -h for the instructions table.
  SAME FLAGS in all 4:  -fn NAME (-fnc/-func)   -f FILE   -d FOLDER (-dir)   -dest REPO
                        -into FILE (which file)  -in FOLDER (inside the repo)  -out FOLDER (on your mac)
                        -dry   -go   -replace   -keep   -open   -alph/-top/-bottom
  A flag a tool can't use says so instead of being ignored.
HEREDOC
  }
  _gh_E_mental_model(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  E. THE MENTAL MODEL — four places your file can be                                 ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  1. working folder   the files you see and edit          (e.g. ${one}/Zsh_repo)
  2. staging area     changes you've MARKED for the next save   ← git add / git rm
  3. local history    saved snapshots ("commits") on your Mac   ← git commit
  4. GitHub           the copy on github.com                    ← git push / git pull
 
  edit file ──git add──▶ staged ──git commit──▶ local history ──git push──▶ GitHub
                                                local history ◀──git pull── GitHub
 
  Rules that explain 90% of confusion:
    • GitHub only changes when you PUSH.   Your Mac only changes when you PULL.
    • A commit is a snapshot with a message. Nothing is ever "saved" to git until you commit.
    • `git status` tells you which of the 4 places your changes are in. Run it constantly.
HEREDOC
  }
  _gh_F_setup(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  F. ONE-TIME SETUP                                                                  ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  gh auth login                                  # sign in (choose GitHub.com → HTTPS → browser)
  gh auth status                                 # am I signed in? as whom?
  gh auth setup-git                              # lets plain `git push` use gh's sign-in
  git config --global user.name  "Henry Blair"   # name stamped on your commits
  git config --global user.email "you@example.com"
  git config --global pull.ff only               # make `git pull` always mean `git pull --ff-only`
  git config --global init.defaultBranch main
  git config --global --list                     # see all your settings
HEREDOC
  }
  _gh_G_get_repos(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  G. GETTING / MAKING REPOS                                                          ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  gh repo list                                   # all your repos
  gh repo list --limit 100 --json name,visibility -q '.[] | "\(.name)\t\(.visibility)"'
  gh repo clone beardedbaby1010/Zsh ${one}/Zsh_repo   # download a repo into a folder (one time)
  gh repo view beardedbaby1010/Zsh               # its README + description, in Terminal
  gh repo view --web                             # open the repo you're inside, in the browser
  gh browse _thr.zsh:120                       # open that file at line 120 on github.com
 
  Turn an existing folder into a new GitHub repo:
    cd ~/some/folder
    git init                                     # start tracking this folder
    git add . && git commit -m "First commit"
    gh repo create my-new-repo --private --source=. --push
 
  Is this folder a repo? Which one?
    git rev-parse --show-toplevel                # the repo's top folder (error = not a repo)
    git remote -v                                # where it pushes/pulls (origin = GitHub)
HEREDOC
  }
  _gh_H_daily_loop(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  H. THE DAILY LOOP — pull, edit, check, save, push                                  ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  cd ${one}/Zsh_repo
  git pull --ff-only            # 1. get GitHub's latest FIRST (refuses if it would need a merge)
  # … edit files …
  git status                    # 2. what changed?
  git diff                      #    exactly which lines (q to quit)
  git add _thr.zsh            # 3. mark one file …
  git add -A                    #    … or mark everything (new, changed, deleted)
  git diff --staged             #    what you're about to commit
  git commit -m "Fix ghf"       # 4. save a snapshot with a message
  git push                      # 5. send it to GitHub
  git log --oneline -5          # last 5 commits, one line each
 
  Shortcut for "commit every changed tracked file":   git commit -am "message"
  (-a skips brand-new files; use git add -A for those)
HEREDOC
  }
  _gh_I_delete_rename(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  I. DELETE, RENAME, MOVE, STOP TRACKING                                             ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  git rm old.zsh                     # delete from repo AND your folder (staged; commit + push after)
  git rm --cached secrets.txt        # stop tracking but KEEP the file on your Mac
  git mv 10_colors.zsh _one.zsh    # rename (history follows the file)
  git mv a.zsh tools/a.zsh           # move into a folder
  git commit -m "Tidy files" && git push
 
  Delete everything except a keep-list:
    keep=(_sev.zsh _one.zsh _two.zsh file.zshrc)
    for f in $(git ls-files); do
      if (( ${keep[(Ie)$f]} )); then echo "keep:   $f"
      else echo "remove: $f"; git rm -q -- "$f"; fi
    done
    git status                       # check BEFORE committing
    git commit -m "Keep only core files" && git push
 
  Never track a file (e.g. data, keys):  add its name to .gitignore, then
    git rm --cached thatfile && git commit -m "Untrack thatfile"
    git check-ignore -v thatfile     # confirms which .gitignore line matches
HEREDOC
  }
  _gh_J_undo(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  J. UNDO — pick the row that matches WHERE the mistake is                           ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  Edited a file, want it back as it was        git restore file.zsh
  Marked (git add) something by mistake         git restore --staged file.zsh
  Deleted a file by accident (not committed)    git restore file.zsh
  Last commit's message/content wrong, NOT pushed   git commit --amend -m "better message"
  Undo a commit that IS pushed (safe, public)   git revert <sha>        # makes a new "undo" commit
  Throw away ALL local work, match GitHub       git fetch && git reset --hard origin/main   # ⚠ permanent
  Set work aside to deal with later             git stash          # git stash list / pop / drop
  Get an old version of one file                git restore --source=<sha> file.zsh
  Find the <sha>                                git log --oneline -- file.zsh
 
  Rule: before pushing you can rewrite anything; after pushing, use git revert.
  Nothing committed is ever truly lost:  git reflog  lists every place HEAD has been.
HEREDOC
  }
  _gh_K_branches_prs(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  K. BRANCHES & PULL REQUESTS — try changes without touching main                    ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  git branch                         # list branches (* = the one you're on)
  git switch -c try-new-loader       # make a branch and move onto it
  # … edit, add, commit …
  git push -u origin try-new-loader  # first push of a branch (-u remembers where it goes)
  gh pr create --fill                # open a pull request from it (title/body from commits)
  gh pr list                         # open PRs
  gh pr view --web                   # see it in the browser
  gh pr merge --squash --delete-branch   # merge into main, delete the branch on GitHub
  git switch main && git pull        # come back to main and get the merged result
  git branch -d try-new-loader       # delete the local branch
 
  Delete a branch on GitHub without a PR:   git push origin --delete branch-name
  Throw a branch away unmerged:             git branch -D branch-name
  All branches incl. GitHub's:              git branch -a
HEREDOC
  }
  _gh_L_history(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  L. HISTORY & SEARCH                                                                ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  git log --oneline --graph --all     # every commit, branches drawn as lines
  git log --oneline -- _thr.zsh     # only commits that touched this file
  git log -p -- _thr.zsh            # …with the actual changes
  git log -S"ghf()" --oneline         # commits that added/removed this text
  git show <sha>                      # one commit in full
  git show <sha>:_thr.zsh           # the whole file as it was at that commit
  git blame _thr.zsh                # who/when changed each line
  git diff main..try-new-loader       # what a branch changes vs main
  git ls-files                        # every tracked file
  git grep -n "ZSH_PARTS"             # search tracked files (faster than grep -r)
HEREDOC
  }
  _gh_M_remote_only(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  M. WORKING WITH GITHUB DIRECTLY (no local copy needed)                             ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  Read a file straight from GitHub (what your file.zshrc loader does):
    gh api -H "Accept: application/vnd.github.raw+json" "/repos/beardedbaby1010/Zsh/contents/_one.zsh?ref=main"
  Run it without saving:   source <(that command)
  List files in the repo:  gh api /repos/beardedbaby1010/Zsh/contents -q '.[].name'
  Latest commits:          gh api /repos/beardedbaby1010/Zsh/commits -q '.[0:5][] | .commit.message'
 
  Repo settings:
    gh repo edit --visibility private --accept-visibility-change-consequences
    gh repo edit --description "my zsh functions"
    gh repo rename new-name
    gh repo delete beardedbaby1010/old-repo      # ⚠ asks you to type the name; can't be undone
HEREDOC
  }
  _gh_N_errors(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  N. ERROR MESSAGES → WHAT TO TYPE                                                   ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  "Your local changes … would be overwritten by merge"
      you edited a file GitHub also changed →  git restore file  (discard)  or  git stash  (keep for later)
  "Not possible to fast-forward"   /   "divergent branches"
      you AND GitHub both have new commits →  git pull --rebase   (puts yours on top)
  "! [rejected] … (fetch first)" when pushing
      GitHub has commits you don't →  git pull --rebase  then  git push
  "CONFLICT (content): Merge conflict in X"
      open X, keep the right lines, delete the <<<<<<< ======= >>>>>>> markers,
      git add X  then  git rebase --continue  (or git commit if merging)
      give up instead:  git rebase --abort   /   git merge --abort
  "nothing to commit, working tree clean"     nothing changed — not an error
  "fatal: not a git repository"               cd into the repo folder first
  "Authentication failed" / 403               gh auth login   then   gh auth setup-git
  "You are in 'detached HEAD' state"          git switch main
HEREDOC
  }
  _gh_O_ignore(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║  O. .gitignore — keep junk and private data OUT of GitHub                           ║
╚═════════════════════════════════════════════════════════════════════════════════════╝
  A plain text file named .gitignore in the repo's top folder; one pattern per line:
    .DS_Store          # mac folder junk
    __pycache__/       # python caches
    *.bak*             # your backups
    *.xlsx             # workbooks
    PUF/               # NSQIP data — never on GitHub
    credentials.json
    oauth_*.json
  Then:  git add .gitignore && git commit -m "Ignore junk and data" && git push
  Already tracked? .gitignore doesn't untrack it:  git rm --cached file  (keeps it on disk)
  Check before committing:  git status --ignored
HEREDOC
  }
  _gh_P_cheatsheet(){
    cat <<'HEREDOC'
╔══════════════════════════════╤══════════════════════════════════════════════════════╗
║ I want to…                   │ type                                                 ║
╟──────────────────────────────┼──────────────────────────────────────────────────────╢
║ see what's going on          │ git status                                           ║
║ get GitHub's latest          │ git pull --ff-only                                   ║
║ save + upload my edits       │ git add -A && git commit -m "msg" && git push        ║
║ delete a file everywhere     │ git rm file && git commit -m "rm" && git push        ║
║ rename a file                │ git mv old new && git commit -m "mv" && git push     ║
║ undo unsaved edits           │ git restore file                                     ║
║ undo a pushed commit         │ git revert <sha> && git push                         ║
║ try something safely         │ git switch -c test-branch                            ║
║ open repo / file in browser  │ gh browse    /    gh browse file:line                ║
║ list my repos                │ gh repo list                                         ║
║ copy a repo to my Mac        │ gh repo clone owner/name folder                      ║
╚══════════════════════════════╧══════════════════════════════════════════════════════╝
HEREDOC
  }
 
  github_menu(){
    A_string="_gh_A_gh_add";        B_string="_gh_B_gh_upload";     C_string="_gh_C_gh_rm"
    D_string="_gh_D_gh_dwnld";      E_string="_gh_E_mental_model";  F_string="_gh_F_setup"
    G_string="_gh_G_get_repos";     H_string="_gh_H_daily_loop";    I_string="_gh_I_delete_rename"
    J_string="_gh_J_undo";          K_string="_gh_K_branches_prs";  L_string="_gh_L_history"
    M_string="_gh_M_remote_only";   N_string="_gh_N_errors";        O_string="_gh_O_ignore"
    P_string="_gh_P_cheatsheet"
    printf "${c21:-}Choose a lesson (letter), or Enter to quit:${c0:-}
  ${c21:-}your tools:${c0:-}
  A. ${c21:-}gh_add${c0:-}                    C. ${c21:-}gh_rm${c0:-}
  B. ${c21:-}gh_upload${c0:-}                 D. ${c21:-}gh_dwnld${c0:-}
  ${c21:-}plain git / gh:${c0:-}
  E. ${c21:-}the mental model${c0:-}          K. ${c21:-}branches & pull requests${c0:-}
  F. ${c21:-}one-time setup${c0:-}            L. ${c21:-}history & search${c0:-}
  G. ${c21:-}getting / making repos${c0:-}    M. ${c21:-}GitHub directly (no clone)${c0:-}
  H. ${c21:-}the daily loop${c0:-}            N. ${c21:-}error messages → fixes${c0:-}
  I. ${c21:-}delete / rename / move${c0:-}    O. ${c21:-}.gitignore${c0:-}
  J. ${c21:-}undo${c0:-}                      P. ${c21:-}one-page cheat sheet${c0:-}
"
    local choice choice_var tutorial
    while read "choice?${c21:-}lesson: ${c0:-}" && [[ -n $choice ]]; do
      choice_var="${choice:u}_string"
      tutorial="${(P)choice_var}"
      if [[ -n $tutorial ]] && (( $+functions[$tutorial] )); then
        print ""; "$tutorial"; print ""
      else
        print -r -- "${c2:-}no lesson '$choice' — type A–P${c0:-}"
      fi
    done
  }
  github_menu
}
gh(){
  local -a args=( add upload rm dwnld download fix practice )
  local a
  for a in $args; do
    [[ $1 == $a || $1 == -$a ]] && { gh_${1#-} "$@"; return }
  done
  [[ $1 == (h|-h|help|-help) ]] && { cs; gh_tutorials; return }
  command gh "$@"
}
# Menu of lessons
alias git_tutorials="github_tutorials" ; 
alias git_tutorial="github_tutorials" ; 
alias gh_tutorials="github_tutorials" ; 
alias gh_tutorial="github_tutorials" ; 
# gh_practice
gh_practice(){  # a throwaway repo in /tmp to try everything; nothing touches GitHub or your files
  local d; d=$(mktemp -d /tmp/gh_practice.XXXXXX) || return 1
  (
    cd "$d" && git init -q -b main && git config user.name "Practice" && git config user.email "practice@example.com"
    printf 'alpha\n' > _sev.zsh; printf 'beta\n' > _one.zsh; printf 'gamma\n' > a.sh; printf 'delta\n' > b.zsh
    git add -A && git commit -qm "First commit"
    printf 'beta, edited\n' > _one.zsh
  )
  print -r -- "${c21:-}Practice repo ready:${c0:-} $d"
  print -r -- "  4 files, 1 commit, and _one.zsh already edited (uncommitted). Try:"
  print -r -- "    git status · git diff · git restore _one.zsh · git rm a.sh · git commit -m … · git log --oneline"
  print -r -- "  There's no GitHub here, so push/pull do nothing — everything else works. Delete it with:  rm -rf $d"
  cd "$d"
}
gh_fix(){
  _echo orange bold "Welcome to gh_fix\!"
  _echo _bo lgrey "This script syncs gh with local repos on computer"
  _echo bold white "Select from the following"
  printf '  %s %s\n' "${white}${bold}1." "${_bo}${grey}Sync from Computer's version"
  printf '  %s %s\n' "${white}${bold}2." "${_bo}${grey}Sync from GitHub's   version"
  printf "${green}Selection:" && read "choice? " && echo "${reset}"
  _dirs_=("${zr} ${two}")
  from_comp(){
    gh_upload -dest Zsh -go
    gh_upload -dest Scripts -go
  }
  from_git(){
    gh_dwnld -d Zsh -replace ${1} -go
    gh_dwnld -d Scripts -replace ${1} -go
  }
  case ${choice} in 
    1) from_comp ;;
    2) from_git  ;;
    *) _echo red bold "Invalid selection" &&_echo reset "Exiting..." && return 1
  esac
}