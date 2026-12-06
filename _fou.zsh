#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃  Plaintext Editing Fcns                                                  ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
etxt(){
  # Edit text files by keeping, deleting, or replacing lines based on patterns.
  # Supports negation: match lines that DON'T contain/start/end with a pattern.
  #
  # ── Interactive mode ──
  #   etxt                     # prompts for everything
  #
  # ── Argument mode ──
  #   etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]
  #         $1      $2         $3       $4       $5        $6
  #
  #   $1 = input file
  #   $2 = pattern to match against
  #   $3 = match type:  c  = line contains $pattern
  #                     s  = line starts with $pattern
  #                     e  = line ends with $pattern
  #                     nc = line does NOT contain $pattern
  #                     ns = line does NOT start with $pattern
  #                     ne = line does NOT end with $pattern
  #   $4 = action:  k = keep matching lines
  #                 d = delete matching lines
  #                 r = replace $pattern with $replacement in matching lines
  #   $5 = output file (use same path as $1 to edit in place)
  #   $6 = replacement string (required only when $4 = r)
  # Examples:
  #   etxt urls.txt "google.com" c d urls_clean.txt
  #       → deletes lines containing "google.com", writes to urls_clean.txt
  #   etxt data.txt "http" s k data.txt
  #       → keeps only lines starting with "http", edits in place
  #   etxt log.txt "error" c r log.txt "warning"
  #       → replaces "error" with "warning" on all lines
  #   etxt urls.txt ".jpg" ne k urls.txt
  #       → keeps only lines that do NOT end with ".jpg" (drops jpg lines)
  #   etxt data.txt "DEBUG" ns d data.txt
  #       → deletes lines that do NOT start with "DEBUG" (keeps only DEBUG lines)
  echo 'etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]'
  # ── subfunctions ──────────────────────────────────────────────────────────
  _etxt_build_grep(){
    # sets up grep flags based on match type
    # Sets shell vars: _grep_type (F or E), _grep_pattern, _grep_negate (0 or 1)
    # Args: $1=match_type  $2=pattern
    local match="$1" pattern="$2"
    _grep_negate=0  # 0 = normal match, 1 = negated (line does NOT match)
    # Strip leading 'n' for negation:  nc→c, ns→s, ne→e
    local base_match="$match"
    if [[ "$match" == n* ]]; then
      _grep_negate=1
      base_match="${match#n}"
    fi
    # 'c' (contains): use grep -F (fixed string, safe with special chars)
    # 's' (starts) / 'e' (ends): use grep -E (regex for ^/$ anchors)
    case "$base_match" in
      c)  _grep_type="F";  _grep_pattern="$pattern" ;;
      s)  _grep_type="E";  _grep_pattern="^${pattern}" ;;
      e)  _grep_type="E";  _grep_pattern="${pattern}$" ;;
    esac
  }
  _etxt_grep(){
    # run grep using the vars set by _etxt_build_grep
    # Outputs matching (or non-matching, if negated) lines to stdout
    # Args: $1=input_file
    local input="$1"
    local invert_flag=""
    (( _grep_negate )) && invert_flag="-v"
    if [[ "$_grep_type" == "F" ]]; then
      grep -F $invert_flag -e "$_grep_pattern" "$input" 2>/dev/null
    else
      grep -E $invert_flag -- "$_grep_pattern" "$input" 2>/dev/null
    fi
  }
  _etxt_describe_match(){
    # human-readable description of match condition
    # Used in prompts and log output so the user sees what will happen
    # Args: $1=match  $2=pattern
    local match="$1" pattern="$2"
    case "$match" in
      c)  echo "line contains \"${pattern}\"" ;;
      s)  echo "line starts with \"${pattern}\"" ;;
      e)  echo "line ends with \"${pattern}\"" ;;
      nc) echo "line does NOT contain \"${pattern}\"" ;;
      ns) echo "line does NOT start with \"${pattern}\"" ;;
      ne) echo "line does NOT end with \"${pattern}\"" ;;
    esac
  }
  _etxt_filter(){
    # the core engine — does the actual filtering/replacing
    # Args: $1=in $2=pattern $3=match $4=action $5=out $6=replacement $7=trash_file
    local in="$1" pattern="$2" match="$3" action="$4" out="$5" replacement="$6" trash_file="$7"
    local tmp_out="$(mktemp)"
    # Build grep vars (_grep_type, _grep_pattern, _grep_negate)
    _etxt_build_grep "$match" "$pattern"
    # Base match type without negation prefix (for sed operations)
    local base_match="$match"
    [[ "$match" == n* ]] && base_match="${match#n}"
    case "$action" in
      k)  # ── KEEP: retain only lines that match the condition ──
        _etxt_grep "$in" > "$tmp_out"
        mv "$tmp_out" "$out"
        echo "${c7}etxt: kept lines where $(_etxt_describe_match "$match" "$pattern") → ${out}${c0}"
        ;;
      d)  # ── DELETE: remove lines that match the condition ──
        # Save the lines we're about to delete (if trash_file requested)
        if [[ -n "$trash_file" ]]; then
          _etxt_grep "$in" > "$trash_file"
          echo "${CLR[21]}etxt: removed lines saved → ${trash_file}${c0}"
        fi
        # Flip negate to get the OPPOSITE set (lines we keep)
        _grep_negate=$(( 1 - _grep_negate ))
        _etxt_grep "$in" | awk '!seen[$0]++' > "$tmp_out"
        mv "$tmp_out" "$out"
        echo "${c7}etxt: deleted lines where $(_etxt_describe_match "$match" "$pattern") → ${out}${c0}"
        ;;
      r)  # ── REPLACE: substitute pattern with replacement ──
        if [[ -z "$replacement" ]]; then
          echo "${c1}etxt error: replace mode requires a replacement string${c0}"
          rm -f "$tmp_out"
          return 1
        fi
        if (( _grep_negate )); then
          # Negated: replace only on lines that DON'T match the base condition
          # sed address with ! = apply to non-matching lines only
          case "$base_match" in
            c)  sed "/${pattern}/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            s)  sed "/^${pattern}/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            e)  sed "/${pattern}$/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
          esac
        else
          # Normal: replace on all lines (sed processes line by line)
          case "$base_match" in
            c)  sed "s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            s)  sed "s/^${pattern}/${replacement}/" "$in" > "$tmp_out" ;;
            e)  sed "s/${pattern}$/${replacement}/" "$in" > "$tmp_out" ;;
          esac
        fi
        mv "$tmp_out" "$out"
        echo "${c7}etxt: replaced '${pattern}' → '${replacement}' where $(_etxt_describe_match "$match" "$pattern") in ${out}${c0}"
        ;;
    esac
    # Deduplicate output
    rdl "$out"
  }
  # ── argument mode: all args provided ──────────────────────────────────────
  # etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]
  if [[ $# -ge 5 ]]; then
    local in="$1" pattern="$2" match="${3:l}" action="${4:l}" out="$5" replacement="${6:-}"
    local trash_file=""
    # If deleting in-place, auto-save removed lines to <filename>_removed.txt
    if [[ "$action" == "d" && "$in" == "$out" ]]; then
      trash_file="${in%.*}_removed.${in##*.}"
    fi
    _etxt_filter "$in" "$pattern" "$match" "$action" "$out" "$replacement" "$trash_file"
    return $?
  fi
  # ── interactive mode ──────────────────────────────────────────────────────
  echo "${c12}═══ etxt: interactive plaintext editor ═══${c0}"
  # 1. Input file
  read "in?${CLR[21]}What is the name of your file?
${c15}Filename: ${c0}"
  [[ -f "$in" ]] || { echo "${c1}File not found: $in${c0}"; return 1; }
  # 2. Pattern
  read "pattern?${CLR[21]}What is the pattern by which you would like to filter ${in}?
${c15}Pattern: ${c0}"
  # 3. Match type (with negation support)
  read "match?${CLR[21]}How should lines be matched against \"${pattern}\"?
  ${c0}C:${CLR[21]}  line contains ${c15}${pattern}${CLR[21]}
  ${c0}S:${CLR[21]}  line starts with ${c15}${pattern}${CLR[21]}
  ${c0}E:${CLR[21]}  line ends with ${c15}${pattern}${CLR[21]}
  ${c0}nC:${CLR[21]} line does ${c1}NOT${CLR[21]} contain ${c15}${pattern}${CLR[21]}
  ${c0}nS:${CLR[21]} line does ${c1}NOT${CLR[21]} start with ${c15}${pattern}${CLR[21]}
  ${c0}nE:${CLR[21]} line does ${c1}NOT${CLR[21]} end with ${c15}${pattern}${CLR[21]}
${c7}Selection: ${c0}"
  match="${match:l}"  # normalize to lowercase
  # 4. Action — phrased in terms of the match condition the user just chose
  local match_desc="$(_etxt_describe_match "$match" "$pattern")"
  read "action?${CLR[21]}If ${c15}${match_desc}${CLR[21]} then...
  ${c0}K:${CLR[21]} Keep that line
  ${c0}D:${CLR[21]} Delete that line
  ${c0}R:${CLR[21]} Replace the pattern within that line
${c7}Selection: ${c0}"
  action="${action:l}"  # normalize to lowercase
  # 4b. Replacement string (only for replace mode)
  local replacement=""
  if [[ "$action" == "r" ]]; then
    read "replacement?${c15}Replace \"${pattern}\" with: ${c0}"
  fi
  # 5. Output file (asked last)
  read "out_choice?${CLR[21]}Should the output overwrite ${c15}${in}${CLR[21]}? (Yy/Nn): ${c0}"
  local out
  if [[ "$out_choice" == [Yy]* ]]; then
    out="$in"
  else
    read "out?${c15}Output filename: ${c0}"
  fi
  # 5b. If deleting in-place, offer to save removed lines
  local trash_file=""
  if [[ "$action" == "d" && "$in" == "$out" ]]; then
    read "save_removed?${CLR[21]}Save removed lines to a separate file? (Yy/Nn): ${c0}"
    if [[ "$save_removed" == [Yy]* ]]; then
      local default_trash="${in%.*}_removed.${in##*.}"
      read "trash_file?${c15}Save to [${default_trash}]: ${c0}"
      [[ -z "$trash_file" ]] && trash_file="$default_trash"
    fi
  fi
  # ── Execute ──
  echo "${CLR[21]}Running: etxt \"$in\" \"$pattern\" \"$match\" \"$action\" \"$out\" \"$replacement\"${c0}"
  _etxt_filter "$in" "$pattern" "$match" "$action" "$out" "$replacement" "$trash_file"
}
rdl(){
  # rdl - rdl myfile.txt; remove duplicate lines (preserves first occurrence order)
  local file="$1"
  awk '!seen[$0]++' "${file}" > tmp && mv tmp "${file}"
}
rdlsrt(){
  # rdlsrt - rdlsrt myfile.txt; remove duplicate lines then sort in place
  local file="$1"
  awk '!seen[$0]++' "${file}" > tmp && mv tmp "${file}"
  sort "${file}" -o "${file}"
}
srt(){
  # srt - srt myfile.txt; sort file in place
  local file="$1"
  sort "${file}" -o "${file}"
}
walk_and_unblend(){
  local_unblend_dir
  for d in ./*(/N); do pushd "$d" >/dev/null && walk_and_unblend && popd >/dev/null; done
}
typeset -g BLENDER_KEY='Aq7#N2m!Dk5?R8x@'
typeset -g BLENDER_NAME_KEY='Bk_n9!'
typeset -g BLENDER_SENTINEL_LEN=32
typeset -gA EXT_MAP=(
  avif asm   gif gml   html hs    jpg jsx   jpeg jq
  json jl    js java   m4v md     mov ml    mp4 mat
  png php    py pl     sh sql     txt ttx   webp wat
)
_blend(){
  (( $# > 0 )) || { echo 'usage: _blend file [file ...]'; return 1; }
  local f; for f in "$@"; do [[ -f "$f" ]] || { echo "file not found: $f"; return 1; }; done
  python3 - "$BLENDER_KEY" "$BLENDER_SENTINEL_LEN" "$@" <<'PYEOF'
import sys, base64, zlib, hashlib, multiprocessing as mp
mp.set_start_method('fork', force=True)
from multiprocessing import Pool, cpu_count
KEY, SENTINEL_LEN, FILES = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
def fast_xor(d, k):
    kb = k.encode(); t = (kb*(len(d)//len(kb)+1))[:len(d)]
    return bytes(a^b for a,b in zip(d,t))
def blend_one(file):
    try:
        with open(file,'rb') as f:
            if len(f.readline().rstrip(b'\n')) == SENTINEL_LEN: return (file,'skip')
        with open(file,'rb') as f: data = f.read()
        enc = base64.b85encode(fast_xor(zlib.compress(data,1), KEY)).decode()
        sentinel = hashlib.sha256(data).hexdigest()[:SENTINEL_LEN]
        body = '\n'.join(enc[i:i+72] for i in range(0,len(enc),72))
        with open(file,'w') as f: f.write(sentinel+'\n'+body+'\n')
        return (file,'ok')
    except Exception as e: return (file,f'error: {e}')
if __name__ == '__main__':
    ok=skip=err=0
    with Pool(min(cpu_count(), len(FILES))) as p:
        for path,s in p.imap_unordered(blend_one, FILES, chunksize=4):
            if s == 'ok': ok += 1
            elif s == 'skip': skip += 1
            else:
                err += 1
                print(f'{path}: {s}', file=sys.stderr)
    if err: sys.exit(1)
    if ok == 0 and skip > 0: sys.exit(2)
    sys.exit(0)
PYEOF
}           # 1. _blend  — content blender (1+ files, parallel)
_unblend(){
  (( $# > 0 )) || { echo 'usage: _unblend file [file ...]'; return 1; }
  local f; for f in "$@"; do [[ -f "$f" ]] || { echo "file not found: $f"; return 1; }; done
  python3 - "$BLENDER_KEY" "$BLENDER_SENTINEL_LEN" "$@" <<'PYEOF'
import sys, base64, zlib, hashlib, multiprocessing as mp
mp.set_start_method('fork', force=True)
from multiprocessing import Pool, cpu_count
KEY, SENTINEL_LEN, FILES = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
def fast_xor(d, k):
    kb = k.encode(); t = (kb*(len(d)//len(kb)+1))[:len(d)]
    return bytes(a^b for a,b in zip(d,t))
def unblend_one(file):
    try:
        with open(file,'r') as f: lines = f.read().splitlines()
        if not lines or len(lines[0]) != SENTINEL_LEN: return (file,'skip')
        try: data = zlib.decompress(fast_xor(base64.b85decode(''.join(lines[1:])), KEY))
        except Exception: return (file,'skip')
        if hashlib.sha256(data).hexdigest()[:SENTINEL_LEN] != lines[0]: return (file,'skip')
        with open(file,'wb') as f: f.write(data)
        return (file,'ok')
    except Exception as e: return (file,f'error: {e}')
if __name__ == '__main__':
    ok=skip=err=0
    with Pool(min(cpu_count(), len(FILES))) as p:
        for path,s in p.imap_unordered(unblend_one, FILES, chunksize=4):
            if s == 'ok': ok += 1
            elif s == 'skip': skip += 1
            else:
                err += 1
                print(f'{path}: {s}', file=sys.stderr)
    if err: sys.exit(1)
    if ok == 0 and skip > 0: sys.exit(2)
    sys.exit(0)
PYEOF
}         # 2. _unblend  — content unblender (1+ files, parallel)
chext(){
  local f="$1"
  [[ -f "$f" ]] || { echo "file not found: $f"; return 1; }
  local ext="${f:e}" base="${f%.*}" new=""
  local pre post
  for pre post in "${(@kv)EXT_MAP}"; do
    if   [[ "$ext" == "$pre"  ]]; then new="${base}.${post}"; break
    elif [[ "$ext" == "$post" ]]; then new="${base}.${pre}";  break
    fi
  done
  [[ -z "$new" ]] && { echo "no mapping for .${ext}"; return 1; }
  mv "$f" "$new" && echo "$new"
}            # 3. chext  — swap a single file's extension via EXT_MAP (auto-direction)
_name_blender(){
  local f="$1"
  [[ -f "$f" ]] || { echo "file not found: $f"; return 1; }
  local dir="${f:h}" base="${f:t:r}" ext="${f:e}" newbase
  newbase=$(python3 - "$BLENDER_NAME_KEY" "$base" <<'PYEOF'
import sys, base64
key, name = sys.argv[1].encode(), sys.argv[2].encode()
t = (key*(len(name)//len(key)+1))[:len(name)]
xored = bytes(a^b for a,b in zip(name,t))
print(base64.b32encode(xored).decode().rstrip('=').lower())
PYEOF
)
  local new
  [[ -n "$ext" ]] && new="${dir}/${newbase}.${ext}" || new="${dir}/${newbase}"
  mv "$f" "$new" && echo "$new"
}    # 4. _name_blender  — rename basename via XOR + base32
_name_unblender(){
  local f="$1"
  [[ -f "$f" ]] || { echo "file not found: $f"; return 1; }
  local dir="${f:h}" base="${f:t:r}" ext="${f:e}" newbase
  newbase=$(python3 - "$BLENDER_NAME_KEY" "$base" <<'PYEOF'
import sys, base64
key = sys.argv[1].encode()
enc = sys.argv[2].upper()
pad = (-len(enc)) % 8
data = base64.b32decode(enc + '=' * pad)
t = (key*(len(data)//len(key)+1))[:len(data)]
print(bytes(a^b for a,b in zip(data,t)).decode())
PYEOF
)
  local new
  [[ -n "$ext" ]] && new="${dir}/${newbase}.${ext}" || new="${dir}/${newbase}"
  mv "$f" "$new" && echo "$new"
}  # 5. _name_unblender  — rename basename via XOR + base32
blend(){
  local f="$1"
  [[ -f "$f" ]] || { echo 'usage: blend file'; return 1; }
  case "${f:e}" in
    html|json|js|py|sh|txt)
      _blend "$f"
      local rc=$?
      (( rc == 1 )) && return 1
      (( rc == 2 )) && { echo "$f"; return 0; }   # already blended → skip B & C
      ;;
  esac
  f=$(_name_blender "$f")    || return $?
  f=$(chext "$f")            || return $?
  echo "$f"
}            # 6. blend — single-file orchestrator (A → B → C); A skipped for non-text exts
unblend(){
  local f="$1"
  [[ -f "$f" ]] || { echo 'usage: unblend file'; return 1; }
  case "${f:e}" in
    hs|jl|java|pl|sql|ttx)
      _unblend "$f"
      local rc=$?
      (( rc == 1 )) && return 1
      (( rc == 2 )) && { echo "$f"; return 0; }   # already unblended → skip B & C
      f=$(_name_unblender "$f")  || return $?
      f=$(chext "$f")            || return $?
      echo "$f"
      ;;
    asm|gml|jsx|jq|md|ml|mat|php|wat)
      local rc=$?
      (( rc == 1 )) && return 1
      (( rc == 2 )) && { echo "$f"; return 0; }   # already unblended → skip B & C
      f=$(_name_unblender "$f")  || return $?
      f=$(chext "$f")            || return $?
      echo "$f"
      ;;
    *)
      echo "unblend: refusing to operate on non-blended extension .${f:e}" >&2
      return 1
      ;;
  esac
}          # 7. unblend — single-file orchestrator (A → B → C); refuses pre-blend exts
blend_dir(){
  local files text_files pre post f
  files=(); text_files=()
  for pre post in "${(@kv)EXT_MAP}"; do for f in "$PWD"/*."$pre"(N); do
    files+=("$f")
    case "$pre" in html|json|js|py|sh|txt) text_files+=("$f") ;; esac
  done; done
  (( ${#files} == 0 )) && { echo "no pre-blend files in $PWD"; return 0; }
  if (( ${#text_files} > 0 )); then
    echo "  1. Content blend (${#text_files} text files; ${#files} total)"
    _blend "${text_files[@]}"
    local rc=$?
    (( rc == 1 )) && return 1
  else
    echo "  1. Content blend skipped (no text files; ${#files} media files)"
  fi
  echo "  2. Renaming basenames"
  local renamed=() new
  for f in "${files[@]}"; do new=$(_name_blender "$f") && renamed+=("$new"); done
  echo "  3. Swapping extensions"
  for f in "${renamed[@]}"; do chext "$f" >/dev/null; done
}
unblend_dir(){
  local files text_files pre post f ext
  files=(); text_files=()
  for pre post in "${(@kv)EXT_MAP}"; do for f in "$PWD"/*."$post"(N); do
    files+=("$f")
    case "$post" in hs|jl|java|pl|sql|ttx) text_files+=("$f") ;; esac
  done; done
  (( ${#files} == 0 )) && { echo "no blended files in $PWD"; return 0; }
  if (( ${#text_files} > 0 )); then
    echo "  1. Content unblend (${#text_files} text files; ${#files} total)"
    _unblend "${text_files[@]}"
    local rc=$?
    (( rc == 1 )) && return 1
  else
    echo "  1. Content unblend skipped (no text files; ${#files} media files)"
  fi
  echo "  2. Restoring basenames"
  local renamed=() new
  for f in "${files[@]}"; do new=$(_name_unblender "$f") && renamed+=("$new"); done
  echo "  3. Swapping extensions"
  for f in "${renamed[@]}"; do chext "$f" >/dev/null; done
}
blend_all_dirs(){
  local skip_children=true; local -a skip_these_dirs=( "${four}" )
  rcf "$one" blend_dir "${skip_these_dirs[@]}" 
}
unblend_all_dirs(){
  local skip_children=true; local -a skip_these_dirs=( "${four}" )
  rcf "$one" unblend_dir "${skip_these_dirs[@]}" 
}
blend_rc(){ 
#  local skip_children=true; local -a skip_these_dirs=( "${PWD}/ds" )
  none="none"
  local skip_children=true; local -a skip_these_dirs=( "$none" )
  rcf "${PWD}" blend_dir "${skip_these_dirs[@]}"
}
unblend_rc(){
#  local skip_children=true; local -a skip_these_dirs=( "${PWD}/ds" )
  none="none"
  local skip_children=true; local -a skip_these_dirs=( "$none" )
  rcf "${PWD}" unblend_dir "${skip_these_dirs[@]}"
}
bl(){
  local n="$1"; shift
  case "$n" in
    1) blend   "$@" ;;
    2) unblend "$@" ;;
    3) blend_dir ;;
    4) unblend_dir ;;
    5) blend_rc ;;
    6) unblend_rc ;; 
    *) echo "usage: bl {1|2} file"; return 1 ;;
  esac
}
detab(){ 
  # Strict detabbing
  # perl -i -pe 'BEGIN{undef $/;} s/\t*\n\t*/\n/g' "$1"
  # removing all whitespace surrounding \n
  perl -i -pe 'BEGIN{undef $/;} s/[ \t]*(?:\n[ \t]*)+/\n/g' "$1" 
}
etxt(){
  # Edit text files by keeping, deleting, or replacing lines based on patterns.
  # Supports negation: match lines that DON'T contain/start/end with a pattern.
  #
  # ── Interactive mode ──
  #   etxt                     # prompts for everything
  #
  # ── Argument mode ──
  #   etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]
  #         $1      $2         $3       $4       $5        $6
  #
  #   $1 = input file
  #   $2 = pattern to match against
  #   $3 = match type:  c  = line contains $pattern
  #                     s  = line starts with $pattern
  #                     e  = line ends with $pattern
  #                     nc = line does NOT contain $pattern
  #                     ns = line does NOT start with $pattern
  #                     ne = line does NOT end with $pattern
  #   $4 = action:  k = keep matching lines
  #                 d = delete matching lines
  #                 r = replace $pattern with $replacement in matching lines
  #   $5 = output file (use same path as $1 to edit in place)
  #   $6 = replacement string (required only when $4 = r)
  # Examples:
  #   etxt urls.txt "google.com" c d urls_clean.txt
  #       → deletes lines containing "google.com", writes to urls_clean.txt
  #   etxt data.txt "http" s k data.txt
  #       → keeps only lines starting with "http", edits in place
  #   etxt log.txt "error" c r log.txt "warning"
  #       → replaces "error" with "warning" on all lines
  #   etxt urls.txt ".jpg" ne k urls.txt
  #       → keeps only lines that do NOT end with ".jpg" (drops jpg lines)
  #   etxt data.txt "DEBUG" ns d data.txt
  #       → deletes lines that do NOT start with "DEBUG" (keeps only DEBUG lines)
  echo 'etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]'
  # ── subfunctions ──────────────────────────────────────────────────────────
  _etxt_build_grep(){
    # sets up grep flags based on match type
    # Sets shell vars: _grep_type (F or E), _grep_pattern, _grep_negate (0 or 1)
    # Args: $1=match_type  $2=pattern
    local match="$1" pattern="$2"
    _grep_negate=0  # 0 = normal match, 1 = negated (line does NOT match)
    # Strip leading 'n' for negation:  nc→c, ns→s, ne→e
    local base_match="$match"
    if [[ "$match" == n* ]]; then
      _grep_negate=1
      base_match="${match#n}"
    fi
    # 'c' (contains): use grep -F (fixed string, safe with special chars)
    # 's' (starts) / 'e' (ends): use grep -E (regex for ^/$ anchors)
    case "$base_match" in
      c)  _grep_type="F";  _grep_pattern="$pattern" ;;
      s)  _grep_type="E";  _grep_pattern="^${pattern}" ;;
      e)  _grep_type="E";  _grep_pattern="${pattern}$" ;;
    esac
  }
  _etxt_grep(){
    # run grep using the vars set by _etxt_build_grep
    # Outputs matching (or non-matching, if negated) lines to stdout
    # Args: $1=input_file
    local input="$1"
    local invert_flag=""
    (( _grep_negate )) && invert_flag="-v"
    if [[ "$_grep_type" == "F" ]]; then
      grep -F $invert_flag -e "$_grep_pattern" "$input" 2>/dev/null
    else
      grep -E $invert_flag -- "$_grep_pattern" "$input" 2>/dev/null
    fi
  }
  _etxt_describe_match(){
    # human-readable description of match condition
    # Used in prompts and log output so the user sees what will happen
    # Args: $1=match  $2=pattern
    local match="$1" pattern="$2"
    case "$match" in
      c)  echo "line contains \"${pattern}\"" ;;
      s)  echo "line starts with \"${pattern}\"" ;;
      e)  echo "line ends with \"${pattern}\"" ;;
      nc) echo "line does NOT contain \"${pattern}\"" ;;
      ns) echo "line does NOT start with \"${pattern}\"" ;;
      ne) echo "line does NOT end with \"${pattern}\"" ;;
    esac
  }
  _etxt_filter(){
    # the core engine — does the actual filtering/replacing
    # Args: $1=in $2=pattern $3=match $4=action $5=out $6=replacement $7=trash_file
    local in="$1" pattern="$2" match="$3" action="$4" out="$5" replacement="$6" trash_file="$7"
    local tmp_out="$(mktemp)"
    # Build grep vars (_grep_type, _grep_pattern, _grep_negate)
    _etxt_build_grep "$match" "$pattern"
    # Base match type without negation prefix (for sed operations)
    local base_match="$match"
    [[ "$match" == n* ]] && base_match="${match#n}"
    case "$action" in
      k)  # ── KEEP: retain only lines that match the condition ──
        _etxt_grep "$in" > "$tmp_out"
        mv "$tmp_out" "$out"
        echo "${c7}etxt: kept lines where $(_etxt_describe_match "$match" "$pattern") → ${out}${c0}"
        ;;
      d)  # ── DELETE: remove lines that match the condition ──
        # Save the lines we're about to delete (if trash_file requested)
        if [[ -n "$trash_file" ]]; then
          _etxt_grep "$in" > "$trash_file"
          echo "${CLR[21]}etxt: removed lines saved → ${trash_file}${c0}"
        fi
        # Flip negate to get the OPPOSITE set (lines we keep)
        _grep_negate=$(( 1 - _grep_negate ))
        _etxt_grep "$in" | awk '!seen[$0]++' > "$tmp_out"
        mv "$tmp_out" "$out"
        echo "${c7}etxt: deleted lines where $(_etxt_describe_match "$match" "$pattern") → ${out}${c0}"
        ;;
      r)  # ── REPLACE: substitute pattern with replacement ──
        if [[ -z "$replacement" ]]; then
          echo "${c1}etxt error: replace mode requires a replacement string${c0}"
          rm -f "$tmp_out"
          return 1
        fi
        if (( _grep_negate )); then
          # Negated: replace only on lines that DON'T match the base condition
          # sed address with ! = apply to non-matching lines only
          case "$base_match" in
            c)  sed "/${pattern}/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            s)  sed "/^${pattern}/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            e)  sed "/${pattern}$/!s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
          esac
        else
          # Normal: replace on all lines (sed processes line by line)
          case "$base_match" in
            c)  sed "s/${pattern}/${replacement}/g" "$in" > "$tmp_out" ;;
            s)  sed "s/^${pattern}/${replacement}/" "$in" > "$tmp_out" ;;
            e)  sed "s/${pattern}$/${replacement}/" "$in" > "$tmp_out" ;;
          esac
        fi
        mv "$tmp_out" "$out"
        echo "${c7}etxt: replaced '${pattern}' → '${replacement}' where $(_etxt_describe_match "$match" "$pattern") in ${out}${c0}"
        ;;
    esac
    # Deduplicate output
    rdl "$out"
  }
  # ── argument mode: all args provided ──────────────────────────────────────
  # etxt "$in" "$pattern" "$match" "$action" "$out" ["$replacement"]
  if [[ $# -ge 5 ]]; then
    local in="$1" pattern="$2" match="${3:l}" action="${4:l}" out="$5" replacement="${6:-}"
    local trash_file=""
    # If deleting in-place, auto-save removed lines to <filename>_removed.txt
    if [[ "$action" == "d" && "$in" == "$out" ]]; then
      trash_file="${in%.*}_removed.${in##*.}"
    fi
    _etxt_filter "$in" "$pattern" "$match" "$action" "$out" "$replacement" "$trash_file"
    return $?
  fi
  # ── interactive mode ──────────────────────────────────────────────────────
  echo "${c12}═══ etxt: interactive plaintext editor ═══${c0}"
  # 1. Input file
  read "in?${CLR[21]}What is the name of your file?
${c15}Filename: ${c0}"
  [[ -f "$in" ]] || { echo "${c1}File not found: $in${c0}"; return 1; }
  # 2. Pattern
  read "pattern?${CLR[21]}What is the pattern by which you would like to filter ${in}?
${c15}Pattern: ${c0}"
  # 3. Match type (with negation support)
  read "match?${CLR[21]}How should lines be matched against \"${pattern}\"?
  ${c0}C:${CLR[21]}  line contains ${c15}${pattern}${CLR[21]}
  ${c0}S:${CLR[21]}  line starts with ${c15}${pattern}${CLR[21]}
  ${c0}E:${CLR[21]}  line ends with ${c15}${pattern}${CLR[21]}
  ${c0}nC:${CLR[21]} line does ${c1}NOT${CLR[21]} contain ${c15}${pattern}${CLR[21]}
  ${c0}nS:${CLR[21]} line does ${c1}NOT${CLR[21]} start with ${c15}${pattern}${CLR[21]}
  ${c0}nE:${CLR[21]} line does ${c1}NOT${CLR[21]} end with ${c15}${pattern}${CLR[21]}
${c7}Selection: ${c0}"
  match="${match:l}"  # normalize to lowercase
  # 4. Action — phrased in terms of the match condition the user just chose
  local match_desc="$(_etxt_describe_match "$match" "$pattern")"
  read "action?${CLR[21]}If ${c15}${match_desc}${CLR[21]} then...
  ${c0}K:${CLR[21]} Keep that line
  ${c0}D:${CLR[21]} Delete that line
  ${c0}R:${CLR[21]} Replace the pattern within that line
${c7}Selection: ${c0}"
  action="${action:l}"  # normalize to lowercase
  # 4b. Replacement string (only for replace mode)
  local replacement=""
  if [[ "$action" == "r" ]]; then
    read "replacement?${c15}Replace \"${pattern}\" with: ${c0}"
  fi
  # 5. Output file (asked last)
  read "out_choice?${CLR[21]}Should the output overwrite ${c15}${in}${CLR[21]}? (Yy/Nn): ${c0}"
  local out
  if [[ "$out_choice" == [Yy]* ]]; then
    out="$in"
  else
    read "out?${c15}Output filename: ${c0}"
  fi
  # 5b. If deleting in-place, offer to save removed lines
  local trash_file=""
  if [[ "$action" == "d" && "$in" == "$out" ]]; then
    read "save_removed?${CLR[21]}Save removed lines to a separate file? (Yy/Nn): ${c0}"
    if [[ "$save_removed" == [Yy]* ]]; then
      local default_trash="${in%.*}_removed.${in##*.}"
      read "trash_file?${c15}Save to [${default_trash}]: ${c0}"
      [[ -z "$trash_file" ]] && trash_file="$default_trash"
    fi
  fi
  # ── Execute ──
  echo "${CLR[21]}Running: etxt \"$in\" \"$pattern\" \"$match\" \"$action\" \"$out\" \"$replacement\"${c0}"
  _etxt_filter "$in" "$pattern" "$match" "$action" "$out" "$replacement" "$trash_file"
}
list(){
  local LS=$(ls -p | grep -v '/' | sed 's/^/    /')
  echo "${c15}Files within cd: 
${CLR[21]}$LS${c0}"
}
search(){
  mdfind "${1}"
}
search_for_string(){
  if (( $# < 1 )); then
    print -u2 "usage: search_for_string <string> [path]"
    return 1
  fi
  local string="$1"
  local path="${2:-/}"
  sudo grep -rlIF -- "$string" "$path" 2>/dev/null
}
_pp_split(){
  comment(){
    :
    # -------------------------------------------------------------------------
    # _pp_split "$@"  -> fills globals _pp_targets[] and _pp_pairs[]
    #   Leading args that are EXISTING paths become targets; the first arg that
    #   isn't an existing path flips to pat/repl mode and everything from there
    #   on is a pair. So all of these split the same way:
    #       f a b            targets=(f)        pairs=(a b)
    #       *.pdf a b        targets=(1.pdf..)  pairs=(a b)
    #       a b              targets=()         pairs=(a b)
    #   If a PATTERN happens to also be a filename, separate explicitly:
    #       PERL file1 file2 -- pat repl
    # -------------------------------------------------------------------------
  }
  emulate -L zsh
  typeset -ga _pp_targets=() _pp_pairs=()
  local a collecting=1 sep=0
  for a in "$@"; do [[ $a == '--' ]] && sep=1; done
  if (( sep )); then
    for a in "$@"; do
      if (( collecting )); then
        [[ $a == '--' ]] && { collecting=0; continue }
        _pp_targets+=( "$a" )
      else
        _pp_pairs+=( "$a" )
      fi
    done
  else
    for a in "$@"; do
      if (( collecting )) && [[ -e $a ]]; then
        _pp_targets+=( "$a" )
      else
        collecting=0
        _pp_pairs+=( "$a" )
      fi
    done
  fi
  return 0
}
_pp_delim(){
  comment(){
    :
    # _pp_delim pat repl ...  -> a s///-delimiter that appears in NONE of them.
    # Keeps  a|b  alternations and  $1  backrefs working instead of forcing you
    # to escape the delimiter by hand (the old hard-coded s|…|…|g broke on any
    # pattern containing a pipe).
  }
  emulate -L zsh
  local d all="$*"
  for d in '|' '#' '%' '!' '@' '~' '^' ',' ';' '+' '='; do
    [[ $all != *"$d"* ]] && { print -r -- "$d"; return 0 }
  done
  return 1
}
_pp_fill_pairs(){
  comment(){
    :
    # Completes the global _pp_pairs[] interactively: prompts for everything if
    # empty, or just for the missing replacement if the count came out odd.
  }
  emulate -L zsh
  local fn=${1:-PERL} p r
  if (( ${#_pp_pairs} == 0 )); then
    print -r -- "${fn}: no substitutions given — enter them (blank pattern = done)"
    while :; do
      read "p?  find    : " || break
      [[ -z $p ]] && break
      read "r?  replace : "
      _pp_pairs+=( "$p" "$r" )
    done
  elif (( ${#_pp_pairs} % 2 )); then
    print -r -- "${fn}: '${_pp_pairs[-1]}' has no replacement."
    read "r?  replace '${_pp_pairs[-1]}' with (blank = delete it): " || return 1
    _pp_pairs+=( "$r" )
  fi
  (( ${#_pp_pairs} ))
}
_pp_script(){
  comment(){
    :
    # _pp_script pat repl [pat repl ...]  -> "s#a#b#g;s#c#d#g" on stdout
  }
  emulate -L zsh
  local d i
  d=$(_pp_delim "$@") || { print -u2 "!! every candidate delimiter appears in your patterns"; return 1 }
  local -a expr=()
  for (( i = 1; i <= $#; i += 2 )); do
    expr+=( "s${d}${@[i]}${d}${@[i+1]}${d}g" )
  done
  print -r -- "${(j:;:)expr}"
}
_PERL(){
  comment(){
    :
    # -------------------------------------------------------------------------
    # PERL — bulk-RENAME files by applying perl s|||g subs to the FILENAME.
    #
    #   PERL [-y] [-n] [files...] [--] pat1 repl1 [pat2 repl2 ...]
    #
    #   files    any mix of paths/globs (already expanded by zsh). Omit them and
    #            it falls back to every regular file in $PWD (the old behaviour),
    #            after asking you.
    #   -y       skip the confirmation prompt
    #   -n       dry run: show the plan, rename nothing
    #   --       explicit end of the file list (use when a pattern is also a
    #            filename)
    #
    #   These are all equivalent:
    #       PERL *.pdf _rebuilt ''
    #       for f in *.pdf(N); do PERL "$f" _rebuilt ''; done
    #       f=example.pdf; PERL "$f" _rebuilt ''
    #       PERL _rebuilt ''                    # -> every file in $PWD
    #
    #   Only the BASENAME is substituted, so dir/ prefixes can't be mangled.
    #   Confirmation is asked when the plan touches >1 file, or PERL_CONFIRM=1.
    # -------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local yes=0 dry=0
  while (( $# )); do
    case $1 in
      -y|--yes)     yes=1; shift ;;
      -n|--dry-run) dry=1; shift ;;
      -h|--help)
        print -r -- 'usage: PERL [-y] [-n] [files...] [--] pat1 repl1 [pat2 repl2 ...]'
        print -r -- '       no files = every regular file in $PWD;  blank repl = delete'
        return 0 ;;
      *) break ;;
    esac
  done
  _pp_split "$@"
  local -a targets=( "${_pp_targets[@]}" ) pairs=( "${_pp_pairs[@]}" )
  # ── targets ──────────────────────────────────────────────────────────────
  if (( ${#targets} == 0 )); then
    local reply_t t
    read "reply_t?PERL: files to rename (glob ok, blank = ALL files in ${PWD:t}/): " || return 1
    if [[ -n $reply_t ]]; then
      for t in ${(z)reply_t}; do
        t=${(Q)t}
        targets+=( ${~t}(N) )
      done
      (( ${#targets} )) || { print -u2 "PERL: nothing matched: $reply_t"; return 1 }
    else
      targets=( *(.N) )
      (( ${#targets} )) || { print -u2 "PERL: no regular files in $PWD"; return 1 }
    fi
  fi
  # ── pattern/replacement pairs ────────────────────────────────────────────
  _pp_pairs=( "${pairs[@]}" )
  _pp_fill_pairs PERL || { print -r -- "PERL: nothing to do."; return 0 }
  pairs=( "${_pp_pairs[@]}" )
  local script
  script=$(_pp_script "${pairs[@]}") || return 2
  # ── build the plan ───────────────────────────────────────────────────────
  local -a from=() to=()
  local f dir base new dst
  for f in "${targets[@]}"; do
    [[ -f $f || -d $f ]] || { print -u2 "PERL: no such file: $f"; continue }
    dir=${f:h}; base=${f:t}
    new=$(print -rn -- "$base" | command perl -0pe "$script") || {
      print -u2 "PERL: perl failed on '$base'"; return 1 }
    [[ -n $new && $new != "$base" ]] || continue
    [[ $f == */* ]] && dst="$dir/$new" || dst="$new"
    if [[ -e $dst ]]; then
      print -u2 "PERL: skip '$f' -> '$dst' (target exists)"; continue
    fi
    if (( ${to[(I)$dst]} )); then
      print -u2 "PERL: skip '$f' -> '$dst' (collides with another rename)"; continue
    fi
    from+=( "$f" ); to+=( "$dst" )
  done
  if (( ${#from} == 0 )); then
    print -r -- "PERL: nothing to rename  [${script}]  (${#targets} file(s) checked)"
    return 0
  fi
  # ── preview / confirm / execute ──────────────────────────────────────────
  local i
  print -r -- "PERL: ${script}"
  for (( i = 1; i <= ${#from}; i++ )); do
    print -r -- "  ${from[i]} -> ${to[i]}"
  done
  (( dry )) && { print -r -- "PERL: dry run — nothing renamed"; return 0 }
  if (( ! yes )) && { (( ${#from} > 1 )) || (( ${PERL_CONFIRM:-0} )) }; then
    local ok
    read "ok?PERL: rename ${#from} file(s)? [Y/n]: " || return 1
    [[ -z $ok || $ok == [Yy]* ]] || { print -r -- "PERL: aborted."; return 0 }
  fi
  local n=0
  for (( i = 1; i <= ${#from}; i++ )); do
    mv -- "${from[i]}" "${to[i]}" && (( n++ ))
  done
  print -r -- "PERL: renamed $n file(s)"
}
_perl(){
  comment(){
    :
    # -------------------------------------------------------------------------
    # perl — in-place CONTENT edit (perl -i -0pe) of one or more files.
    #
    #   perl [-y] [-n] [files...] [--] pat1 repl1 [pat2 repl2 ...]
    #
    #   Same argument splitting as PERL, so all of these work:
    #       perl *.txt foo bar
    #       for f in *.txt(N); do perl "$f" foo bar; done
    #       f=notes.txt; perl "$f" foo bar
    #       perl foo bar                     # prompts for the file(s)
    #
    #   -n            dry run: print how many lines each sub would change
    #   -y            skip the confirmation prompt
    #   PERL_BAK=1    keep <file>.bak backups
    #   Files are NOT defaulted to "everything in $PWD" — too destructive.
    #   A first arg starting with '-' (other than the flags above) is passed
    #   straight through to the real perl, so `perl -e '…'` still works.
    # -------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  # passthrough to the real perl for genuine perl invocations
  if [[ $1 == -* && $1 != (-y|--yes|-n|--dry-run|-h|--help|--) ]]; then
    command perl "$@"
    return $?
  fi
  local yes=0 dry=0
  while (( $# )); do
    case $1 in
      -y|--yes)     yes=1; shift ;;
      -n|--dry-run) dry=1; shift ;;
      -h|--help)
        print -r -- 'usage: perl [-y] [-n] [files...] [--] pat1 repl1 [pat2 repl2 ...]'
        print -r -- '       edits file CONTENT in place;  PERL_BAK=1 keeps .bak copies'
        return 0 ;;
      *) break ;;
    esac
  done
  _pp_split "$@"
  local -a targets=( "${_pp_targets[@]}" ) pairs=( "${_pp_pairs[@]}" )
  # ── targets ──────────────────────────────────────────────────────────────
  if (( ${#targets} == 0 )); then
    local reply_t t
    read "reply_t?perl: file(s) to edit (glob ok): " || return 1
    for t in ${(z)reply_t}; do
      t=${(Q)t}
      targets+=( ${~t}(N) )
    done
    (( ${#targets} )) || { print -u2 "perl: no files given"; return 2 }
  fi
  local -a files=()
  local f
  for f in "${targets[@]}"; do
    if [[ -f $f && -r $f ]]; then files+=( "$f" )
    else print -u2 "perl: skipping '$f' (not a readable regular file)"; fi
  done
  (( ${#files} )) || { print -u2 "perl: nothing to edit"; return 1 }
  # ── pattern/replacement pairs ────────────────────────────────────────────
  _pp_pairs=( "${pairs[@]}" )
  _pp_fill_pairs perl || { print -r -- "perl: nothing to do."; return 0 }
  pairs=( "${_pp_pairs[@]}" )
  local script
  script=$(_pp_script "${pairs[@]}") || return 2
  # ── dry run: count hits, change nothing ──────────────────────────────────
  if (( dry )); then
    print -r -- "perl: ${script}   (dry run)"
    for f in "${files[@]}"; do
      print -rn -- "  $f: "
      command perl -0ne "my \$o = \$_; ${script}; print(\$o eq \$_ ? \"unchanged\n\" : \"WOULD CHANGE\n\")" "$f" \
        || print -r -- "?"
    done
    return 0
  fi
  # ── confirm / execute ────────────────────────────────────────────────────
  print -r -- "perl: ${script}"
  print -r -- "  on: ${(j:, :)${(@)files:t}}"
  if (( ! yes )) && { (( ${#files} > 1 )) || (( ${PERL_CONFIRM:-0} )) }; then
    local ok
    read "ok?perl: edit ${#files} file(s) in place? [Y/n]: " || return 1
    [[ -z $ok || $ok == [Yy]* ]] || { print -r -- "perl: aborted."; return 0 }
  fi
  local -a iflag=( -i )
  (( ${PERL_BAK:-0} )) && iflag=( -i.bak )
  command perl $iflag -0pe "$script" "${files[@]}" || return $?
  print -r -- "perl: edited ${#files} file(s)"
}
splitter(){
	local src="${1:-$f}" 
	local arg="$2" 
	if [[ -z "$arg" ]]; then vared -p "Enter filter keyword: " arg; fi
	if [[ -z "$src" && -z "$arg" ]]; then echo "Usage: splitter {source_file} {filter_word}" && return 1; fi
	local od="/Users/henryblair/Documents/Maimo_Work/3_VE/src_txt" 
	local ogc_dir="${od}/og_copies" 
	mkdir -p -- "$ogc_dir" && mkdir -p -- "$od"
	local root="${od}/${src:r}" 
	retained="${root}_retained_${arg}.txt" 
	removed="${root}_removed_${arg}.txt" 
	cp -- "$src" "$retained" && cp -- "$src" "$removed"
	local ogc="${ogc_dir}/${src:t}" 
	mv -- "$src" "$ogc"
	sed -i '' "/${arg}/\!d" "$retained"
	sed -i '' "/${arg}/d" "$removed"
	slq
	open -- "$retained" "$removed"
}
regex() {
    setopt localoptions no_bang_hist

    echo "${c314}══════════════════════════════════════════\n            ${bold}REGEX BUILDER HELPER{$bold_off}          \n══════════════════════════════════════════${c0}"
    echo "Select and combine search parameters:${c534}"
    echo "   A [text] : Lines starting with text"
    echo "  !A [text] : Lines NOT starting with..."
    echo "   B [text] : Lines ending with text"
    echo "  !B [text] : Lines NOT ending with..."
    echo "   C [text] : Lines containing text"
    echo "  !C [text] : Lines NOT containing...${c0}"
    echo ""
    echo "Example: A foo !B bar"
    echo -n "Selection: ${c250}${bold}"
    read -r selection && printf "${bold_off}${c0}"

    # Split input into an array using Zsh word splitting
    local -a tokens
    tokens=(${(z)selection})

    local start_pattern=""
    local end_pattern=""
    local neg_lookaheads=""
    local contains_pattern=""

    local i=1
    while (( i <= ${#tokens} )); do
        local key="${tokens[i]}"
        local val="${tokens[i+1]}"
        
        case "$key" in
            A)     start_pattern="^${val}" ; ((i+=2)) ;;
            \!A)   start_pattern="^(?!${val})" ; ((i+=2)) ;;
            B)     end_pattern="${val}$" ; ((i+=2)) ;;
            \!B)   end_pattern="(?!.*${val}$)" ; ((i+=2)) ;;
            C)     contains_pattern="${contains_pattern}.*${val}" ; ((i+=2)) ;;
            \!C)   neg_lookaheads="${neg_lookaheads}(?!.*${val})" ; ((i+=2)) ;;
            *)     ((i+=1)) ;;
        esac
    done

    # Assemble the regex components (PCRE compatible, great for grep -P or modern languages)
    local final_regex="^${neg_lookaheads}${start_pattern#^}${contains_pattern}${end_pattern}"

    # Clean up duplicate anchors if any occurred
    final_regex=$(echo "$final_regex" | sed 's/\^\^/\^/g')

    echo ""
    echo "Generated Regex:"
    echo "$final_regex"
    echo -n "$final_regex" | pbcopy
    echo "Copied to clipboard via pbcopy!"
}
