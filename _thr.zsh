#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                                Script Fcns                               ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
a(){
  for a in "${1}"; do osascript -e "tell application \"$a\" to activate"; done
}
afl() {
  [[ -n $1 ]] || { print -u2 "afl: usage: afl FILE TEXT"; return 1 }
  local t; t=$(mktemp) || return
  { print -r -- "${2-}"; [[ -f $1 ]] && cat -- "$1" } >| "$t" && cat -- "$t" >| "$1"
  rm -f -- "$t"
}
_alias(){
  local src="$1" dest="$2"
  if [[ -z "$src" || -z "$dest" ]]; then
    echo "${c0}'_alias' must be used like this:\n${c21}    _alias \"path/to/source\" \"path/to/dest\"${c0}"
    return 1
  fi
  echo "${c7}Creating alias for $src ${c15}and saving to $dest${c0}"
  ln -s "${src}" "${dest}/$(basename "${src}")_alias"
}
all() {
  [[ -n $1 ]] || { print -u2 "all: usage: all FILE TEXT"; return 1 }
  # if file is non-empty and lacks a trailing newline, add one first
  [[ -s $1 && -n $(tail -c1 -- "$1") ]] && print >> "$1"
  print -r -- "${2-}" >> "$1"
}
apps(){
  cd /Applications
}
brew_probs(){
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
}
build_pages(){
  # Creates a text file of URLs by replacing {page} in a template URL
  # with incrementing page numbers.
  #
  # Usage: build_pages [output_file]
  #   If no output_file given, defaults to "pages.txt" in cd
  #
  # Prompts for:
  #   - URL template (use {page} as placeholder)
  #   - Number of pages
  #   - Interval between page numbers (default: 1)
  #   - Starting page number (default: 1)
  local pf="${1:-pages.txt}"
  echo "${c12}═══ build_pages ═══${c0}"
  read "_url?${c15}URL with {page}: ${c0}"
  read "_num?${c15}Number of Pages: ${c0}"
  read "_interval?${c15}Interval: ${c0}"
  
  [[ -z "$_interval" ]] && _interval=1
  echo -n "${c15}Starting page number?${c0} (default: 1)\nStart at: "
  read _start
  [[ -z "$_start" ]] && _start=1
  local _n=$_start _c=0
  while (( _c < _num )); do
    echo "${_url//\{page\}/${_n}}" >> "${pf}"
    (( _n += _interval, _c++ ))
  done
  echo "${c7}Generated ${_num} URLs → ${pf}${c0}"
  echo -n "${c15}Do you want to add more? (Yy/Nn)${c0}\nSelection: "
  read mode
  case $mode in
    [Yy]*) build_pages "$pf" ;;
    [Nn]*) ;;
  esac
  echo "${c10}Done building pages.${c0}"
}
change_dates(){
  # ── help flag ────────────────────────────────────────────────────────────
  if [[ "${1}" == "h" || "${1}" == "help" || "${1}" == "-h" || "${1}" == "-help" || "${1}" == "--help" ]]; then
    echo "change_dates
For every file in a given directory, assigns randomised macOS timestamps:
  • Date Created     → random datetime between 2021-01-01 and 2024-12-31
  • Date Added       → always same as Date Created
  • Date Modified    → 50% chance: same as Created
                       50% chance: later random datetime up to 2025-03-31
  • Date Last Opened → always same as Date Modified
Usage:
  change_dates           # operates on current directory
  change_dates ${HOME}/docs    # operates on a given directory"
    return 0
  fi
  # ── resolve target directory ─────────────────────────────────────────────
  local target_dir="${1:-.}"
  target_dir="${target_dir%/}"
  if [[ ! -d "$target_dir" ]]; then
    echo "❌  Not a directory: $target_dir" >&2
    return 1
  fi
  target_dir="$(cd "$target_dir" && pwd)"
  # ── epoch boundaries ─────────────────────────────────────────────────────
  local epoch_created_min epoch_created_max epoch_modified_max
  epoch_created_min=$(python3 -c "import datetime; print(int(datetime.datetime(2021,1,1,0,0,0).timestamp()))")
  epoch_created_max=$(python3 -c "import datetime; print(int(datetime.datetime(2024,12,31,23,59,59).timestamp()))")
  epoch_modified_max=$(python3 -c "import datetime; print(int(datetime.datetime(2025,3,31,23,59,59).timestamp()))")
  # ── helpers ──────────────────────────────────────────────────────────────
  _rand_epoch(){
    local lo=$1 hi=$2
    local range=$(( hi - lo + 1 ))
    echo $(( lo + ( (RANDOM * 32768 + RANDOM) % range ) ))
  }
  _epoch_to_touch(){
    python3 -c "
import datetime, sys
print(datetime.datetime.fromtimestamp(int(sys.argv[1])).strftime('%Y%m%d%H%M.%S'))
" "$1"
  }
  _epoch_to_setfile(){
    python3 -c "
import datetime, sys
print(datetime.datetime.fromtimestamp(int(sys.argv[1])).strftime('%m/%d/%Y %H:%M:%S'))
" "$1"
  }
  # Write a CF 64-bit LE float xattr (8 bytes) via ctypes setxattr.
  # Used for: kMDItemDateAdded, kMDItemLastUsedDate, kMDItemContentChangeDate
  _write_cf_xattr(){
    local file="$1" key="$2" epoch="$3"
    python3 -c "
import sys, struct, ctypes, ctypes.util
path, key, epoch = '$file', '$key', $epoch
CF_DIFF = 978307200
raw  = struct.pack('<d', float(epoch - CF_DIFF))
libc = ctypes.CDLL(ctypes.util.find_library('c'), use_errno=True)
ret  = libc.setxattr(path.encode(), key.encode(), raw, ctypes.c_size_t(len(raw)), ctypes.c_uint32(0), ctypes.c_int(0))
if ret != 0:
    import ctypes
    print(f'  ⚠️  setxattr failed for {key}: errno {ctypes.get_errno()}')
"
  }
  # Write com.apple.lastuseddate#PS — 16 bytes: 8-byte LE float + 8 zero bytes
  # This is what Finder actually displays as Date Last Opened
  _write_lastuseddate(){
    local file="$1" epoch="$2"
    python3 -c "
import sys, struct, ctypes, ctypes.util
path, epoch = '$file', $epoch
CF_DIFF = 978307200
raw  = struct.pack('<d', float(epoch - CF_DIFF)) + b'\x00' * 8   # 16 bytes total
key  = 'com.apple.lastuseddate#PS'
libc = ctypes.CDLL(ctypes.util.find_library('c'), use_errno=True)
ret  = libc.setxattr(path.encode(), key.encode(), raw, ctypes.c_size_t(len(raw)), ctypes.c_uint32(0), ctypes.c_int(0))
if ret != 0:
    import ctypes
    print(f'  ⚠️  setxattr failed for {key}: errno {ctypes.get_errno()}')
"
  }
  # ── detect SetFile ────────────────────────────────────────────────────────
  local has_setfile=0
  command -v SetFile &>/dev/null && has_setfile=1
  (( has_setfile )) || echo "⚠️  SetFile not found — install Xcode CLI tools for best birth-time support: xcode-select --install"
  # ── iterate files ─────────────────────────────────────────────────────────
  local file count=0 skipped=0
  while IFS= read -rd '' file; do
    [[ -f "$file" && ! -L "$file" ]] || { (( skipped++ )); continue; }
    # 1. random created epoch
    local ep_created
    ep_created=$(_rand_epoch "$epoch_created_min" "$epoch_created_max")
    # 2. modified: 50/50 — same as created, or a later random date
    local ep_modified
    if (( RANDOM % 2 == 0 )); then
      ep_modified=$ep_created
    else
      ep_modified=$(_rand_epoch "$(( ep_created + 1 ))" "$epoch_modified_max")
    fi
    local ts_created ts_modified
    ts_created=$(_epoch_to_touch "$ep_created")
    ts_modified=$(_epoch_to_touch "$ep_modified")
    # 3. Date Created (birth time)
    if (( has_setfile )); then
      SetFile -d "$(_epoch_to_setfile "$ep_created")" "$file" 2>/dev/null || true
    fi
    touch -t "$ts_created" "$file" 2>/dev/null || true
    # 4. Date Modified
    touch -mt "$ts_modified" "$file" 2>/dev/null || true
    # 5. Date Accessed via touch (backs up the Spotlight metadata)
    touch -at "$ts_modified" "$file" 2>/dev/null || true
    # 6. Date Added → kMDItemDateAdded (= created)
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemDateAdded" "$ep_created"
    # 7. kMDItemLastUsedDate (Spotlight metadata for last opened)
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemLastUsedDate" "$ep_modified"
    # 8. kMDItemContentChangeDate (backs up Date Modified in Spotlight)
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemContentChangeDate" "$ep_modified"
    # 9. com.apple.lastuseddate#PS — what Finder actually shows as Date Last Opened
    _write_lastuseddate "$file" "$ep_modified"
    (( count++ ))
    echo "  ✅  $(basename "$file")"
    echo "       created / added:      $ts_created"
    echo "       modified / last opened: $ts_modified"
  done < <(command find "$target_dir" -maxdepth 1 -print0)
  echo ""
  echo "Done — $count file(s) updated, $skipped skipped (dirs/symlinks)."
}
CH(){
  rm -f ${HOME}/Library/Application\ Support/com.apple.sharedfilelist/*.sfl2 2>/dev/null
  fc -p /dev/null
  rm -rf /Users/henryblair/.zsh_sessions 2>/dev/null && mkdir /Users/henryblair/.zsh_sessions
  : > ${HOME}/.zsh_history
  : > /Users/henryblair/.zsh_history
  setopt EXTENDED_GLOB
  for dir in $one $two $three $four; do 
    for f in $dir/.zsh*.(session|history|historynew)(/N); do rm $f; done
  done
  CS
}
click(){
  cliclick c:$1,$2
}
_click(){
  cliclick c:$1,$2
}
close(){
  open -a "$@" 
  sleep 0.5
  _key command w
  _key command shift w
  _key command q
}
close_mini(){
  app_is_running(){
    local app="$1"
    pgrep -x "$app" > /dev/null 2>&1
  }          # Returns 0 (true) if app is currently running
  app_is_unpinned_in_dock(){
    local app="$1"
    # Pinned apps live in persistent-apps; recent/running-but-unpinned live in persistent-others
    local pinned
    pinned=$(defaults read com.apple.dock persistent-apps 2>/dev/null | grep -i "\"$app\"")
    [[ -z "$pinned" ]] || return 1   # it IS pinned → condition not met
    local in_dock
    in_dock=$(defaults read com.apple.dock persistent-others 2>/dev/null | grep -i "\"$app\"")
    [[ -n "$in_dock" ]]              # in dock but not pinned → condition met
  } # Returns 0 (true) if app is in the Dock but NOT pinned (i.e. it's a "recent" app tile)
  should_kill(){
    local app="$1"
    app_is_running "$app" || app_is_unpinned_in_dock "$app"
  }             # Master guard: proceed only if running OR (in dock AND not pinned)
  kill_main
}
claude(){
  open -a claude
}
command_esc(){
  osascript -e 'tell application "System Events" to key code 53'
}
command_q(){
  sleep 0.2 
  osascript -e "tell application \"$app\" to quit" 
  # command_q && command_qu && command_qu
}
command_qu(){
  osascript -e 'tell application "System Events" to keystroke "q" using {command down}'
}
command_restart_dock(){
  defaults delete com.apple.recentitems.plist 2>/dev/null
  sleep 0.2
  defaults write com.apple.dock show-recents -bool true 
  killall Dock
}
command_shift_w(){
  sleep 0.2 && osascript -e 'tell application "System Events" to keystroke "w" using {shift down, command down}'
}
command_shift_h(){
  sleep 0.2 && osascript -e 'tell application "System Events" to keystroke "h" using {shift down, command down}'
  sleep 0.2 && osascript -e 'tell application "System Events" to keystroke "h" using {shift down, command down}'
  sleep 0.2 && osascript -e 'tell application "System Events" to keystroke "h" using {shift down, command down}'
}
command_w(){
  sleep 0.5 && osascript -e 'tell application "System Events" to keystroke "w" using {command down}'
}
compact(){
  z="${c0}"; y="${c12}"; x="${c21}"; w="${c20}"; v="${c1}"; u="${c10}"
  funcb(){
    for d in *(/); do
      f="$d/${d}_1.gif"
      if [[ -f "$f" ]]; then
  #       printf "\n${y}\$d contains \$f\!" 
  #       printf "\n  ${y}\${f}:   ${x}${f}"
  #       printf "\n  ${y}\$d:     ${x}$d"
  #       printf "\n  ${y}\${f:h}: ${x}${f:h}"
  #       printf "\n  ${y}\${f:t}: ${x}${f:t}"
  #       printf "\n  ${y}\${f:r}: ${x}${f:r}\n"
  #       printf "${z}\${f:h}${w} PLUS "
        singal="TRUE"
        if signal="TRUE"; then 
  #         # gif_info $f
  #         echo "constructing..."
  #         echo "starting loop on gifs"
        comment(){
          :
  #       # alternatives for f in ...
  #         # $d/*_<->.pdf(N); do
  #         # or
  #         # setopt extendedglob 
  #         # $d/*_[0-9]#.pdf(N); do
  #         # or 
  #         # $d/*_[0-9]+.gif(N); do 
  #         # or
  #         # $d/232391031-cc72d5d0ea54044ee1ccfc06f124f07e_24.gif(N); do
        }
          for f in $d/*.gif(N); do
            new_gpa="Has_Gifs"; new_dad="${new_gpa}/${f:h}"; suffix="${${f:t}##*_}"; new_kid="${new_dad}/${suffix}"
            printf "${y}Variable derrivation:                                       Other interesting expansions:${x}\n  ${x}new_gpa=${w}\"Has_Gifs             ${x}\${f:t}: ${w}${f:t}\n  ${x}new_dad=${w}\"\${new_gpa}/\${f:h}\"                                       ${x}\${\${f:t}##*_}: ${w}${${f:t}##*_}\n  ${x}_suffix=${w}\"\${\${f:t}##*_}\"                                            ${x}\${\${f:t}#*_}: ${w}${${f:t}#*_}\n  ${x}new_kid=${w}\"Has_Gifs/\${f:t}/\${\${f:t}##*_}\"                             ${x}\${\${f:t:r}##*_}: ${w}${${f:t:r}##*_}\n\n${v}∴ new_kid=\"\${new_dad}/\${_suffix}\n${z}Moving \$f ⮕  \$new_kid        ${w}(${new_kid})${z}\n\n"
            printf "${y}Variable derrivation:                                       Other interesting expansions:${x}\n  ${x}new_gpa=${w}\"Has_Gifs             ${x}\${f:t}: ${w}${f:t}\n  ${x}new_dad=${w}\"\${new_gpa}/\${f:h}\"                                       ${x}\${\${f:t}##*_}: ${w}${${f:t}##*_}\n  ${x}_suffix=${w}\"\${\${f:t}##*_}\"                                            ${x}\${\${f:t}#*_}: ${w}${${f:t}#*_}\n  ${x}new_kid=${w}\"Has_Gifs/\${f:t}/\${\${f:t}##*_}\"                             ${x}\${\${f:t:r}##*_}: ${w}${${f:t:r}##*_}\n\n${v}∴ new_kid=\"\${new_dad}/\${_suffix}\n${z}Moving \$f ⮕  \$new_kid        ${w}(${new_kid})${z}\n\n"
            # printf "\n${y}\${____REPLACE____}: ${x}${____REPLACE____}"
            # printf "\n${z}Variable definitions listed here:\n  " && printf "${x}new_gpa=${w}" && printf '"Has_Gifs"\n' && printf "${x}new_dad=${w}" && printf '"${new_gpa}/${f:h}"\n' && printf "${x}suffix=${w}" && printf '"${${f:t}##*_}"\n' && printf "${x}{new_kid}=${w}" && printf '"${new_dad}/${_suffix}"\n'
            mv $f ${new_kid}
          done
        fi
      fi
    done
    echo "${z}Zz\n${y}Yy\n${x}Xx\n${w}Ww\n${v}Vv\n${u}Uu"
  }
  funcb
  for d in *(/); do 
    for f in "$d"/frame_000001.jpg(N); do
      if [[ -f "$f" ]]; then 
        printf "${c12} \$d: ${c21}$d\n"
        get_dims "$f"
      fi
    done
  done
  for d in *(/); do if [[ -f "${d}/frame_000001.jpg" ]]; then printf "${c12}\$d: ${c21}${d}" && get_dims "${d}/frame_000001.jpg"; fi; done

  echo "finding the dirs whose dims need to be adjust before giffification"
  for d in *(/); do 
    if [[ -f "${d}/frame_000001.jpg" ]]; then printf "${c12}${d}\n"; fi; 
  done
  dirs=("225589061-67948826b918747420dd20dc16c7dd78" "232016771-4b978ffbbf27e7d54916f2cfc2a63424" "232039771-1de901cba2fbc96da1e2516f23dc493d" "232039961-3d5e4906a66b50bec0fda3ef04a9ad03" "232040911-5a64f46d5c9f18c178a4faa4963afb80" "232391731-a5e46dd28435f027e1c79f43295340de" "232404211-aa770c3302123220f13ed2e38ccb2945" "232406831-f1a9d76e368b409b129d43353f8daaa2" "232407211-4fed21035692ae099b3482dae89b8c6e" "232410541-04b09d027ab87559e3b6c71a9dc51502" "940e7c-01967c3a-a43e-7622-8e6e-425ba2463daf" "940e7c-01967c3a-a43e-7622-8e6e-425ba2463daf_rebuilt")
  for d in ${dirs[@]}; do _giffle giffle $d; done
} # figure out what to do with these...
cpath(){
  local p="${1:-.}"
  printf '%s' "$(cd "$(dirname "$p")" && pwd)/$(basename "$p")" | pbcopy
}
CS(){
  printf "\033[2J\033[H"
  osascript -e "tell application \"Terminal\" to activate"
  osascript -e 'tell application "System Events" to keystroke "k" using {command down}'
}
cdf(){
  # cdf - run rcf with change_dates as the callback
  # Usage: cdf [path]   (defaults to current directory)
  rcf "${1:-.}" change_dates
}
code_ci(){ _ci_browser code_ci CODE_CI  CodeCI  com.google.Chrome.codeci  1         1 "$@"; }
_ci_browser(){
  emulate -L zsh
  setopt local_options null_glob extended_glob
  
  #  persist=1 -> always use the persistent profile and never auto-scrub
  #               (keeps cookies, bookmarks, history, extensions)
  #  persist=0 -> ephemeral sessions + scrub (keeps cookies + bookmarks only)
  local name="$1" E="$2" bname="$3" bid="$4" require_app="$5" persist="$6"; shift 6
  local v

  # ---- config (per-instance env vars: ${E}_PROFILE, ${E}_APP, ...) -------
  v="${E}_PROFILE"; local profile="${(P)v:-$HOME/.cache/${name}_chrome_profile}"
  v="${E}_APP";     local appdir="${(P)v:-/Applications/${bname}.app}"
  v="${E}_CHROME";  local chrome="${(P)v:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
  v="${E}_SESSION"; local sess="${(P)v:-${TMPDIR:-/tmp}/${name}_session}"
  v="${E}_SAVE_COOKIES"; local save_cookies="${(P)v:-0}"
  local have_app=0
  [[ -x "$appdir/Contents/MacOS/Google Chrome" ]] && { chrome="$appdir/Contents/MacOS/Google Chrome"; have_app=1 }

  # An ad-hoc-signed clone isn't "Google Chrome" to the keychain, so it gets
  # challenged for "Chrome Safe Storage" on every launch, and a denied prompt
  # means it can't decrypt its own cookies. The mock keychain uses a fixed key
  # instead: no prompt, cookies persist. Default: on whenever the clone is used.
  v="${E}_MOCK_KEYCHAIN"; local mock="${(P)v:-$have_app}"
  local -a cflags=( --no-first-run --no-default-browser-check )
  (( mock )) && cflags+=( --use-mock-keychain )

  local -a keep=(
    'Default/Cookies'              # Chrome < 96
    'Default/Cookies-journal'      # Chrome < 96
    'Default/Network'              # Chrome 96+: Cookies live in here
    'Default/Bookmarks'
    'Default/Bookmarks.bak'
    'Default/Preferences'          # drop for a harder wipe
    'Default/Secure Preferences'   # drop for a harder wipe
    'Local State'                  # Chrome's encryption bookkeeping
  )
  (( persist )) && keep+=(         # only matters if you run -scrub by hand
    'Default/History'       'Default/History-journal'
    'Default/Favicons'      'Default/Favicons-journal'
    'Default/Top Sites'     'Default/Top Sites-journal'
    'Default/Visited Links'
    'Default/Shortcuts'     'Default/Shortcuts-journal'
    'Default/Login Data'    'Default/Login Data-journal'
    'Default/Extensions'    'Default/Local Extension Settings'
  )
  v="${E}_KEEP"; local -a userkeep=( ${(@P)v} )
  (( ${#userkeep} )) && keep=( "${userkeep[@]}" )

  # ---- leading flags ------------------------------------------------------
  local login=$persist fresh=0 scrub_only=0 make_app=0
  while true; do
    case "${1:-}" in
      -login|--login) login=1;      shift ;;
      -new|--new)     fresh=1;      shift ;;
      -scrub|--scrub) scrub_only=1; shift ;;
      -app|--app)     make_app=1;   shift; break ;;
      -h|--help)
        print "usage: $name [-login|-new|-scrub] [ . | -l URL | -f FILE | -t URLFILE ]"
        print "       $name -app [icon.png]"
        (( persist )) && print "       ($name is always persistent; -login is implied)"
        return 0 ;;
      *) break ;;
    esac
  done
  (( fresh )) && login=0               # -new forces a throwaway session

  # ---- -app: clone Chrome.app into its own bundle with its own icon -------
  if (( make_app )); then
    local src="/Applications/Google Chrome.app" png="${1:-}"
    [[ -d "$src" ]] || { print -u2 "$name -app: no Chrome at $src"; return 1 }
    [[ -n "$png" && ! -r "$png" ]] && { print -u2 "$name -app: cannot read $png"; return 1 }
    if pgrep -f -- "$appdir/Contents/MacOS/" >/dev/null; then
      print -u2 "$name -app: $bname is running — quit it first"; return 1
    fi
    rm -rf "$appdir"
    cp -Rc "$src" "$appdir" 2>/dev/null || cp -R "$src" "$appdir"
    local plist="$appdir/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $bid" "$plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleName $bname" "$plist" 2>/dev/null
    /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName $bname" "$plist" 2>/dev/null
    if [[ -n "$png" ]]; then
      local ic="${TMPDIR:-/tmp}/${name}.iconset" s
      rm -rf "$ic"; mkdir -p "$ic"
      for s in 16 32 128 256 512; do
        sips -z $s $s "$png" --out "$ic/icon_${s}x${s}.png" >/dev/null 2>&1
        sips -z $((s*2)) $((s*2)) "$png" --out "$ic/icon_${s}x${s}@2x.png" >/dev/null 2>&1
      done
      iconutil -c icns "$ic" -o "$appdir/Contents/Resources/app.icns" || {
        print -u2 "$name -app: iconutil failed"; rm -rf "$ic"; return 1 }
      rm -rf "$ic"
      /usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$plist" 2>/dev/null
      /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile app.icns" "$plist" 2>/dev/null ||
        /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string app.icns" "$plist"
    fi
    local fw="$appdir/Contents/Frameworks/Google Chrome Framework.framework" d
    local ver="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")"
    if [[ -n "$ver" && -d "$fw/Versions/$ver" ]]; then
      for d in "$fw"/Versions/*(N); do
        [[ "${d:t}" == "$ver" || "${d:t}" == Current ]] && continue
        rm -rf -- "$d" && print ":: removed stale framework version ${d:t}"
      done
      ln -sfn "$ver" "$fw/Versions/Current"
    else
      print -u2 "$name -app: framework version $ver not found in clone"; return 1
    fi
    xattr -cr "$appdir" 2>/dev/null
    print ":: signing $appdir (takes a moment)..."
    codesign --force --deep --sign - "$appdir" 2>/dev/null || {
      print -u2 "$name -app: codesign failed"; return 1 }
    codesign --verify --deep --strict "$appdir" || {
      print -u2 "$name -app: signature does not verify"; return 1 }
    touch "$appdir"
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$appdir" 2>/dev/null
    print ":: built $appdir — $name will use it automatically"
    return 0
  fi

  # ---- require own app bundle (keeps the browser itself separate) ---------
  if (( require_app && ! have_app )); then
    print -u2 "$name: $appdir not built — run: $name -app [icon.png]"
    return 1
  fi

  # ---- scrub the persistent profile (never automatic for persist=1) ------
  mkdir -p "$profile/Default/Network"
  if (( ! persist || scrub_only )); then
    local entry rel n=0
    if pgrep -f -- "--user-data-dir=$profile( |\$)" >/dev/null; then
      print -u2 "!! $name Chrome is live on this profile — wiping anyway (it may rewrite some files on quit)"
    fi
    for entry in "$profile"/*(D); do
      rel="${entry#$profile/}"
      [[ "$rel" == "Default" ]] && continue
      (( ${keep[(I)$rel]} )) && continue
      rm -rf -- "$entry" && (( n++ ))
    done
    for entry in "$profile"/Default/*(D); do
      rel="Default/${entry#$profile/Default/}"
      (( ${keep[(I)$rel]} )) && continue
      rm -rf -- "$entry" && (( n++ ))
    done
    print ":: $name scrubbed $profile — removed $n item(s), kept cookies + bookmarks"
  fi
  (( scrub_only )) && return 0

  # ---- resolve targets ----------------------------------------------------
  local flag="${1:-}" arg="${2:-}" raw abs line clean
  local -a raws=() targets=()
  case "$flag" in
    "")  ;;
    .)   targets=( "file://$PWD" ) ;;
    -l)  [[ -n "$arg" ]] || { print -u2 "$name: -l needs a URL"; return 1 }
         raws=( "$arg" ) ;;
    -f)  [[ -n "$arg" ]] || { print -u2 "$name: -f needs a path"; return 1 }
         abs="$arg"; [[ "$abs" == /* ]] || abs="$PWD/$arg"
         targets=( "file://$abs" ) ;;
    -t)  [[ -r "$arg" ]] || { print -u2 "$name: cannot read file: $arg"; return 1 }
         while IFS= read -r line || [[ -n "$line" ]]; do
           clean="${line##[[:space:]]#}"
           clean="${clean%%[[:space:]]#}"
           [[ -z "$clean" || "$clean" == '#'* ]] && continue
           raws+=( "$clean" )
         done < "$arg"
         (( ${#raws[@]} )) || { print -u2 "$name: no URLs found in $arg"; return 1 } ;;
    *)   print -u2 "$name: unknown argument: $flag"; return 1 ;;
  esac
  for raw in "${raws[@]}"; do
    case "$raw" in
      http://*|https://*|file://*|chrome://*|about:*) targets+=( "$raw" ) ;;
      *) targets+=( "https://www.$raw" ) ;;
    esac
  done

  # ---- persistent mode ----------------------------------------------------
  if (( login )); then
    "$chrome" --user-data-dir="$profile" $cflags "${targets[@]}" >/dev/null 2>&1 &!
    print ":: $name — persistent profile ($profile)"
    return 0
  fi

  # ---- ephemeral mode -----------------------------------------------------
  (( fresh )) && sess="${sess}_${RANDOM}"
  if (( ! fresh )) && pgrep -f -- "--user-data-dir=$sess( |\$)" >/dev/null; then
    "$chrome" --user-data-dir="$sess" $cflags "${targets[@]}" >/dev/null 2>&1 &!
    print ":: $name — attached to the running session"
    return 0
  fi
  rm -rf "$sess"
  mkdir -p "$sess"
  cp -Rc "$profile/." "$sess/" 2>/dev/null || cp -R "$profile/." "$sess/"
  rm -f "$sess"/Singleton* "$sess"/*.lock 2>/dev/null
  (
    "$chrome" --user-data-dir="$sess" $cflags "${targets[@]}" >/dev/null 2>&1
    if (( save_cookies )); then
      local c
      for c in Default/Network/Cookies Default/Network/Cookies-journal \
               Default/Cookies Default/Cookies-journal; do
        [[ -f "$sess/$c" ]] && cp -f "$sess/$c" "$profile/$c" 2>/dev/null
      done
    fi
    rm -rf "$sess"
  ) &!
  print ":: $name ephemeral — cookies loaded, session discarded on quit"
}
_count(){
  echo "${c7}Welcome to the count function!\n  ${c12}Current directory: ${c21}$PWD\n${c12}  Example Usage of this function:${c21}${c0}\n        count -f *.pdf${c21}                 # counts all the PDF files in cd${c0}\n        count -f abc*.jpg | xyz*.png${c21}   # counts all files that are jpgs ^abc or pngs ^xyz${c0}\n        count -f abc*.(jpg|png)${c21}        # counts all files that ^abc and are jpgs or pngs; zsh extended glob${c0}\n\n        count -d *${c21}                     # counts all directories in cd${c0}\n        count -d C_*${c21}                   # counts directories that start with C_${c0}\n\n        count -l *${c21}                     # counts lines in all plaintext files${c0}\n        count -l *.txt${c21}                 # counts lines in all the txt files${c0}\n        count -l example.sh${c21}            # counts lines in specific txt file${c0}\n"
  echo "\n\n${c7}  Counting...${c0}"
  local flag=""
  if [[ "$1" == "-f" || "$1" == "-l" || "$1" == "-d" ]]; then
    flag="$1"
    shift
  else
    echo "Usage: count -f [pattern[|pattern...]]"
    echo "       count -l [pattern]"
    return 1
  fi
  # ── -f : count files ────────────────────────────────────────
  if [[ "$flag" == "-f" ]]; then
    local raw="$*"
    local display="$1"
    local -a patterns
    patterns=("${(@s: | :)raw}")
    if (( ${#patterns} == 0 )); then
      patterns=("*")
    fi
    local total=0
    local -a labels counts
    local -a saved_matches                  # accumulate all matched filenames
    for pat in "${patterns[@]}"; do
      pat="${pat## }"; pat="${pat%% }"
      local -a matches
      setopt local_options nullglob
      eval "matches=( $pat(N.) )" 2>/dev/null
      local n=${#matches}
      labels+=("$pat")
      counts+=("$n")
      (( total += n ))
      saved_matches+=("${matches[@]}")        # save as we go
    done
    if (( ${#patterns} == 1 )); then
      echo "${c15}${total} files${c21} matching ${c15}\"$display\"${c0}"
      # list files with pattern parts highlighted
      local prefix="${display%%\**}"
      local suffix="${display##*\*}"
      local j
      for (( j=1; j<=${#saved_matches}; j++ )); do
        local fname="${saved_matches[$j]}"
        local middle="${fname#$prefix}"
        middle="${middle%$suffix}"
        echo "    ${c15}${prefix}${c21}${middle}${c15}${suffix}${c0}"
      done
    else
      local i
      for (( i=1; i<=${#labels}; i++ )); do
        printf "  %-30s %s\n" "${labels[$i]}:" "${counts[$i]}"
      done
      printf "  %-30s %s\n" "  total:" "$total"
    fi
  # ── -d : count directories ──────────────────────────────────
  elif [[ "$flag" == "-d" ]]; then
    local raw="$*"
    local display="$1"
    local -a patterns
    patterns=("${(@s: | :)raw}")
    if (( ${#patterns} == 0 )); then
      patterns=("*")
    fi
    local total=0
    local -a labels counts saved_matches
    for pat in "${patterns[@]}"; do
      pat="${pat## }"; pat="${pat%% }"
      local -a matches
      setopt local_options nullglob
      eval "matches=( $pat(N/) )" 2>/dev/null
      local n=${#matches}
      labels+=("$pat")
      counts+=("$n")
      (( total += n ))
      saved_matches+=("${matches[@]}")
    done
    if (( ${#patterns} == 1 )); then
      echo "${c15}${total} directories${c0} matching ${c15}\"$display\"${c0}"
      local prefix="${display%%\**}"
      local suffix="${display##*\*}"
      local j
      for (( j=1; j<=${#saved_matches}; j++ )); do
        local fname="${saved_matches[$j]}"
        local middle="${fname#$prefix}"
        middle="${middle%$suffix}"
        echo "    ${c15}${prefix}${c21}${middle}${c15}${suffix}${c0}"
      done
    else
      local i
      for (( i=1; i<=${#labels}; i++ )); do
        printf "  %-30s %s\n" "${labels[$i]}:" "${counts[$i]}"
      done
      printf "  %-30s %s\n" "  total:" "$total"
    fi
  # ── -l : count lines ────────────────────────────────────────
  elif [[ "$flag" == "-l" ]]; then
    local pat="${1:-*}"
    local -a files
    setopt local_options nullglob
    eval "files=( $pat(N.) )" 2>/dev/null
    if (( ${#files} == 0 )); then
      echo "No files matched: $pat"
      return 1
    fi
    local -a names linecounts
    for f in "${files[@]}"; do
      [[ -f "$f" ]] || continue
      if file --brief --mime-type "$f" 2>/dev/null | grep -q "^text/"; then
        names+=("$f")
        linecounts+=($(wc -l < "$f"))
      fi
    done
    if (( ${#names} == 0 )); then
      echo "No text files matched: $pat"
      return 1
    fi
    local maxw=0
    for n in "${linecounts[@]}"; do
      (( ${#n} > maxw )) && maxw=${#n}
    done
    local display="$1"
    local i
    # split pattern into prefix/suffix around the first *
    local prefix="${display%%\**}"   # everything before first *
    local suffix="${display##*\*}"   # everything after last *
    for (( i=1; i<=${#names}; i++ )); do
      local fname="${names[$i]}"
      local middle="${fname#$prefix}"
      middle="${middle%$suffix}"
      local linenum="${linecounts[$i]}"
      printf "    ${c15}Lines: %${maxw}d${c21} in file ${c15}%s${c21}%s${c15}%s${c0}\n" \
        "$linenum" "$prefix" "$middle" "$suffix"
    done
  fi
}
CT(){ 
  dir="/Users/henryblair/.Trash"
  for d in ${dir}/*(/N); do rm -rf $d; done 
  for f in ${dir}/*(N); do rm $f; done 
  open $dir -a "Finder"
  sleep 1
  .kfi
}
date_vars () {
	printf "\033[2J\033[H"
	n=1 
	date_wk=$(date "+%a") 
	date_mo=$(date "+%b") 
	date_dy=$(date "+%d") 
	date_md=$(date "+%b %d") 
	date_mdy=$(date "+%b %d %Y") 
	date_time=$(date "+%T") 
	date_zone=$(date "+%Z") 
	date_tz=$(date "+%T %Z") 
	date_full=$(date "+%a %b %d %T %Z %Y") 
	debug_date_time="\$(date \"+%%T\")" 
	debug_date_zone="\$(date \"+%%Z\")" 
	debug_date_tz="\$(date \"+%%T %%Z\")" 
	debug_date_full="" 
	printf "${bold}${white}${n}.  ${blue}\${date_wk}:    ${lgrey}\$(date \"+%%a\")                 ${dgrey}${date_wk}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_mo}:    ${lgrey}\$(date \"+%%b\")                 ${dgrey}${date_mo}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_dy}:    ${lgrey}\$(date \"+%%d\")                 ${dgrey}${date_dy}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_md}:    ${lgrey}\$(date \"+%%b %%d\")              ${dgrey}${date_md}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_mdy}:   ${lgrey}\$(date \"+%%b %%d %%Y\")           ${dgrey}${date_mdy}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_time}:  ${lgrey}\$(date \"+%%T\")                 ${dgrey}${date_time}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_zone}:  ${lgrey}\$(date \"+%%Z\")                 ${dgrey}${date_zone}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_tz}:    ${lgrey}\$(date \"+%%T %%Z\")              ${dgrey}${date_tz}\n" && (( n++ ))
	printf "${bold}${white}${n}.  ${blue}\${date_full}:  ${lgrey}\$(date \"+%%a %%b %%d %%T %%Z %%Y\")  ${dgrey}${date_full}" && (( n++ ))
	echo "${reset}"
}
_date_vars(){
  date_wk=$(date "+%a") 
  date_mo=$(date "+%b") 
  date_dy=$(date "+%d") 
  date_md=$(date "+%b %d") 
  date_mdy=$(date "+%b %d %Y") 
  date_time=$(date "+%T") 
  date_zone=$(date "+%Z") 
  date_tz=$(date "+%T %Z") 
  date_full=$(date "+%a %b %d %T %Z %Y") 
  blue_grey date_wk
  blue_grey date_mo
  blue_grey date_dy
  blue_grey date_md
  blue_grey date_mdy
  blue_grey date_time
  blue_grey date_zone
  blue_grey date_tz
}

debug(){
	emulate -L zsh
	local target="${1}" var_name 
	[[ -n $target ]] || {
		print -ru2 -- "debug: usage: debug <var|colour-code>"
		return 1
	}
	if [[ $target == <-> ]]
	then
		if (( $+parameters[c$target] ))
		then
			var_name="c$target" 
		elif (( ${+c[$target]} ))
		then
			print -r -- "\${c[$target]}: ${(qqqq)c[$target]}"
			return 0
		fi
	else
		if (( $+parameters[$target] ))
		then
			var_name="$target" 
		elif (( $+parameters[c$target] ))
		then
			var_name="c$target" 
		fi
	fi
	[[ -n $var_name ]] || {
		print -ru2 -- "debug: variable '$target' not found"
		return 1
	}
	printf '%-25s%s\n' "${blue}${_bold}\${${var_name}}:" "${_bo}${grey}${(qqqq)${(P)var_name}}${reset}"
}
debug_vars(){
  # debug_vars - print variable names and their values with colors
  # Usage: debug_vars var1 var2 var3
  # Prints the calling function name and each var's name → value
  list
  echo "${c0}┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫${c21}"
  echo "${c12}debug_vars has been called..${c21}"
  local _fn="${funcstack[2]}"
  echo "${c12}Listing vars within @ ${_fn} ${c21}"
  local _var
  for _var in "$@"; do
    printf "    ${c15}'%s'${c21} → \"%s\"\n" "$_var" "${(P)_var}"
  done
  echo "${c0}"
}
dwnld_html(){
  # Reads URLs from a pages file, scrapes each with selenium, saves HTML.
  # Has two scraper modes:
  #   "one"   = paginated scraper with error recovery, retry logic, 429 handling
  #   "three" = simple scraper with optional login pause
  #
  # Usage: dwnld_one_html <mode> <pages_file> <output_file>
  #   mode = "one" or "three"
  local mode="${1:-one}" pf="${2:-pages.txt}" of="${3:-html_outfile.txt}"
  local scraper="/tmp/dwnld_one_scraper_$$.py"
  case $mode in
    one)
      cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys, time, re, os
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
def build_driver():
    opts = Options()
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    return webdriver.Chrome(options=opts)
def is_error_page(html):
    return '<title>Error | GOOGLE</title>' in html or '"429"' in html
def remove_errored_pages(outfile):
    if not os.path.exists(outfile):
    return 0
    with open(outfile, encoding="utf-8") as f:
    content = f.read()
    blocks = re.split(r'(?=\n\n<!-- ===== PAGE \d+:)', content)
    clean_blocks = []
    removed = 0
    for block in blocks:
    if '<!-- ===== PAGE' in block and is_error_page(block):
    m = re.search(r'<!-- ===== PAGE \d+: (.+?) ===== -->', block)
    url = m.group(1) if m else '?'
    print(f"[cleanup] Removing errored page: {url}")
    removed += 1
    else:
    clean_blocks.append(block)
    if removed:
    with open(outfile, "w", encoding="utf-8") as f:
    f.write("".join(clean_blocks))
    print(f"[cleanup] Removed {removed} errored page(s) from {outfile}")
    return removed
def get_page_hrefs(outfile, page_url):
    if not os.path.exists(outfile):
    return []
    with open(outfile, encoding="utf-8") as f:
    content = f.read()
    escaped = re.escape(page_url)
    m = re.search(
    r'<!-- ===== PAGE \d+: ' + escaped + r' ===== -->(.*?)(?=\n\n<!-- ===== PAGE |\Z)',
    content, re.DOTALL
    )
    if not m:
    return []
    block = m.group(1)
    return re.findall(r'(/[^\s]+/post/[^\s]+)', block)
def get_expected_count(html):
    m = re.search(r'Showing (\d+) - (\d+) of \d+', html)
    if m:
    return int(m.group(2)) - int(m.group(1)) + 1
    return 50
def scrape(pages_file, outfile):
    while True:
    with open(pages_file) as f:
    urls = [l.strip() for l in f if l.strip()]
    if not urls:
    print("ERROR: pages.txt is empty."); sys.exit(1)
    clean_zero_done = (
    os.path.exists(outfile) and
    '<!-- CLEAN_ZERO_DONE -->' in open(outfile, encoding="utf-8").read()
    )
    completed_markers = set()
    if os.path.exists(outfile):
    with open(outfile, encoding="utf-8") as f:
    for line in f:
    m = re.search(r'<!-- ===== PAGE \d+: (.+?) ===== -->', line)
    if m:
    completed_markers.add(m.group(1).strip())
    if clean_zero_done:
    remaining = [u for u in urls if len(get_page_hrefs(outfile, u)) == 0]
    else:
    remaining = [u for u in urls if u not in completed_markers]
    if not remaining:
    print("[selenium] All URLs already scraped."); break
    print(f"[selenium] Resuming: {len(urls)-len(remaining)} done, {len(remaining)} remaining.")
    driver = build_driver()
    try:
    with open(outfile, "a", encoding="utf-8") as out:
    for i, url in enumerate(remaining, 1):
    print(f"[selenium] ({i}/{len(remaining)}) {url}")
    max_retries = 3
    for attempt in range(max_retries):
    driver.get(url)
    time.sleep(3)
    html = driver.page_source
    if is_error_page(html):
    wait = 15 * (attempt + 1)
    print(f"[selenium] ⚠ Error/429 on attempt {attempt+1}, waiting {wait}s...")
    time.sleep(wait)
    if attempt == max_retries - 1:
    print(f"[selenium] ✗ Saving errored page {url} for cleanup pass")
    out.write(f"\n\n<!-- ===== PAGE {len(completed_markers)+i}: {url} ===== -->\n")
    out.write(html)
    else:
    expected = get_expected_count(html)
    hrefs = list(dict.fromkeys(re.findall(
    r'<a class="fancy-link fancy-link--kemono" href="(/[^"]+/post/[^"]+)"',
    html
    )))
    if len(hrefs) < expected and attempt < max_retries - 1:
    print(f"[selenium] ⚠ Only {len(hrefs)}/{expected} hrefs on attempt {attempt+1}, retrying...")
    time.sleep(5)
    continue
    out.write(f"\n\n<!-- ===== PAGE {len(completed_markers)+i}: {url} ===== -->\n")
    out.write(html)
    break
    finally:
    driver.quit()
    removed = remove_errored_pages(outfile)
    if removed == 0:
    break
    print(f"[selenium] Rerunning to re-scrape {removed} failed page(s)...")
    time.sleep(30)
if __name__ == "__main__":
    scrape(sys.argv[1], sys.argv[2])
PYSCRIPT
      sed -i '' '/login/d' "${pf}"
      python3 "${scraper}" "${pf}" "${of}"
      ;;
    three)
      cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys, time, re, os
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
def build_driver():
    opts = Options()
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    return webdriver.Chrome(options=opts)
def scrape(pages_file, outfile, pause_for_login=False):
    with open(pages_file) as f:
    urls = [l.strip() for l in f if l.strip()]
    if not urls:
    print("ERROR: pages.txt is empty."); sys.exit(1)
    completed = set()
    if os.path.exists(outfile):
    with open(outfile, encoding="utf-8") as f:
    for line in f:
    m = re.search(r'<!-- ===== PAGE \d+: (.+?) ===== -->', line)
    if m:
    completed.add(m.group(1).strip())
    remaining = [u for u in urls[1:] if u not in completed]
    if not remaining:
    print("[selenium] All URLs already scraped."); return
    print(f"[selenium] Resuming: {len(completed)} done, {len(remaining)} remaining.")
    driver = build_driver()
    try:
    if pause_for_login:
    driver.get(urls[0])
    input("\n[selenium] Log in, then press ENTER to start scraping...")
    with open(outfile, "a", encoding="utf-8") as out:
    for i, url in enumerate(remaining, 1):
    print(f"[selenium] ({i}/{len(remaining)}) {url}")
    driver.get(url)
    time.sleep(0.2)
    out.write(f"\n\n<!-- ===== PAGE {len(completed)+i}: {url} ===== -->\n")
    out.write(driver.page_source)
    finally:
    driver.quit()
if __name__ == "__main__":
    scrape(sys.argv[1], sys.argv[2], pause_for_login="--pause" in sys.argv)
PYSCRIPT
      sed -i '' '/login/d' "${pf}"
      read "_login?${c15}Enter logon page URL, or NA if none${c0}\nLogon URL: "
      if [[ "${_login}" == "NA" ]]; then
        python3 "${scraper}" "${pf}" "${of}"
      else
        local _tmp="$(mktemp)"
        echo "${_login}" | cat - "${pf}" > "${_tmp}"
        mv "${_tmp}" "${pf}"
        python3 "${scraper}" "${pf}" "${of}" --pause
      fi
      ;;
  esac
  rm -f "${scraper}"
  echo "${c10}Done with Downloading HTML.${c0}"
}
dwnld_async(){
  # Downloads files from a list of URLs using async Python (aiohttp).
  # Supports resume from partial downloads, retries, and tqdm progress bars.
  # Requires: pip install aiohttp aiofiles tqdm   (selenium only when login=T)
  #
  # Usage: dwnld_async <input_file> <completed_file> <output_dir> [semaphore] [connector] [login=T]
  #   input_file     = file with one URL per line
  #   completed_file = file tracking which URLs are done (created if missing)
  #   output_dir     = directory to save downloaded files into
  #   semaphore      = max concurrent downloads (default: 10)
  #   connector      = max TCP connections (default: 20)
  #   login=T        = open a VISIBLE Chrome (the get_elements profile) so you can
  #                    navigate/sign in yourself; press ENTER and ALL cookies are
  #                    snapshotted and reused for the downloads. Cookies are saved
  #                    so later runs WITHOUT login=T reuse them automatically.
  # Tunables via env: GETEL_PROFILE (shared with get_elements,
  #                   default ${HOME}/.cache/getel_chrome_profile),
  #                   DWNLD_COOKIE_FILE (default <profile>/dwnld_cookies.json)
  #
  # Examples:
  #   dwnld_async pics.txt pics_completed.txt ./pics_dir
  #   dwnld_async vids.txt vids_done.txt ./vids 5 10
  #   dwnld_async pics.txt pics_done.txt ./pics 30 60 login=T
  # --- optional login flag (login=T|true|1|y|yes|on), in ANY position ---
  local login_mode=0
  local -a _args=()
  local _a
  for _a in "$@"; do
    if [[ "${(L)_a}" == login=* ]]; then
      case "${(L)${_a#*=}}" in t|true|1|y|yes|on) login_mode=1 ;; esac
      continue
    fi
    _args+=("$_a")
  done
  set -- "${_args[@]}"
  local input_file="$1" completed_file="$2" output_dir="$3"
  local semaphore_limit="${4:-10}" connector_limit="${5:-20}"
  local scraper="/tmp/dwnld_async_$$.py"
  [[ -f "$input_file" ]] || { echo "${c1}dwnld_async: input file not found: $input_file${c0}"; return 1; }
  mkdir -p "$output_dir"
  cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys, os, asyncio, aiohttp, aiofiles, re, json, glob, hashlib
from urllib.parse import urlsplit, unquote
from tqdm.asyncio import tqdm
EXT_BY_CT = {
    "image/jpeg": ".jpg", "image/jpg": ".jpg", "image/png": ".png",
    "image/gif": ".gif", "image/webp": ".webp", "image/avif": ".avif",
    "video/mp4": ".mp4", "video/quicktime": ".mov", "video/x-m4v": ".m4v",
}
def has_ext(name):
    return bool(re.search(r'\.[A-Za-z0-9]{2,4}$', name))
def provisional_name(url):
    # Robust local filename from a URL: drop query/fragment, strip trailing
    # slashes, take the last path segment, url-decode. Forum attachment URLs
    # like ".../screenshot-jpg.27371051/" -> "screenshot-27371051.jpg" so the
    # extension is correct and the attachment id keeps it unique. Empty -> hash.
    seg = unquote(urlsplit(url).path.rstrip("/").split("/")[-1])
    m = re.match(r'^(.*)-(jpe?g|png|gif|webp|avif|mp4|m4v|mov|gifv)\.(\d+)$', seg, re.I)
    if m:
        seg = f"{m.group(1)}-{m.group(3)}.{m.group(2).lower()}"
    if not seg:
        seg = hashlib.md5(url.encode("utf-8")).hexdigest()
    return seg
def already_have(output_dir, name):
    # True only if a REAL file is already on disk for this name (never the dir).
    cand = os.path.join(output_dir, name)
    if os.path.isfile(cand):
        return True
    mp4 = re.sub(r'\.(m4v|mov)$', '.mp4', cand)
    if mp4 != cand and os.path.isfile(mp4):
        return True
    if not has_ext(name) and glob.glob(cand + ".*"):
        return True   # downloaded on a prior run with an inferred extension
    return False
LOGIN = os.environ.get("DWNLD_LOGIN", "0") == "1"
PROFILE = os.environ.get("DWNLD_PROFILE", "") or os.path.expanduser("${HOME}/.cache/getel_chrome_profile")
COOKIE_FILE = os.environ.get("DWNLD_COOKIE_FILE", "") or os.path.join(PROFILE, "dwnld_cookies.json")
# Populated from the browser (login=T) or from a previously saved cookie file.
COOKIES = []
UA = ""
def grab_cookies_interactive():
    # Open a VISIBLE Chrome with the persistent profile. The user navigates and
    # signs in wherever they want (no login URL hardcoded); on ENTER we snapshot
    # ALL browser cookies (every domain) via CDP, plus the real User-Agent.
    from selenium import webdriver
    from selenium.webdriver.chrome.options import Options
    opts = Options()
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--window-size=1280,900")
    if PROFILE:
        opts.add_argument(f"--user-data-dir={PROFILE}")
    drv = webdriver.Chrome(options=opts)
    print("=" * 64)
    print("  A Chrome window opened (your saved get_elements profile).")
    print("  Go to the site and sign in / navigate however you need.")
    print("  When ready, return here and press ENTER to snapshot cookies.")
    print("=" * 64)
    cookies, ua = [], ""
    try:
        input("  >>> Press ENTER once signed in to grab cookies & download... ")
    except EOFError:
        pass
    try:
        cookies = drv.execute_cdp_cmd("Network.getAllCookies", {}).get("cookies", [])
    except Exception as e:
        print(f"[selenium] (warning) CDP getAllCookies failed: {e}; trying get_cookies()")
        try:
            cookies = drv.get_cookies()
        except Exception as e2:
            print(f"[selenium] (warning) get_cookies failed too: {e2}")
    try:
        ua = drv.execute_script("return navigator.userAgent") or ""
    except Exception:
        ua = ""
    try:
        drv.quit()
    except Exception:
        pass
    print(f"[selenium] captured {len(cookies)} cookie(s).")
    return cookies, ua
def cookies_for(url):
    # Build a Cookie header from every captured cookie whose domain matches the
    # URL host (handles CDN hosts that differ from the page you signed in on).
    host = urlsplit(url).hostname or ""
    pairs = []
    for c in COOKIES:
        d = (c.get("domain") or "").lstrip(".")
        if d and (host == d or host.endswith("." + d)):
            pairs.append(f"{c.get('name')}={c.get('value')}")
    return "; ".join(pairs)
async def download_file(session, url, output_dir, semaphore, retries=3):
    if (urlsplit(url).hostname or "").endswith("media.tumblr.com"):
        url = re.sub(r'\.gifv(?=($|[?#]))', '.gif', url, flags=re.I)
    name = provisional_name(url)
    if already_have(output_dir, name):
        return url, True, "already exists"
    filename = os.path.join(output_dir, name)
    part_file = filename + ".part"
    async with semaphore:
        last_err = ""
        for attempt in range(retries):
            try:
                resume_pos = os.path.getsize(part_file) if os.path.exists(part_file) else 0
                headers = {}
                if resume_pos > 0:
                    headers["Range"] = f"bytes={resume_pos}-"
                ck = cookies_for(url)
                if ck:
                    headers["Cookie"] = ck
                if UA:
                    headers["User-Agent"] = UA
                async with session.get(url, headers=headers, timeout=aiohttp.ClientTimeout(total=600)) as resp:
                    if resp.status not in (200, 206):
                        last_err = f"status {resp.status}"
                        continue
                    # Guard: don't save login/error HTML pages as if they were media.
                    ct = (resp.headers.get("Content-Type") or "").split(";")[0].strip().lower()
                    if ct.startswith("text/") or "html" in ct or ct in ("application/json", "application/xml"):
                        return url, False, f"not media (Content-Type: {ct or '?'}) — login/cookies needed?"
                    # Finalize the on-disk name: prefer Content-Disposition, then
                    # infer an extension from Content-Type when the URL gave none.
                    final = filename
                    cd = resp.headers.get("Content-Disposition", "")
                    mcd = re.search(r"filename\*?=(?:UTF-8'')?\"?([^\";]+)", cd)
                    if mcd:
                        final = os.path.join(output_dir, os.path.basename(unquote(mcd.group(1).strip())))
                    elif not has_ext(name) and ct in EXT_BY_CT:
                        final = filename + EXT_BY_CT[ct]
                    total_size = int(resp.headers.get("Content-Length", 0)) + resume_pos
                    short_name = name[:30]
                    mode = "ab" if resume_pos > 0 else "wb"
                    file_bar = tqdm(
                        total=total_size if total_size > 0 else None,
                        initial=resume_pos,
                        desc=short_name,
                        unit="B",
                        unit_scale=True,
                        unit_divisor=1024,
                        position=1,
                        leave=False
                    )
                    async with aiofiles.open(part_file, mode) as f:
                        async for chunk in resp.content.iter_chunked(1024 * 256):
                            await f.write(chunk)
                            file_bar.update(len(chunk))
                    file_bar.close()
                os.rename(part_file, final)
                return url, True, "ok"
            except Exception as e:
                last_err = str(e)
                if 'file_bar' in dir():
                    file_bar.close()
                await asyncio.sleep(5 * (attempt + 1))
                continue
        return url, False, last_err
async def main(input_file, completed_file, output_dir, semaphore_limit, connector_limit):
    os.makedirs(output_dir, exist_ok=True)
    with open(input_file) as f:
        all_urls = [l.strip() for l in f if l.strip()]
    completed = set()
    if os.path.exists(completed_file):
        with open(completed_file) as f:
            completed = {l.strip() for l in f if l.strip()}
    urls = [u for u in all_urls if u not in completed]
    total = len(all_urls)
    pre_completed = []
    for url in urls:
        if already_have(output_dir, provisional_name(url)):
            pre_completed.append(url)
    if pre_completed:
        with open(completed_file, "a") as cf:
            for url in pre_completed:
                cf.write(url + "\n")
        completed.update(pre_completed)
        urls = [u for u in urls if u not in completed]
        with open(input_file, "w") as inf:
            for u in all_urls:
                if u not in completed:
                    inf.write(u + "\n")
        print(f"[pre-scan] {len(pre_completed)} files already on disk, logged and removed from input.")
    already_done = len(completed)
    if not urls:
        print(f"All {total} URLs already downloaded.")
        return
    print(f"Downloading {len(urls)} files ({already_done}/{total} already done)")
    semaphore = asyncio.Semaphore(semaphore_limit)
    newly_completed = []
    lock = asyncio.Lock()
    async def download_and_log(session, url, output_dir, semaphore):
        result = await download_file(session, url, output_dir, semaphore)
        url_r, success, msg = result
        if success:
            async with lock:
                newly_completed.append(url_r)
                with open(completed_file, "a") as cf:
                    cf.write(url_r + "\n")
        return result
    connector = aiohttp.TCPConnector(limit=connector_limit)
    async with aiohttp.ClientSession(connector=connector, cookie_jar=aiohttp.DummyCookieJar()) as session:
        tasks = [download_and_log(session, url, output_dir, semaphore) for url in urls]
        overall = tqdm(total=len(urls), desc=f"{already_done}/{total}", unit="file", position=0)
        with overall:
            for coro in asyncio.as_completed(tasks):
                url_r, success, msg = await coro
                done_count = already_done + len(newly_completed)
                overall.set_description(f"{done_count}/{total}")
                overall.update(1)
                if not success:
                    tqdm.write(f"[warn] Failed: {url_r} — {msg}")
    completed_set = completed | set(newly_completed)
    with open(input_file, "w") as inf:
        for u in all_urls:
            if u not in completed_set:
                inf.write(u + "\n")
    # Rewrite the completed file de-duplicated (it is append-only during the run).
    if os.path.exists(completed_file):
        seen, uniq = set(), []
        with open(completed_file) as cf:
            for line in cf:
                s = line.strip()
                if s and s not in seen:
                    seen.add(s)
                    uniq.append(s)
        with open(completed_file, "w") as cf:
            cf.write("\n".join(uniq) + ("\n" if uniq else ""))
    print(f"Done. {len(newly_completed)} downloaded, {len(all_urls) - already_done - len(newly_completed)} remaining.")
if __name__ == "__main__":
    if LOGIN:
        COOKIES, UA = grab_cookies_interactive()
        try:
            os.makedirs(os.path.dirname(COOKIE_FILE), exist_ok=True)
            with open(COOKIE_FILE, "w") as f:
                json.dump({"cookies": COOKIES, "ua": UA}, f)
            print(f"[cookies] saved {len(COOKIES)} cookie(s) -> {COOKIE_FILE}")
        except Exception as e:
            print(f"[cookies] (warning) could not save cookie file: {e}")
    elif os.path.exists(COOKIE_FILE):
        try:
            with open(COOKIE_FILE) as f:
                data = json.load(f)
            COOKIES, UA = data.get("cookies", []), data.get("ua", "")
            print(f"[cookies] loaded {len(COOKIES)} cookie(s) from {COOKIE_FILE}")
        except Exception as e:
            print(f"[cookies] (warning) could not load cookie file: {e}")
    asyncio.run(main(sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5])))
PYSCRIPT
  DWNLD_LOGIN="${login_mode}" \
  DWNLD_PROFILE="${GETEL_PROFILE:-$HOME/.cache/getel_chrome_profile}" \
  DWNLD_COOKIE_FILE="${DWNLD_COOKIE_FILE:-}" \
    python3 "${scraper}" "$input_file" "$completed_file" "$output_dir" "$semaphore_limit" "$connector_limit"
  rm -f "${scraper}"
  echo "${c10}Done with dwnld_async.${c0}"
}
echo_pwd(){
  echo "${c15}\$pwd: ${c21}${PWD}"
}
echo_code(){
  if (( $# )); then print -r -- "$*"; else cat; fi
}
echo_code_2(){
  local loc=${funcfiletrace[1]} f n line block choice demo
  demo_file="/tmp/favtest.zsh"
  f=${loc%:*} n=${loc##*:}

  # color shortcuts
  local _w="${c0}"; _r="${c110}"; _bl="${c314}"; _lg="${c518}"; _dg="${c534}";
  local _b="${bold}"; _bo="${bold_off}"; _u="${underline}"; _uo="${underline_off}"; 

  # poor usage
  if [[ ! -r $f ]]; then
    poor_usage_helper(){
      _key command k
      print -u2 "echo_code_2: can't read $f"
      echo "${_b}${_r}You did not use the func correctly"
      sleep 0.25 && echo "${_bl}Instructions for using our echo_code_2 function: ${_bo}${_lg}" && sleep 0.25
      echo "  - it only works within ${c0}executable${_lg} files\n  - it ${c0}cannot${_lg} be simply pasted into terminal\n  - it reads the ${c0}line beneath${_lg} itself and pastes the output in terminal dispaly window\n  - it reads ${c0}even${_lg} lines that start with #${c0}"
      echo "${c0}To learn how to use the function, ${_lg}I made a temporary demo (path: /tmp/favtest.zsh) and\nI pasted its code below for your reading. ${reset}${_b}${_u}Select option 1 ${_uo}${_bo}${_lg}at the next prompt.${_dg}"
      block=$(cat << 'func_contents'
  # fake demo function lies below 
  echo "fake demo function lies below"
  echo_code_2
  # This line was a comment
  echo_code_2
  # So was # this one
  echo "The next few lines contains a lot of complicated dollar signs and apostrophes and quotes
and would be very difficult to escape mannually"
  By placing pbcopy above it, it is simply pasted into the terminal
  echo_code_2
  echo_code_2
  printf ' %s: is this color.%s\n' "${c[$clr]}${_b}c${clr}" "$reset"
  echo_code_2
  printf ' %s%s%s: is this color.%s\n' "c${c[$clr]}" "$bold" "$clr" "$reset"
  echo "end of instructions"
func_contents
)
      printf '%s\n' "$block" && echo ${_w}

      if [[ -f $f ]]; then rm ${demo_file}; fi && sleep 0.25
      if [[ ! -f $f ]]; then touch ${demo_file}; fi
      printf '%s\n' '#!/usr/bin/env zsh' > "${demo_file}"
      printf '%s\n' "$block" >> "${demo_file}"
      # open ${demo_file}

      echo "${_b}${_bl}Would you like examples of the usage of the echo_code_2 function?\n  ${_bo}${c0}1. ${_lg}Yes, please.\n  ${c0}2. ${_lg}No thanks.${c0}"
      echo -n "Selection: ${_b}${c250}" && read choice && echo "\n - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -${c0}"

      if [[ $choice == 1 || $choice == [Yy]* ]]; then
        # _key control L
        echo "Running it now...\n\n" && source /tmp/favtest.zsh
      fi
      if [[ $choice == 2 || $choice == [Nn]* ]]; then
        echo "Okay, removing the temp file as well."
      fi
      echo "${_w}${_b}Run this command ${_lg}${_bo}to remove the demo file: "
      echo_code <<'EOF'
clear
tmp(){ 
  demo_file="/tmp/favtest.zsh";  
  if [[ -f ${demo_file} ]]; then rm ${demo_file}; 
  else echo "Looking for file..." && sleep 0.2 && echo "${c12}\${demo_file} did not exist.${c0}"; fi 
}
sleep 1 && tmp
EOF
echo ""
    }
    poor_usage_helper
    return 1
  fi
  # nl usage
  local -a L=( "${(@f)$(<$f)}" )
  line=${L[n+1]##[[:space:]]#}
  [[ $line == '#'* ]] && line=${${line#\#}# }
  print -r -- "$line"
}
editor(){  # edit clipboard text in TextEdit with an undo: editor (run it) · editor -h (instructions)
  emulate -L zsh                                         # first line: options and traps stay local to this function
  local -a _helpers=(teq table_start table_end line_start line_end norm spec _p1 _p2 _p3 _p4 _p5 editor_usage)
  {
    # ---- helpers (zsh makes these global, so the always block removes them) ----
    teq(){ a "TextEdit" && _key command q ; }
    table_start(){ _printf dgrey bold "\n╔════════════════════════════════════════════════════════════════════════════════════╗" ; }
    table_end(){   _printf bold dgrey "\n╚════════════════════════════════════════════════════════════════════════════════════╝" ; }
    line_start(){  _printf dgrey bold "\n║ " ; }
    line_end(){    _printf dgrey bold "║" ; }
    norm(){ line_start; _printf dgrey _bo "$1"; line_end ; }
    spec(){ line_start; _printf white blink "$1"; _printf white _blo "$2"; line_end && table_end ; }
    local _one="1." _s1="Run with no arguments — it is interactive, requiring none                       "
    local _two="2." _s2="Have your source material on the clipboard before step 2                        "
    local _three="3." _s3="Anything you leave in instructions.sh persists between runs                     "
    local st1="$_one $_s1" st2="$_two $_s2" st3="$_three $_s3"
    _p1(){ _printf red "\nINSTRUCTIONS FOR THIS FUNCTION:" ; }
    _p2(){ _p1 && table_start && spec "$_one" " $_s1" && echo ; }
    _p3(){ _p1 && table_start && norm "$st1" && spec "$_two" " $_s2" && echo ; }
    _p4(){ _p1 && table_start && norm "$st1" && norm "$st2" && spec "$_three" " $_s3" && echo ; }
    _p5(){ _p1 && table_start && norm "$st1" && norm "$st2" && norm "$st3" && table_end && echo "\n" ; }
    editor_usage(){                                      # the step-by-step reveal; "quick" = just the full table
      if [[ $1 == quick ]]; then cs; _p5; return; fi
      cs && _p2 && sleep 2
      cs && _p3 && sleep 2
      cs && _p4 && sleep 2
      cs && _p5
    }

    # ---- arguments: none = run; -h = instructions ----
    case $1 in
      "")               ;;                               # no arguments: carry on
      -h|-help|--help)  editor_usage; return 0 ;;
      -q)               editor_usage quick; return 0 ;;
      *)                _printf red "editor: takes no arguments (got '$1')\n"; editor_usage quick; return 1 ;;
    esac

    # ---- paths ----
    local dir="${TE_DIR:-$HOME/.cache/te_edit}" app="${TE_APP:-TextEdit}"
    mkdir -p "$dir" || return 1
    local instructions="$dir/instructions.sh" src="$dir/a_one.txt" f="$dir/a_two.txt" choice

    print "run '.kte' to kill TextEdit hx"
    teq

    # ---- instructions.sh: seed the shebang only if the file is empty ----
    touch -- "$instructions" || return 1
    [[ -s $instructions ]] || printf '#!/bin/zsh\n\n' > "$instructions"
    open -a "$app" -- "$instructions"
    open -a Terminal
    read -r "?Please press Enter once you have pasted your function/command within ${instructions:t}... "
    teq

    # ---- source material from the clipboard ----
    read -r "?Press Enter once source material is copied. "
    pbpaste > "$src" || { print -u2 "editor: pbpaste failed"; return 1 }
    [[ -s $src ]] || { print -u2 "editor: clipboard was empty — nothing written to ${src:t}"; return 1 }
    cp -- "$src" "$f" || return 1
    open -a "$app" -- "$f"
    read -r "?Press Enter once you have finished editing ${f:t}. "
    teq

    # ---- what to do with the edited copy ----
    print "Select from the following:"
    print -r -- "${c103}1. ${c302}commit  — copy \$f over \$src (and onto the clipboard)${c0}"
    print -r -- "${c103}2. ${c302}keep    — leave both, open \$src${c0}"
    print -r -- "${c103}3. ${c302}discard — throw away \$f${c0}"
    print -r -- "     ${c103}\$f:   ${c283}$f"
    print -r -- "     ${c103}\$src: ${c283}$src${c0}"
    read -r "choice?Selection: "
    case $choice in
      1*) cp -- "$f" "$src" && pbcopy < "$src" && print ":: ${f:t} -> ${src:t} (and copied to the clipboard)"
          rm -f -- "$f" ;;
      2*) print ":: kept both"; open -a "$app" -- "$src" ;;
      3*) rm -f -- "$f"; print ":: discarded ${f:t}" ;;
      *)  print -u2 "editor: unrecognised selection — leaving both files alone"
          editor_usage quick; return 1 ;;
    esac
    return 0
  } always {
    unfunction $_helpers 2>/dev/null                     # only the helpers defined above — never your own qte etc.
  }
}
ensure_fullscreen(){
  local app="$1"
  local is_fs
  
  # Helpers:
  _get_fullscreen_state(){
    local app="$1"
    local tmpscpt result
    tmpscpt=$(mktemp /tmp/gfs_XXXXXXXXXX)
    cat > "$tmpscpt" <<ASEOF
tell application "$app" to activate
delay 1
tell application "System Events"
  tell process "$app"
    set pos to value of attribute "AXPosition" of window 1
    if (item 1 of pos) = 0 and (item 2 of pos) = 0 then
      return "true"
    else
      return "false"
    end if
  end tell
end tell
ASEOF
    result=$(osascript "$tmpscpt" 2>&1)
    rm -f "$tmpscpt"
    echo "$result"
  }
  _toggle_fullscreen(){
    local app="$1"
    osascript -e "tell application \"$app\" to activate"
    sleep 0.5
    osascript <<'EOF'
tell application "System Events"
  key down 63
  keystroke "f"
  key up 63
end tell
EOF
  }
  
  is_fs=$(_get_fullscreen_state "$app")
  echo "ensure_fullscreen: $app is_fs=$is_fs"
  [[ "$is_fs" == "false" ]] && _toggle_fullscreen "$app"
}
ensure_not_fullscreen(){
  local app="$1"
  local is_fs
  
  # Helpers:
  _get_fullscreen_state(){
    local app="$1"
    local tmpscpt result
    tmpscpt=$(mktemp /tmp/gfs_XXXXXXXXXX)
    cat > "$tmpscpt" <<ASEOF
tell application "$app" to activate
delay 1
tell application "System Events"
  tell process "$app"
    set pos to value of attribute "AXPosition" of window 1
    if (item 1 of pos) = 0 and (item 2 of pos) = 0 then
      return "true"
    else
      return "false"
    end if
  end tell
end tell
ASEOF
    result=$(osascript "$tmpscpt" 2>&1)
    rm -f "$tmpscpt"
    echo "$result"
  }
  _toggle_fullscreen(){
    local app="$1"
    osascript -e "tell application \"$app\" to activate"
    sleep 0.5
    osascript <<'EOF'
tell application "System Events"
  key down 63
  keystroke "f"
  key up 63
end tell
EOF
  }
  
  is_fs=$(_get_fullscreen_state "$app")
  echo "ensure_not_fullscreen: $app is_fs=$is_fs"
  [[ "$is_fs" == "true" ]] && _toggle_fullscreen "$app"
}
excel(){
  python3 "${two}/excel.py" "$@"
}

f_dwnld_async(){
  # Usage: _f_dwnld <input_file> <completed_file> <output_dir>
  # [semaphore] [connector] [login=T] Same calling convention as
  # dwnld_async. 
  # NOTE: connector_limit is accepted for interface compatibility, 
    # but isn't currently used because each download is a separate ffmpeg
    # process. 
  # login=T is also accepted. (login=[[T|true|1|y|yes|on]])
    # Optional login flag can be in ANY position 
    # However, since each pasted cURL already contains its cookies/headers, 
    # the current ffmpeg downloader doesn't need Selenium login. 
  local login_mode=0 
  local -a _args=() 
  local _a 
  for _a in "$@"; do
    if [[ "${(L)_a}" == login=* ]]; then case "${(L)${_a#*=}}" in t|true|1|y|yes|on) login_mode=1 ;; esac && continue; fi
    _args+=("$_a")
  done
  set -- "${_args[@]}"
  local input_file="$1"; completed_file="$2"; output_dir="$3"; semaphore_limit="${4:-10}"; connector_limit="${5:-20}"
  local retries=3   # Internal setting; not part of the public argument interface.
  local scraper="/tmp/f_dwnld_$$.py"
  [[ -f "$input_file" ]] || { echo "_f_dwnld: input file not found: $input_file" && return 1 }
  mkdir -p "$output_dir" && touch "$completed_file" 
  open "$input_file"  # Open the input file so you can paste the copied cURLs into it.
  read "ignore?Click enter once you have pasted/saved all the cURLs... "
  qte && sleep 0.25
  cat > "$scraper" <<'PYSCRIPT'
#!/usr/bin/env python3
import sys
import os
import re
import shlex
import asyncio
import glob
import hashlib
from datetime import datetime
from urllib.parse import urlsplit, unquote
from tqdm import tqdm
# cURL-unit handling
def split_curl_units(text):
    """
    Treat each complete top-level `curl ...` command as ONE item.
    Example:
        curl --url 'URL1' \
          -H 'foo: bar' \
          -b 'cookie=x' \
        curl --url 'URL2' \
          -H 'foo: baz' \
          -b 'cookie=y' \
    becomes two cURL units.
    """
    units = []
    current = []
    for line in text.replace("\r\n", "\n").splitlines():
        if re.match(r'^\s*curl(?:\s|$)', line):
            if current:
                unit = "\n".join(current).strip()
                if unit:
                    units.append(unit)
            current = [line]
        elif current:
            current.append(line)
    if current:
        unit = "\n".join(current).strip()
        if unit:
            units.append(unit)
    return units
def unit_key(unit):
    """
    Canonical representation used for comparing/de-duplicating cURL units.
    """
    return unit.replace("\r\n", "\n").strip()
def read_units(path):
    """
    Read a file and return complete cURL units.
    """
    if not os.path.exists(path):
        return []
    with open(
        path,
        "r",
        encoding="utf-8"
    ) as f:
        return split_curl_units(
            f.read()
        )
def write_units(path, units):
    """
    Write complete cURL blocks separated by one blank line.
    """
    with open(
        path,
        "w",
        encoding="utf-8"
    ) as f:
        if units:
            f.write(
                "\n\n".join(
                    unit.rstrip()
                    for unit in units
                )
                + "\n"
            )
def append_unit(path, unit):
    """
    Append one COMPLETE cURL unit to a file.
    """
    needs_gap = (
        os.path.exists(path)
        and os.path.getsize(path) > 0
    )
    with open(
        path,
        "a",
        encoding="utf-8"
    ) as f:
        if needs_gap:
            f.write("\n")
        f.write(
            unit.rstrip()
            + "\n"
        )
def has_cookie_line(unit):
    """
    Return True only if the cURL unit contains a cookie line of the form:
        -b 'COOKIE_TEXT_HERE' \\
    Whitespace before -b is allowed.
    Cookie text must not be empty.
    """
    return bool(
        re.search(
            r"(?m)^\s+-b\s+'[^']+'\s*\\\s*$",
            unit
        )
    )
# Parse browser cURL -> ffmpeg URL + headers
def parse_curl(unit):
    """
    Parse a copied browser cURL without executing it.
    Supports:
        curl 'URL'
        curl --url 'URL'
        -H / --header
        -b / --cookie
        -A / --user-agent
        -e / --referer
    Headers/cookies are converted into ffmpeg HTTP headers.
    """
    # Turn multiline shell continuations into one shell-like command.
    #
    # Example:
    #
    # curl --url 'url' \
    #   -H 'foo: bar' \
    #   -b 'x=y'
    #
    # becomes logically:
    #
    # curl --url 'url' -H 'foo: bar' -b 'x=y'
    flat = re.sub(
        r'\\\s*\n\s*',
        ' ',
        unit.strip()
    )
    try:
        argv = shlex.split(
            flat,
            posix=True
        )
    except ValueError as e:
        raise ValueError(
            f"could not parse cURL: {e}"
        )
    if (
        not argv
        or os.path.basename(argv[0]) != "curl"
    ):
        raise ValueError(
            "item does not start with curl"
        )
    url = None
    headers = []
    cookie = None
    i = 1
    while i < len(argv):
        a = argv[i]
        # URL
        if (
            a == "--url"
            and i + 1 < len(argv)
        ):
            url = argv[i + 1]
            i += 2
            continue
        if a.startswith("--url="):
            url = a.split(
                "=",
                1
            )[1]
            i += 1
            continue
        # Header
        if (
            a in ("-H", "--header")
            and i + 1 < len(argv)
        ):
            headers.append(
                argv[i + 1]
            )
            i += 2
            continue
        if a.startswith("--header="):
            headers.append(
                a.split(
                    "=",
                    1
                )[1]
            )
            i += 1
            continue
        # Cookie
        if (
            a in ("-b", "--cookie")
            and i + 1 < len(argv)
        ):
            cookie = argv[i + 1]
            i += 2
            continue
        if a.startswith("--cookie="):
            cookie = a.split(
                "=",
                1
            )[1]
            i += 1
            continue
        # User Agent
        if (
            a in ("-A", "--user-agent")
            and i + 1 < len(argv)
        ):
            headers.append(
                "User-Agent: "
                + argv[i + 1]
            )
            i += 2
            continue
        if a.startswith("--user-agent="):
            headers.append(
                "User-Agent: "
                + a.split(
                    "=",
                    1
                )[1]
            )
            i += 1
            continue
        # Referer
        if (
            a in ("-e", "--referer")
            and i + 1 < len(argv)
        ):
            headers.append(
                "Referer: "
                + argv[i + 1]
            )
            i += 2
            continue
        if a.startswith("--referer="):
            headers.append(
                "Referer: "
                + a.split(
                    "=",
                    1
                )[1]
            )
            i += 1
            continue
        # Positional URL
        if (
            url is None
            and (
                a.startswith("https://")
                or a.startswith("http://")
            )
        ):
            url = a
        i += 1
    if not url:
        raise ValueError(
            "no http(s) URL found in cURL"
        )
    # If curl supplied cookies through -b/--cookie,
    # convert them into an HTTP Cookie header.
    if cookie:
        # Remove any pre-existing Cookie header to prevent duplicates.
        headers = [
            h
            for h in headers
            if not h.lower().startswith(
                "cookie:"
            )
        ]
        headers.append(
            "Cookie: "
            + cookie
        )
    return url, headers
# Filename handling
def video_id_from_url(url):
    """
    Match the original zsh logic:
        video_id="${url%/media-*}"
        video_id="${video_id:t}"
    Example:
        .../943046504078139392/media-xxxx/master.m3u8
    becomes:
        943046504078139392
    """
    path = unquote(
        urlsplit(url).path
    )
    if "/media-" in path:
        before_media = (
            path
            .split(
                "/media-",
                1
            )[0]
            .rstrip("/")
        )
        vid = before_media.rsplit(
            "/",
            1
        )[-1]
    else:
        vid = ""
    # Fallback for URLs that don't follow /ID/media-*.
    if not vid:
        vid = hashlib.sha1(
            url.encode("utf-8")
        ).hexdigest()[:16]
    # Make filename safe.
    vid = re.sub(
        r'[^A-Za-z0-9._-]+',
        '_',
        vid
    ).strip("._-")
    if vid:
        return vid
    return hashlib.sha1(
        url.encode("utf-8")
    ).hexdigest()[:16]
def output_for(
    url,
    output_dir
):
    video_id = video_id_from_url(
        url
    )
    date_prefix = datetime.now().strftime(
        "%m%d%Y"
    )
    return os.path.join(
        output_dir,
        f"{date_prefix}_{video_id}.mp4"
    )
def already_have(
    url,
    output_dir
):
    """
    Determine whether this video already exists on disk.
    The date prefix is ignored during the broad scan, so:
        08112026_943046504078139392.mp4
    is recognized even if the script is run on another day.
    """
    video_id = video_id_from_url(
        url
    )
    expected = output_for(
        url,
        output_dir
    )
    if os.path.isfile(
        expected
    ):
        return expected
    matches = glob.glob(
        os.path.join(
            output_dir,
            f"????????_{video_id}.mp4"
        )
    )
    for path in matches:
        if os.path.isfile(path):
            return path
    return None
# One ffmpeg download
async def download_one(
    unit,
    output_dir,
    semaphore,
    retries
):
    try:
        url, headers = parse_curl(
            unit
        )
    except Exception as e:
        return (
            unit,
            False,
            str(e),
            None
        )
    existing = already_have(
        url,
        output_dir
    )
    if existing:
        return (
            unit,
            True,
            "already exists",
            existing
        )
    final = output_for(
        url,
        output_dir
    )
    # ffmpeg writes to a temporary MP4 first.
    #
    # The .part.mp4 file is renamed to the actual output name
    # only if ffmpeg exits successfully.
    temp = (
        final[:-4]
        + ".part.mp4"
    )
    async with semaphore:
        last_err = ""
        for attempt in range(
            1,
            retries + 1
        ):
            # HLS output cannot reliably resume an arbitrary partially
            # muxed MP4, so each retry starts fresh.
            try:
                if os.path.exists(temp):
                    os.remove(temp)
            except OSError:
                pass
            cmd = [
                "ffmpeg",
                "-hide_banner",
                # Never allow ffmpeg to consume our script stdin.
                "-nostdin",
                # Safe because this only overwrites the temporary .part file.
                "-y",
            ]
            # ffmpeg expects headers separated by CRLF.
            if headers:
                header_blob = (
                    "\r\n".join(headers)
                    + "\r\n"
                )
                cmd += [
                    "-headers",
                    header_blob
                ]
            cmd += [
                "-i",
                url,
                "-c",
                "copy",
                "-movflags",
                "+faststart",
                temp
            ]
            try:
                proc = await asyncio.create_subprocess_exec(
                    *cmd,
                    stdin=asyncio.subprocess.DEVNULL,
                    stdout=asyncio.subprocess.DEVNULL,
                    stderr=asyncio.subprocess.PIPE
                )
                _, err = await proc.communicate()
                err_text = err.decode(
                    "utf-8",
                    errors="replace"
                ).strip()
                # Success
                if (
                    proc.returncode == 0
                    and os.path.isfile(temp)
                    and os.path.getsize(temp) > 0
                ):
                    os.replace(
                        temp,
                        final
                    )
                    return (
                        unit,
                        True,
                        "ok",
                        final
                    )
                # Failure
                if err_text:
                    # Keep the useful tail instead of dumping hundreds
                    # of ffmpeg lines into the progress output.
                    last_err = "\n".join(
                        err_text.splitlines()[-6:]
                    )
                else:
                    last_err = (
                        f"ffmpeg exit "
                        f"{proc.returncode}"
                    )
            except Exception as e:
                last_err = str(e)
            # Remove failed partial file before retrying.
            try:
                if os.path.exists(temp):
                    os.remove(temp)
            except OSError:
                pass
            # Backoff:
            #
            # retry 1 -> wait 5 sec
            # retry 2 -> wait 10 sec
            if attempt < retries:
                await asyncio.sleep(
                    5 * attempt
                )
        return (
            unit,
            False,
            last_err or "ffmpeg failed",
            final
        )
# Main
async def main(
    input_file,
    completed_file,
    output_dir,
    semaphore_limit,
    retries
):
    os.makedirs(
        output_dir,
        exist_ok=True
    )
    # Read complete cURL commands
    input_units = read_units(
        input_file
    )
    completed_units = read_units(
        completed_file
    )
    completed_keys = {
        unit_key(unit)
        for unit in completed_units
    }
    # De-duplicate input while preserving order
    seen = set()
    all_input = []
    for unit in input_units:
        key = unit_key(
            unit
        )
        if (
            key
            and key not in seen
        ):
            seen.add(
                key
            )
            all_input.append(
                unit
            )
    # Don't schedule cURL commands already in the completed file.
    pending = [
        unit
        for unit in all_input
        if unit_key(unit)
        not in completed_keys
    ]
    # Pre-scan filesystem
    pre_completed = []
    still_pending = []
    for unit in pending:
        try:
            url, _ = parse_curl(
                unit
            )
            existing = already_have(
                url,
                output_dir
            )
        except Exception:
            existing = None
        if existing:
            pre_completed.append(
                unit
            )
        else:
            still_pending.append(
                unit
            )
    if pre_completed:
        for unit in pre_completed:
            append_unit(
                completed_file,
                unit
            )
            completed_keys.add(
                unit_key(unit)
            )
        pending = still_pending
        # Immediately remove pre-completed units from the input file.
        write_units(
            input_file,
            [
                unit
                for unit in all_input
                if unit_key(unit)
                not in completed_keys
            ]
        )
        print(
            f"[pre-scan] "
            f"{len(pre_completed)} video(s) "
            f"already on disk; "
            f"logged and removed from input."
        )
    # Determine total counts
    total_keys = (
        set(completed_keys)
        |
        {
            unit_key(unit)
            for unit in all_input
        }
    )
    total = len(
        total_keys
    )
    already_done = len(
        completed_keys
    )
    if not pending:
        print(
            f"All {total} cURL item(s) "
            f"already downloaded."
        )
        # Even if there is nothing to download, still perform the
        # final malformed/no-cookie cleanup before exiting.
        remaining_units = read_units(
            input_file
        )
        valid_remaining = [
            unit
            for unit in remaining_units
            if has_cookie_line(unit)
        ]
        removed_invalid = (
            len(remaining_units)
            - len(valid_remaining)
        )
        write_units(
            input_file,
            valid_remaining
        )
        if removed_invalid:
            print(
                f"[cleanup] Removed "
                f"{removed_invalid} cURL unit(s) "
                f"missing a -b cookie line."
            )
        return
    print(
        f"Downloading {len(pending)} "
        f"cURL item(s) "
        f"({already_done}/{total} already done)"
    )
    semaphore = asyncio.Semaphore(
        semaphore_limit
    )
    newly_completed = []
    lock = asyncio.Lock()
    # Download one unit and immediately log success
    async def download_and_log(
        unit
    ):
        result = await download_one(
            unit,
            output_dir,
            semaphore,
            retries
        )
        (
            unit_r,
            success,
            msg,
            output
        ) = result
        if success:
            async with lock:
                key = unit_key(
                    unit_r
                )
                if key not in completed_keys:
                    append_unit(
                        completed_file,
                        unit_r
                    )
                    completed_keys.add(
                        key
                    )
                    newly_completed.append(
                        unit_r
                    )
        return result
    # Schedule all pending downloads
    tasks = [
        asyncio.create_task(
            download_and_log(
                unit
            )
        )
        for unit in pending
    ]
    # Overall progress bar
    overall = tqdm(
        total=len(tasks),
        desc=f"{already_done}/{total}",
        unit="curl"
    )
    with overall:
        for task in asyncio.as_completed(
            tasks
        ):
            (
                unit_r,
                success,
                msg,
                output
            ) = await task
            done_count = len(
                completed_keys
            )
            overall.set_description(
                f"{done_count}/{total}"
            )
            overall.update(1)
            try:
                url, _ = parse_curl(
                    unit_r
                )
            except Exception:
                url = "<unparseable cURL>"
            if success:
                if msg != "already exists":
                    tqdm.write(
                        f"[ok] {output}"
                    )
            else:
                tqdm.write(
                    f"[warn] Failed: "
                    f"{url}\n"
                    f"{msg}"
                )
    # Rewrite input with ONLY unfinished cURL units
    write_units(
        input_file,
        [
            unit
            for unit in all_input
            if unit_key(unit)
            not in completed_keys
        ]
    )
    # Rewrite completed file de-duplicated
    deduped_completed = []
    seen = set()
    for unit in read_units(
        completed_file
    ):
        key = unit_key(
            unit
        )
        if (
            key
            and key not in seen
        ):
            seen.add(
                key
            )
            deduped_completed.append(
                unit
            )
    write_units(
        completed_file,
        deduped_completed
    )
    # FINAL INPUT CLEANUP
    #
    # After downloads are finished, remove any remaining cURL unit that
    # does NOT contain a line matching:
    #
    #     -b 'COOKIE_TEXT_HERE' \
    #
    # Only the INPUT file is affected.
    # Completed units and downloaded files are untouched.
    remaining_units = read_units(
        input_file
    )
    valid_remaining = [
        unit
        for unit in remaining_units
        if has_cookie_line(unit)
    ]
    removed_invalid = (
        len(remaining_units)
        - len(valid_remaining)
    )
    write_units(
        input_file,
        valid_remaining
    )
    if removed_invalid:
        print(
            f"[cleanup] Removed "
            f"{removed_invalid} cURL unit(s) "
            f"missing a -b cookie line."
        )
    remaining = len(
        valid_remaining
    )
    print(
        f"Done. "
        f"{len(newly_completed)} completed this run, "
        f"{remaining} remaining."
    )
# Entrypoint
if __name__ == "__main__":
    asyncio.run(
        main(
            sys.argv[1],       # input_file
            sys.argv[2],       # completed_file
            sys.argv[3],       # output_dir
            int(sys.argv[4]),  # semaphore_limit
            int(sys.argv[5]),  # retries
        )
    )
PYSCRIPT
  python3 "$scraper"  "$input_file" "$completed_file" "$output_dir" "$semaphore_limit" "$retries" 
  local rc=$?
  rm -f "$scraper" && echo "Done with _f_dwnld." && return $rc
}
find_string () {
	string="${1}" 
	f="${2:-f}" 
	grep -ninw "${string}" "${2}"
}
g_api(){ gapi ; }

gapi () {
	folder="" 
	g_creds="/Library/Informatics/Google_APIs_Creds_Tokens/credentials.json" 
	g_token="/Library/Informatics/Google_APIs_Creds_Tokens/oauth_token_drive.json" 
	printf "\033[2J\033[H" && sleep 0.5 && debug g_creds && debug g_token
}

get_element(){
  # Navigates to URL(s) via selenium and extracts the specified CSS-selector
  # element's outerHTML. Mirrors dwnld_one_html's output format.
  #
  # If [attribute] is given, extracts that attribute's value (e.g. href, src)
  # instead of the element's outerHTML.
  #
  # $2 dispatch: starts with "http" -> treat as URL; else -> treat as file of URLs.
  # Usage: get_element <css_selector> <url_or_file> [output_file] [attribute]
  # Example: get_element 'a.downbtn' "$f" downloads.txt href
  local selector="${1}" src="${2}" of="${3:-element_outfile.txt}" attr="${4}"
  local scraper="/tmp/get_element_scraper_$$.py"
  local pf cleanup_pf=0
  if [[ -z "${selector}" || -z "${src}" ]]; then
    echo "${c9}Usage: get_element <css_selector> <url_or_file> [output_file] [attribute]${c0}"
    return 1
  fi
  # If $2 looks like a URL, write it to a temp pages file; otherwise use as-is.
  if [[ "${src}" == http* ]]; then
    pf="/tmp/get_element_pages_$$.txt"
    print -r -- "${src}" > "${pf}"
    cleanup_pf=1
  else
    if [[ ! -r "${src}" ]]; then echo "${c9}Cannot read links file: ${src}${c0}" && return 1; fi
    pf="${src}"
  fi
  cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys
import time
import re
import os
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.common.exceptions import InvalidSelectorException
def build_driver():
    prefs = {
        "profile.managed_default_content_settings.images": 2
    }
    opts = Options()
    opts.add_argument("--headless=new")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    opts.add_experimental_option("prefs", prefs)
    return webdriver.Chrome(options=opts)
def scrape(pages_file, outfile, selector, attribute=None):
    with open(pages_file, encoding="utf-8") as f:
        urls = [line.strip() for line in f if line.strip()]
    if not urls:
        print("ERROR: pages file is empty.")
        sys.exit(1)
    completed = set()
    if os.path.exists(outfile):
        with open(outfile, encoding="utf-8") as f:
            for line in f:
                m = re.search(r'<!-- ===== PAGE \d+: (.+?) ===== -->', line)
                if m:
                    completed.add(m.group(1).strip())
    remaining = [u for u in urls if u not in completed]
    if not remaining:
        print("[selenium] All URLs already scraped.")
        return
    print(
        f"[selenium] Resuming: "
        f"{len(completed)} done, "
        f"{len(remaining)} remaining."
    )
    driver = build_driver()
    try:
        with open(outfile, "a", encoding="utf-8") as out:
            for i, url in enumerate(remaining, 1):
                print(f"[selenium] ({i}/{len(remaining)}) {url}")
                driver.get(url)
                time.sleep(0.5)
                try:
                    els = driver.find_elements(By.CSS_SELECTOR, selector)
                    if not els:
                        print(
                            f"[selenium] ⚠ element "
                            f"'{selector}' not found on {url}"
                        )
                        content = f"<!-- NOT FOUND: {selector} -->"
                    elif attribute:
                        values = []
                        for el in els:
                            val = el.get_attribute(attribute)
                            if val is not None:
                                values.append(val)
                        content = (
                            "\n".join(values)
                            if values
                            else f"<!-- ATTR NOT PRESENT: {attribute} -->"
                        )
                    else:
                        content = "\n".join(
                            el.get_attribute("outerHTML") or ""
                            for el in els
                        )
                except InvalidSelectorException as e:
                    print(f"[selenium] ✗ invalid selector: {e}")
                    sys.exit(2)
                out.write(
                    f"\n\n<!-- ===== PAGE "
                    f"{len(completed) + i}: {url} ===== -->\n"
                )
                out.write(content)
    finally:
        driver.quit()
if __name__ == "__main__":
    asyncio.run(
        main(
            sys.argv[1],       # input_file
            sys.argv[2],       # completed_file
            sys.argv[3],       # output_dir
            int(sys.argv[4]),  # semaphore_limit
            int(sys.argv[5]),  # retries
        )
    )
PYSCRIPT
  python3 "$scraper" "$input_file" "$completed_file" "$output_dir" "$semaphore_limit" "$retries"
  local rc=$?
  rm -f "$scraper"
  echo "Done with f_dwnld_async."
  return $rc
}
get_elements(){
  # Visit each URL once; for EVERY selector, collect ALL matching values.
  # Union (not fallback): results from all selectors are appended together.
  # Each selector independently retries up to ROUNDS times (sleep between) to
  # catch JS-injected elements; empty selectors just contribute nothing.
  # Write everything to ONE file (append).
  # Usage: get_elements <url_or_file> <output> <attr> <sel1> <sel2> [...] [login=T]
  #   <attr>   = attribute name (src, href, ...) or '-' for outerHTML
  #   login=T  = open a VISIBLE Chrome to sign in first, then scrape headless.
  #              login=F (or omitted) = headless from the start (unchanged).
  # Tunables via env: GETEL_ROUNDS (default 3), GETEL_RETRY_SLEEP (default 1.0),
  #                   GETEL_PROFILE (default ${HOME}/.cache/getel_chrome_profile), GETEL_LOGIN_URL
  local src="${1}" of="${2}" attr="${3}"
  if [[ -z "${src}" || -z "${of}" || -z "${attr}" || -z "${4}" ]]; then
    echo "${c9}Usage: get_elements <url_or_file> <output> <attr> <sel1> <sel2> [...]${c0}"
    return 1
  fi
  shift 3
  # --- optional login flag: login=T|true|1|y|yes|on, in ANY position ---
  # Parsed out here (any position) so it is never passed to Python as a selector.
  local login_mode=0
  local -a _sel=()
  local _a
  for _a in "$@"; do
    if [[ "${(L)_a}" == login=* ]]; then
      case "${(L)${_a#*=}}" in
        t|true|1|y|yes|on) login_mode=1 ;;
      esac
      continue                 # drop the login=… token (whether T or F)
    fi
    _sel+=("$_a")
  done
  set -- "${_sel[@]}"
  if (( $# == 0 )); then
    echo "${c9}get_elements: no CSS selectors provided.${c0}"; return 1
  fi
  if (( login_mode )); then
    echo "${c12}get_elements: LOGIN mode ON — a visible Chrome will open for sign-in, then it goes headless.${c0}"
  fi
  local scraper="/tmp/get_element_union_$$.py"
  local pf cleanup_pf=0
  if [[ "${src}" == http* ]]; then
    pf="/tmp/get_element_union_pages_$$.txt"
    print -r -- "${src}" > "${pf}"
    cleanup_pf=1
  else
    if [[ ! -r "${src}" ]]; then echo "${c9}Cannot read links file: ${src}${c0}"; return 1; fi
    pf="${src}"
  fi
  cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys
import time
import re
import os
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.common.exceptions import InvalidSelectorException
from datetime import datetime
ROUNDS = int(os.environ.get("GETEL_ROUNDS", "3"))
RETRY_SLEEP = float(os.environ.get("GETEL_RETRY_SLEEP", "1.0"))
DEDUP = os.environ.get("GETEL_DEDUP", "1") == "1"
LOGIN = os.environ.get("GETEL_LOGIN", "0") == "1"
PROFILE = os.environ.get("GETEL_PROFILE", "")
LOGIN_URL = os.environ.get("GETEL_LOGIN_URL", "")
SCROLL = os.environ.get("GETEL_SCROLL", "1") == "1"
if LOGIN and not PROFILE:
    PROFILE = os.path.expanduser("${HOME}/.cache/getel_chrome_profile")
def build_driver(headless=True, block_images=True):
    prefs = {"profile.managed_default_content_settings.images": 2 if block_images else 1}
    opts = Options()
    if headless:
        opts.add_argument("--headless=new")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    # Reuse a persistent profile so a manual login carries over to the headless run.
    if LOGIN and PROFILE:
        opts.add_argument(f"--user-data-dir={PROFILE}")
    opts.add_experimental_option("prefs", prefs)
    return webdriver.Chrome(options=opts)
def autoscroll(driver, step=1000, pause=0.4, max_loops=40):
    """Scroll top->bottom in steps to trigger lazy-loaded images, then back to top."""
    reached = 0
    for _ in range(max_loops):
        driver.execute_script("window.scrollBy(0, arguments[0]);", step)
        time.sleep(pause)
        at_bottom = driver.execute_script(
            "return (window.innerHeight + window.scrollY) >= (document.body.scrollHeight - 2);")
        reached = reached + 1 if at_bottom else 0
        if reached >= 2:
            break
    driver.execute_script("window.scrollTo(0, 0);")
    time.sleep(0.3)
def interactive_login(first_url):
    # Open a VISIBLE Chrome (same profile) so the user can sign in, wait for
    # ENTER, then quit. The headless driver started afterwards reuses the
    # profile's cookies, so it is already signed in.
    target = LOGIN_URL or first_url
    print("\n[selenium] LOGIN MODE: opening a visible Chrome window to sign in.")
    if target:
        print(f"[selenium] login window -> {target}")
    drv = build_driver(headless=False, block_images=False)
    try:
        if target:
            drv.get(target)
    except Exception as e:
        print(f"[selenium] (warning) could not open login URL: {e}")
    print("=" * 64)
    print("  Sign in in the Chrome window that just opened.")
    print("  When you are fully signed in, return here and press ENTER.")
    print("=" * 64)
    try:
        input("  >>> Press ENTER once signed in to continue headless... ")
    except EOFError:
        pass
    try:
        drv.quit()
    except Exception:
        pass
    time.sleep(1)  # give Chrome a moment to release the profile lock
    print("[selenium] Login window closed. Resuming in headless mode.\n")
def load_completed(outfile):
    done = set()
    if os.path.exists(outfile):
        with open(outfile, encoding="utf-8") as f:
            for line in f:
                m = re.search(r'<!-- ===== PAGE \d+: (.+?)(?: \(matched .+?\))? ===== -->', line)
                if m:
                    done.add(m.group(1).strip())
    return done
def extract_values(els, attribute):
    if not els:
        return []
    if attribute:
        out = []
        for el in els:
            v = el.get_attribute(attribute)
            if not v and attribute == "src":
                for alt in ("data-src", "data-url", "data-original"):
                    v = el.get_attribute(alt)
                    if v:
                        break
                if not v and (ss := el.get_attribute("srcset")):
                    v = ss.split(",")[-1].strip().split(" ")[0]
            if v:
                out.append(v)
        return out
    return [el.get_attribute("outerHTML") or "" for el in els]
def collect_selector(driver, sel, attribute):
    # Retry one selector up to ROUNDS times until it yields something.
    for r in range(1, ROUNDS + 1):
        try:
            els = driver.find_elements(By.CSS_SELECTOR, sel)
        except InvalidSelectorException as e:
            print(f"[selenium] invalid selector '{sel}': {e}")
            sys.exit(2)
        vals = extract_values(els, attribute)
        if vals:
            return vals, r
        if r < ROUNDS:
            time.sleep(RETRY_SLEEP)
    return [], None
def scrape(pages_file, outfile, attribute, selectors):
    with open(pages_file, encoding="utf-8") as f:
        urls = []
        skipped = 0
        for line in f:
            s = line.strip()
            if not s:
                continue
            if s.startswith("http://") or s.startswith("https://"):
                urls.append(s)
            else:
                skipped += 1          # skip comment markers / junk, not just blanks
    if skipped:
        print(f"[selenium] skipped {skipped} non-URL line(s) in {pages_file} "
              f"(only http/https lines are visited).")
    if not urls:
        print("ERROR: no http(s) URLs found in pages file.")
        sys.exit(1)
    completed = load_completed(outfile)
    remaining = [u for u in urls if u not in completed]
    if not remaining:
        print("[selenium] All URLs already scraped.")
        return
    print(f"[selenium] Resuming: {len(completed)} done, {len(remaining)} remaining.")
    print(f"[selenium] Union mode: {len(selectors)} selector(s), up to {ROUNDS} "
          f"rounds each, {RETRY_SLEEP}s between attempts.")
    count = len(completed)
    if LOGIN:
        interactive_login(remaining[0] if remaining else "")
    driver = build_driver()
    try:
        with open(outfile, "a", encoding="utf-8") as out:
            for i, url in enumerate(remaining, 1):
                print(f"[selenium] ({i}/{len(remaining)}) {url}")
                driver.get(url)
                time.sleep(0.5)
                if SCROLL:
                    autoscroll(driver)      # force lazy-loaded imgs to populate src
                all_vals = []
                matched = []
                seen = set()
                for sel in selectors:
                    vals, rnd = collect_selector(driver, sel, attribute)
                    if vals:
                        short = sel if len(sel) <= 40 else sel[:37] + "..."
                        matched.append(f"{short} r{rnd} x{len(vals)}")
                        for v in vals:
                            if DEDUP and v in seen:
                                continue
                            seen.add(v)
                            all_vals.append(v)
                count += 1
                if all_vals:
                    print(f"{datetime.now().time()}")
                    print(f"[selenium] \u2713 {len(all_vals)} value(s) from "
                          f"{len(matched)}/{len(selectors)} selector(s)")
                    out.write(f"\n\n<!-- ===== PAGE {count}: {url} "
                              f"(matched {' + '.join(matched)}) ===== -->\n")
                    out.write("\n".join(all_vals))
                else:
                    print(f"{datetime.now().time()}")
                    print(f"[selenium] \u2717 no match from any selector after {ROUNDS} rounds")
                    out.write(f"\n\n<!-- ===== PAGE {count}: {url} ===== -->\n")
                    out.write(f"<!-- NOT FOUND after {ROUNDS} rounds: {' | '.join(selectors)} -->")
                out.flush()
    finally:
        driver.quit()
if __name__ == "__main__":
    pages_file = sys.argv[1]
    outfile = sys.argv[2]
    attribute = sys.argv[3]
    if attribute in ("-", "none", "html", "outerHTML"):
        attribute = None
    selectors = sys.argv[4:]
    scrape(pages_file, outfile, attribute, selectors)
PYSCRIPT
  GETEL_ROUNDS="${GETEL_ROUNDS:-3}" GETEL_RETRY_SLEEP="${GETEL_RETRY_SLEEP:-1.0}" \
  GETEL_DEDUP="${GETEL_DEDUP:-1}" \
  GETEL_LOGIN="${login_mode}" \
  GETEL_PROFILE="${GETEL_PROFILE:-$HOME/.cache/getel_chrome_profile}" \
  GETEL_LOGIN_URL="${GETEL_LOGIN_URL:-}" \
    python3 "${scraper}" "${pf}" "${of}" "${attr}" "$@"
  local rc=$?
  rm -f "${scraper}"
  [[ "${cleanup_pf}" == "1" ]] && rm -f "${pf}"
  if (( rc == 0 )); then
    echo "${c10}Done -> ${of}${c0}"
  else
    echo "${c9}get_elements exited with code ${rc}${c0}"
  fi
  return $rc
}
get_elements_parallel(){
  # Same contract as get_elements() (union across selectors, one output file,
  # resumable), but fixes the three things that make get_elements slow:
  #   1. Selector retries are ROUND-BATCHED per page (one shared sleep covers
  #      all still-unmatched selectors) instead of each selector sleeping on
  #      its own — was O(selectors x rounds) sleeps per page, now O(rounds).
  #   2. autoscroll() only runs when it can matter (attr == "src", i.e.
  #      lazy-loaded images/video) unless GETEL_SCROLL overrides it.
  #   3. Multiple Chrome workers pull URLs off a shared queue in parallel
  #      instead of one driver walking the page list serially.
  # Usage: get_elements_parallel <url_or_file> <output> <attr> <sel1> <sel2> [...] [login=T/F] [headless=T/F]
  #   <attr>      = attribute name (src, href, ...) or '-' for outerHTML
  #   login=T     = open a VISIBLE Chrome to sign in first; the signed-in
  #                 profile is then cloned once per worker.
  #   headless=T  = worker Chromes run headless (default).
  #   headless=F  = worker Chromes stay visible.
  #                 Login is always visible when login=T, regardless of this setting.
  # Tunables via env: GETEL_ROUNDS (default 3), GETEL_RETRY_SLEEP (default 1.0),
  #                   GETEL_WORKERS (current 5), GETEL_SCROLL (unset = auto),
  #                   GETEL_PROFILE (default ${HOME}/.cache/getel_chrome_profile), GETEL_LOGIN_URL
  local src="${1}" of="${2}" attr="${3}"
  if [[ -z "${src}" || -z "${of}" || -z "${attr}" || -z "${4}" ]]; then
    echo "${c9}Usage: get_elements_parallel <url_or_file> <output> <attr> <sel1> <sel2> [...]${c0}"
    return 1
  fi
  shift 3
  local login_mode=0
  local headless_mode=1
  local -a _sel=()
  local _a
  for _a in "$@"; do
    if [[ "${(L)_a}" == login=* ]]; then
      case "${(L)${_a#*=}}" in
        t|true|1|y|yes|on) login_mode=1 ;;
        f|false|0|n|no|off) login_mode=0 ;;
      esac
      continue
    fi
    if [[ "${(L)_a}" == headless=* ]]; then
      case "${(L)${_a#*=}}" in
        t|true|1|y|yes|on) headless_mode=1 ;;
        f|false|0|n|no|off) headless_mode=0 ;;
      esac
      continue
    fi
    _sel+=("$_a")
  done
  set -- "${_sel[@]}"
  if (( $# == 0 )); then
    echo "${c9}get_elements_parallel: no CSS selectors provided.${c0}"; return 1
  fi
  if (( login_mode )); then
    echo "${c12}get_elements_parallel: LOGIN mode ON — a visible Chrome will open for sign-in first.${c0}"
  fi
  if (( headless_mode )); then
    echo "${c12}get_elements_parallel: worker Chrome mode = HEADLESS.${c0}"
  else
    echo "${c12}get_elements_parallel: worker Chrome mode = VISIBLE.${c0}"
  fi
  local scraper="/tmp/get_element_union_parallel_$$.py"
  local pf cleanup_pf=0
  if [[ "${src}" == http* ]]; then
    pf="/tmp/get_element_union_parallel_pages_$$.txt"
    print -r -- "${src}" > "${pf}"
    cleanup_pf=1
  else
    if [[ ! -r "${src}" ]]; then echo "${c9}Cannot read links file: ${src}${c0}"; return 1; fi
    pf="${src}"
  fi
  cat > "${scraper}" << 'PYSCRIPT'
#!/usr/bin/env python3
import sys
import time
import re
import os
import shutil
import threading
import queue
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.common.exceptions import InvalidSelectorException
ROUNDS = int(os.environ.get("GETEL_ROUNDS", "3"))
RETRY_SLEEP = float(os.environ.get("GETEL_RETRY_SLEEP", "1.0"))
DEDUP = os.environ.get("GETEL_DEDUP", "1") == "1"
LOGIN = os.environ.get("GETEL_LOGIN", "0") == "1"
HEADLESS = os.environ.get("GETEL_HEADLESS", "1") == "1"
PROFILE = os.environ.get("GETEL_PROFILE", "")
LOGIN_URL = os.environ.get("GETEL_LOGIN_URL", "")
WORKERS = max(1, int(os.environ.get("GETEL_WORKERS", "5")))
SCROLL_ENV = os.environ.get("GETEL_SCROLL")  # None = auto-decide from attribute
if LOGIN and not PROFILE:
    PROFILE = os.path.expanduser("${HOME}/.cache/getel_chrome_profile")
print_lock = threading.Lock()
write_lock = threading.Lock()
count_lock = threading.Lock()
def log(msg):
    with print_lock:
        print(msg)
# headless mode toggle
def build_driver(profile_dir=None, headless=False, block_images=True):
    prefs = {"profile.managed_default_content_settings.images": 2 if block_images else 1}
    opts = Options()
    if headless:
        opts.add_argument("--headless=new")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    if profile_dir:
        opts.add_argument(f"--user-data-dir={profile_dir}")
    opts.add_experimental_option("prefs", prefs)
    return webdriver.Chrome(options=opts)
def autoscroll(driver, step=800, pause=0.5, max_loops=500):
    """Scroll through dynamically growing pages until the bottom stabilizes."""
    stable = 0
    last_height = 0
    for _ in range(max_loops):
        driver.execute_script(
            "window.scrollBy(0, arguments[0]);",
            step
        )
        time.sleep(pause)
        scroll_y = driver.execute_script("return window.scrollY")
        inner_h = driver.execute_script("return window.innerHeight")
        page_h = driver.execute_script(
            "return Math.max(document.body.scrollHeight, document.documentElement.scrollHeight)"
        )
        if page_h == last_height and scroll_y + inner_h >= page_h - 10:
            stable += 1
        else:
            stable = 0
        last_height = page_h
        if stable >= 6:
            break
    time.sleep(1)
# def autoscroll(driver, step=1000, pause=0.4, max_loops=40):
    # """Scroll top->bottom in steps to trigger lazy-loaded images, then back to top."""
    # reached = 0
    # for _ in range(max_loops):
        # driver.execute_script("window.scrollBy(0, arguments[0]);", step)
        # time.sleep(pause)
        # at_bottom = driver.execute_script(
            # "return (window.innerHeight + window.scrollY) >= (document.body.scrollHeight - 2);")
        # reached = reached + 1 if at_bottom else 0
        # if reached >= 2:
            # break
    # driver.execute_script("window.scrollTo(0, 0);")
    # time.sleep(0.3)
def interactive_login(first_url):
    target = LOGIN_URL or first_url
    print("\n[selenium] LOGIN MODE: opening a visible Chrome window to sign in.")
    if target:
        print(f"[selenium] login window -> {target}")
    drv = build_driver(profile_dir=PROFILE, headless=False, block_images=False)
    try:
        if target:
            drv.get(target)
    except Exception as e:
        print(f"[selenium] (warning) could not open login URL: {e}")
    print("=" * 64)
    print("  Sign in in the Chrome window that just opened.")
    print("  When you are fully signed in, return here and press ENTER.")
    print("=" * 64)
    try:
        next_mode = "headless" if HEADLESS else "visible"
        input(f"  >>> Press ENTER once signed in to continue {next_mode}... ")
    except EOFError:
        pass
    try:
        drv.quit()
    except Exception:
        pass
    time.sleep(1)  # give Chrome a moment to release the profile lock
    next_mode = "headless" if HEADLESS else "visible"
    print(f"[selenium] Login window closed. Resuming with {next_mode} worker Chrome(s).\n")
def clone_profiles(n):
    # Copy the signed-in profile into N worker-local dirs so parallel headless
    # Chromes don't fight over one --user-data-dir lock.
    dirs = []
    base = PROFILE.rstrip("/")
    for i in range(n):
        d = f"{base}_worker{i}"
        shutil.rmtree(d, ignore_errors=True)
        shutil.copytree(PROFILE, d)
        dirs.append(d)
    return dirs
def load_completed(outfile):
    done = set()
    if os.path.exists(outfile):
        with open(outfile, encoding="utf-8") as f:
            for line in f:
                m = re.search(r'<!-- ===== PAGE \d+: (.+?)(?: \(matched .+?\))? ===== -->', line)
                if m:
                    done.add(m.group(1).strip())
    return done
def extract_values(els, attribute):
    if not els:
        return []
    if attribute == "url":
        out = []
        for el in els:
            v = None
            # Order matters: prefer the actual attachment/media URL
            # over any lazy-loader placeholder src.
            for attr in ("href", "data-src", "data-poster", "src"):
                v = el.get_attribute(attr)
                if v:
                    break
            if not v and (ss := el.get_attribute("srcset")):
                v = ss.split(",")[-1].strip().split(" ")[0]
            if v:
                out.append(v)
        return out
    if attribute:
        out = []
        for el in els:
            v = el.get_attribute(attribute)
            if not v and attribute == "src":
                for alt in ("data-src", "data-url", "data-original"):
                    v = el.get_attribute(alt)
                    if v:
                        break
                if not v and (ss := el.get_attribute("srcset")):
                    v = ss.split(",")[-1].strip().split(" ")[0]
            if v:
                out.append(v)
        return out
    return [el.get_attribute("outerHTML") or "" for el in els]
def collect_page(driver, selectors, attribute):
    # Round-based batched retry: ONE shared sleep per round covers every
    # still-unmatched selector, instead of each selector sleeping on its own
    # (the O(selectors x rounds) sleep cost in plain get_elements).
    results = {}
    rounds_hit = {}
    pending = list(selectors)
    for r in range(1, ROUNDS + 1):
        still_pending = []
        for sel in pending:
            try:
                els = driver.find_elements(By.CSS_SELECTOR, sel)
            except InvalidSelectorException as e:
                log(f"[selenium] invalid selector '{sel}': {e}")
                os._exit(2)
            vals = extract_values(els, attribute)
            if vals:
                results[sel] = vals
                rounds_hit[sel] = r
            else:
                still_pending.append(sel)
        pending = still_pending
        if not pending or r == ROUNDS:
            break
        time.sleep(RETRY_SLEEP)
    return results, rounds_hit
def worker(wid, profile_dir, url_q, out_handle, selectors, attribute, need_scroll, count_state, total):
    driver = build_driver(profile_dir=profile_dir, headless=HEADLESS)
    try:
        while True:
            try:
                url = url_q.get_nowait()
            except queue.Empty:
                return
            try:
                driver.get(url)
                time.sleep(0.5)
                if need_scroll:
                    autoscroll(driver)
                results, rounds_hit = collect_page(driver, selectors, attribute)
                all_vals, matched, seen = [], [], set()
                for sel in selectors:
                    vals = results.get(sel)
                    if vals:
                        short = sel if len(sel) <= 40 else sel[:37] + "..."
                        matched.append(f"{short} r{rounds_hit[sel]} x{len(vals)}")
                        for v in vals:
                            if DEDUP and v in seen:
                                continue
                            seen.add(v)
                            all_vals.append(v)
                with count_lock:
                    count_state[0] += 1
                    count = count_state[0]
                if all_vals:
                    log(f"[w{wid}] ({count}/{total}) ✓ {len(all_vals)} value(s) from "
                        f"{len(matched)}/{len(selectors)} selector(s) -- {url}")
                    block = (f"\n\n<!-- ===== PAGE {count}: {url} "
                             f"(matched {' + '.join(matched)}) ===== -->\n" + "\n".join(all_vals))
                else:
                    log(f"[w{wid}] ({count}/{total}) ✗ no match after {ROUNDS} rounds -- {url}")
                    block = (f"\n\n<!-- ===== PAGE {count}: {url} ===== -->\n"
                             f"<!-- NOT FOUND after {ROUNDS} rounds: {' | '.join(selectors)} -->")
                with write_lock:
                    out_handle.write(block)
                    out_handle.flush()
            except Exception as e:
                log(f"[w{wid}] ERROR on {url}: {e}")
    finally:
        driver.quit()
def scrape(pages_file, outfile, attribute, selectors):
    with open(pages_file, encoding="utf-8") as f:
        urls, skipped = [], 0
        for line in f:
            s = line.strip()
            if not s:
                continue
            if s.startswith("http://") or s.startswith("https://"):
                urls.append(s)
            else:
                skipped += 1
    if skipped:
        print(f"[selenium] skipped {skipped} non-URL line(s) in {pages_file} "
              f"(only http/https lines are visited).")
    if not urls:
        print("ERROR: no http(s) URLs found in pages file.")
        sys.exit(1)
    completed = load_completed(outfile)
    remaining = [u for u in urls if u not in completed]
    if not remaining:
        print("[selenium] All URLs already scraped.")
        return
    need_scroll = (SCROLL_ENV == "1") if SCROLL_ENV is not None else (attribute == "src")
    print(f"[selenium] Resuming: {len(completed)} done, {len(remaining)} remaining.")
    if LOGIN:
        interactive_login(remaining[0])
    n_workers = min(WORKERS, len(remaining))
    profile_dirs = clone_profiles(n_workers) if LOGIN else [None] * n_workers
    print(f"[selenium] Parallel union mode: {n_workers} worker(s), {len(selectors)} selector(s), "
          f"Chrome={'headless' if HEADLESS else 'visible'}, "
          f"up to {ROUNDS} batched round(s) @ {RETRY_SLEEP}s, autoscroll={'on' if need_scroll else 'off'}.")
    url_q = queue.Queue()
    for u in remaining:
        url_q.put(u)
    count_state = [len(completed)]
    with open(outfile, "a", encoding="utf-8") as out:
        threads = []
        for wid in range(n_workers):
            t = threading.Thread(
                target=worker,
                args=(wid, profile_dirs[wid], url_q, out, selectors, attribute,
                      need_scroll, count_state, len(urls)),
                daemon=True,
            )
            t.start()
            threads.append(t)
        for t in threads:
            t.join()
    if LOGIN:
        for d in profile_dirs:
            shutil.rmtree(d, ignore_errors=True)
if __name__ == "__main__":
    pages_file = sys.argv[1]
    outfile = sys.argv[2]
    attribute = sys.argv[3]
    if attribute in ("-", "none", "html", "outerHTML"):
        attribute = None
    selectors = sys.argv[4:]
    scrape(pages_file, outfile, attribute, selectors)
PYSCRIPT
  GETEL_ROUNDS="${GETEL_ROUNDS:-3}" GETEL_RETRY_SLEEP="${GETEL_RETRY_SLEEP:-1.0}" \
  GETEL_DEDUP="${GETEL_DEDUP:-1}" \
  GETEL_WORKERS="${GETEL_WORKERS:-5}" \
  GETEL_LOGIN="${login_mode}" \
  GETEL_HEADLESS="${headless_mode}" \
  GETEL_PROFILE="${GETEL_PROFILE:-$HOME/.cache/getel_chrome_profile}" \
  GETEL_LOGIN_URL="${GETEL_LOGIN_URL:-}" \
    python3 "${scraper}" "${pf}" "${of}" "${attr}" "$@"
  local rc=$?
  rm -f "${scraper}"
  [[ "${cleanup_pf}" == "1" ]] && rm -f "${pf}"
  if (( rc == 0 )); then
    echo "${c10}Done -> ${of}${c0}"
  else
    echo "${c9}get_elements_parallel exited with code ${rc}${c0}"
  fi
  return $rc
}
getty(){
  mkdir -p $seven && cd $seven
  cd .. || return 1
  read "name?Enter person's name: "
  read "initials??Enter person's initials: "
  mkdir -p $initials && sleep 0.5
  cd $initials && sleep 0.5
  g_one="getty_one.txt"; g_two="getty_two.txt"; p="p.txt"; pc="pc.txt"; pd="${initials}"
  mkdir -p $pd && touch $g_one
  typeset -x GETEL_WORKERS=5
  : > "$g_one"
  local num
  _name="${name// /%20}" # except spaces replaced with %20
  for num in {1..5}; do 
    root="https://www.gettyimages.com/search/2/image?groupbyevent=false&family=editorial&phrase=${_name}&sort="; url_one="${root}newest&page=${num}"; url_two="${root}mostpopular&page=${num}" 
    echo "${url_one}\n${url_two}" >> "$g_one" && (( ${num} ++ ))
  done
  typeset -x GETEL_SCROLL=1
  get_elements_parallel "$g_one" "$g_two" href  'a[data-testid="mosaicAssetAnchor"][href^="/detail/"]'
  GETEL_SCROLL=0
  get_elements_parallel "$g_two" "$p" srcset 'picture:has(img[data-testid="image-asset"]) source:last-of-type'
  for f in *.txt(N); do if [[ "$f" != "$p" ]]; then rm -- "$f"; fi; done
  for f in $pc(N); do cat $pc >> $p; done
  sed -i '' '/^http/!d' "$p"
  p=p.txt; pc=pc.txt; pd=mb
  dwnld_async $p $pc $pd 30 60 login=F
}
gci(){     _ci_browser gci     GCI      GCI     com.google.Chrome.gci     0         0 "$@"; }
google_api(){ gapi ; }

h.b(){
  cd $Docs/henryblair.online
}
ghf(){
	setopt localoptions extendedglob
	printf '\e[H\e[J'
	sleep 0.5
	_echo bold blue "Finding your string on Hank's GitHub..."
	echo ""

	# GitHub repo name → local clone
	local owner=beardedbaby1010
	local -A repos=(
		Zsh      ${one}/Zsh_repo
		Scripts  ${two}
	)
	local -a order=(Zsh Scripts)

	local gflag="" t sel h r f n line dir b
	[[ $1 == -i ]] && { gflag=-i; shift }
	(( $# )) || { print -u2 "usage: ghf [-i] <text>"; return 1 }
	t=$1

	local -a hits=() out
	for r in $order; do
		dir=${repos[$r]}
		[[ -d $dir/.git ]] || { print -u2 "ghf: no clone at $dir — skipping $r"; continue }
		git -C $dir pull -q --ff-only 2>/dev/null || print -u2 "ghf: $r pull failed — searching local copy"
		if [[ $r == Zsh ]]; then
			(( ${#ZSH_PARTS} )) || { print -u2 "ghf: ZSH_PARTS is empty — skipping Zsh"; continue }
			out=(${(f)"$(git -C $dir grep -nIF $gflag -e "$t" -- ${ZSH_PARTS[@]} 2>/dev/null)"})
		else
			out=(${(f)"$(git -C $dir grep -nIF $gflag -e "$t" 2>/dev/null)"})
		fi
		hits+=("${(@)out/#/$r:}")          # tag each hit with its repo
	done

	(( $#hits )) || { print -u2 "ghf: '$t' not found"; return 1 }

	local hi=$'\e[1;38;5;222m' rs=$'\e[0m'
	local -i i=0 w=$(( COLUMNS - 40 ))
	for h in $hits; do
		(( i++ ))
		r=${h%%:*}; h=${h#*:}
		f=${h%%:*}; h=${h#*:}
		n=${h%%:*}; line=${h#*:}
		line=${line##[[:space:]]#}
		line=${line[1,w]}
		print -nP -- "%F{245}${(l:3:)i})%f %F{141}$r%f/%F{75}${f%.zsh}%f:%F{222}$n%f  "
		if [[ -n $gflag ]]; then
			print -r -- "$line"
		else
			print -r -- "${line//${(b)t}/$hi$t$rs}"
		fi
	done

	echo "\n${bold}${green}Press:\n  Enter  → Skips further steps\n  [1-9]  → Navigates to step outlined above."
	_echo green Selection: && read "sel? "
	[[ $sel == <-> ]] && (( sel >= 1 && sel <= $#hits )) || return 0

	h=$hits[sel]
	r=${h%%:*}; h=${h#*:}
	f=${h%%:*}; h=${h#*:}
	n=${h%%:*}
	b=$(git -C ${repos[$r]} rev-parse --abbrev-ref HEAD 2>/dev/null); [[ -n $b ]] || b=main
	code_ci -l "https://github.com/$owner/$r/blob/$b/${f// /%20}#L$n"
	sleep 0.5 && CH
}
graduating(){
  # Tidies up your working directory during multi-step scripts.
  # Moves files you're done with into ./_done so you can see what's left.
  #
  # Usage:
  #   graduating "move_pattern1 move_pattern2" "rm_pattern1 rm_pattern2"
  #              ─────────── $1 ──────────────  ────────── $2 ──────────
  #   $1 = space-separated files/globs to MOVE into ./_done
  #   $2 = space-separated files/globs to REMOVE (rm -f)
  #
  # Examples:
  #   graduating "1_*.txt A_dir" "trash.txt working.txt"
  #   graduating "*.log output_*(/)" ""           # move only, nothing to rm
  #   graduating "" "*.tmp"                       # rm only, nothing to move
  #   graduating "1_*.(txt|py) done_dir" "tmp_*"
  local move_patterns="$1"    # patterns/files to move into ./_done
  local rm_patterns="$2"      # patterns/files to rm -f
  # ── Move phase ──
  if [[ -n "$move_patterns" ]]; then
    mkdir -p "./_done"
    local -a move_targets
    for pat in ${(z)move_patterns}; do
      # expand glob; (N) = nullglob so no error if nothing matches
      local -a expanded
      eval "expanded=( ${pat}(N) )" 2>/dev/null
      move_targets+=("${expanded[@]}")
    done
    if (( ${#move_targets} > 0 )); then
      for f in "${move_targets[@]}"; do
        echo "${c7}graduating → ./_done:${c21} $f${c0}"
        mv "$f" "./_done/"
      done
    else
      echo "${c21}graduating: no files matched move patterns${c0}"
    fi
  fi
  # ── Remove phase ──
  if [[ -n "$rm_patterns" ]]; then
    local -a rm_targets
    for pat in ${(z)rm_patterns}; do
      local -a expanded
      eval "expanded=( ${pat}(N) )" 2>/dev/null
      rm_targets+=("${expanded[@]}")
    done
    if (( ${#rm_targets} > 0 )); then
      for f in "${rm_targets[@]}"; do
        echo "${c1}graduating rm -f:${c21} $f${c0}"
        rm -f "$f"
      done
    else
      echo "${c21}graduating: no files matched rm patterns${c0}"
    fi
  fi
}
greet_script(){
  local script_path="${SCRIPT_PATH:-$(realpath "$0")}"
  local script_name="$(basename "$script_path")"
  # Center title within 77-char interior
  local title="General Info about ${script_name}!"
  local pad=$(( (77 - ${#title}) / 2 ))
  local centered=$(printf "┃%*s%s%*s┃" $pad "" "$title" $((77 - pad - ${#title})) "")
  # Get files (no dirs), sort by length so longest land in column 3
  local -a files by_len
  files=(${(f)"$(ls -p | grep -v '/')"})
  files=(${files[@]:#})
  # Sort by length: shortest first
  by_len=("${(@)files}")
  for (( _i=1; _i<=${#by_len[@]}; _i++ )); do
    for (( _j=_i+1; _j<=${#by_len[@]}; _j++ )); do
      if (( ${#by_len[$_j]} < ${#by_len[$_i]} )); then
        local _tmp="${by_len[$_i]}"
        by_len[$_i]="${by_len[$_j]}"
        by_len[$_j]="$_tmp"
      fi
    done
  done
  # Distribute into 3 columns (column-down): short→col1, medium→col2, long→col3
  local total=${#by_len[@]}
  local rows=$(( (total + 2) / 3 ))
  local c1_end=$rows
  local c2_end=$(( rows * 2 < total ? rows * 2 : total ))
  local -a col1 col2 col3
  col1=("${(@)by_len[1,$c1_end]}")
  (( c1_end < total )) && col2=("${(@)by_len[$((c1_end+1)),$c2_end]}")
  (( c2_end < total )) && col3=("${(@)by_len[$((c2_end+1)),$total]}")
  # Build file rows
  local file_rows="" label=""
  for (( r=1; r<=rows; r++ )); do
    if (( r == 1 )); then label="┃ Files within cd:   ║";
    else label="┃                    ║"; fi
    file_rows+="
  ${c0}${label}${c21}$(printf ' %-17s' "${col1[$r]}")${c0}╷${c21}$(printf ' %-17s' "${col2[$r]}")${c0}╷${c21} ${col3[$r]}${c0}"
  done
  echo "${c7}Welcome to $script_name!
  ${c0}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
  ${c0}${centered}
  ${c0}╠════════════════════╦════════════════════════════════════════════════════════╣
  ${c0}┃ Script location:   ║ ${c21}\"$script_path\"
  ${c0}┠────────────────────╫────────────────────────────────────────────────────────┨
  ${c0}┃ Current directory: ║ ${c21}$PWD${c0}
  ${c0}┠────────────────────╫──────────────────┬──────────────────┬──────────────────┨${file_rows}
  ${c0}┗━━━━━━━━━━━━━━━━━━━━╩━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛"
}
gv(){ 
  # gv - get variable: reads ${num}_${field} indirectly
  # Requires $num to be set (e.g. num="one")
  # Usage: gv pf  →  echoes the value of $one_pf (if num=one)
  local _v="${num}_${1}"
  echo "${(P)_v}" 
}
j2p(){
  read "in?in: "
  read "out?out: "
  if [[ ! -f "$in" ]]; then
    [[ -f "$in.jpg" ]] && in="$in.jpg"
    [[ -f "$in.jpeg" ]] && in="$in.jpeg"
  fi
  [[ -f "$in" ]] || { echo "file not found"; return 1; }
  python3 -c "from PIL import Image; img=Image.open('$in').convert('RGB'); img.save('$out.pdf', resolution=72.0)"
}
_kck(){
  _key command k
}

_kcq(){
  _key command q
}

_kcsw(){
  _key command shfit w
}

_kcw(){
  _key command w
}

_key(){
  local -A key_codes=([return]=36 [tab]=48 [space]=49 [delete]=51 [escape]=53 [left]=123 [right]=124 [down]=125 [up]=126 [f1]=122 [f2]=120 [f3]=99 [f4]=118 [f5]=96 [f6]=97 [f7]=98 [f8]=100 [f9]=101 [f10]=109 [f11]=103 [f12]=111 [=]=24) 
  local -A cg_codes=([a]=0 [s]=1 [d]=2 [f]=3 [h]=4 [g]=5 [z]=6 [x]=7 [c]=8 [v]=9 [b]=11 [q]=12 [w]=13 [e]=14 [r]=15 [y]=16 [t]=17 [1]=18 [2]=19 [3]=20 [4]=21 [6]=22 [5]=23 [9]=25 [7]=26 [8]=28 [0]=29 [o]=31 [u]=32 [i]=34 [p]=35 [l]=37 [j]=38 [k]=40 [n]=45 [m]=46 [return]=36 [tab]=48 [space]=49 [delete]=51 [escape]=53 [left]=123 [right]=124 [down]=125 [up]=126 [f1]=122 [f2]=120 [f3]=99 [f4]=118 [f5]=96 [f6]=97 [f7]=98 [f8]=100 [f9]=101 [f10]=109 [f11]=103 [f12]=111 [=]=24) 
  local -a args=("$@") 
  local is_string=false
  local target_string="${args[-1]}"
  local key="${args[-1]:l}" 
  local fcn=false 
  local -a modifiers=() 
  local -a cg_flags=() 
  local use_fn=false 
  local arg

  set_args(){
    for arg in "${args[@]:0:$(( ${#args[@]} - 1 ))}"
    do
      case "${arg:l}" in
        (command | cmd) modifiers+=("command down") 
          cg_flags+=(".maskCommand")  ;;
        (shift) modifiers+=("shift down") 
          cg_flags+=(".maskShift")  ;;
        (option | alt) modifiers+=("option down") 
          cg_flags+=(".maskAlternate")  ;;
        (control | ctrl) modifiers+=("control down") 
          cg_flags+=(".maskControl")  ;;
        (fcn | fn) use_fn=true 
          cg_flags+=(".maskSecondaryFn")  ;;
        (string | text) is_string=true ;;
        (*) echo "Error: Unknown modifier '$arg'" && _key_help && return 1 ;;
      esac
    done
  }

  _key_help(){
    echo "Usage: _key [modifiers...] <key>"
    echo "       _key [modifiers...] string <text>"
    echo ""
    echo "Sends one macOS keystroke or types a full string."
    echo ""
    echo "Modifiers:"
    echo "  command     Command / Cmd"
    echo "  shift       Shift"
    echo "  option      Option / Alt"
    echo "  control     Control"
    echo "  fcn         Function / Fn"
    echo "  string      Type a full string/text"
  }

  _if_asks_for_help(){
    if (( ${#args[@]} == 0 )) || [[ "${args[1]}" == "-h" || "${args[1]}" == "--help" || "${args[1]}" == "help" ]]
    then
      _key_help
      return 1
    fi
  }

  main_exec(){
    set_args
    _if_asks_for_help
    local mod_str="${(j:, :)modifiers}" 

    if [[ "$is_string" == true ]]; then
      # Escape quotes and backslashes for AppleScript safety
      local safe_str="${target_string//\\/\\\\}"
      safe_str="${safe_str//\"/\\\"}"
      osascript -e "tell application \"System Events\" to keystroke \"$safe_str\" using {${mod_str}}"
    elif [[ -n "${key_codes[$key]-}" ]]; then
      osascript -e "tell application \"System Events\" to key code ${key_codes[$key]} using {${mod_str}}"
    elif [[ "$key" == [a-z0-9=] ]]; then
      osascript -e "tell application \"System Events\" to keystroke \"$key\" using {${mod_str}}"
    else
      echo "Error: Unknown key or format '$key'" && _key_help && return 1
    fi
    sleep 0.2
  }
  main_exec
}
.kbbe(){
  .kBBE
}                # Kills BBEdit
.kcl(){
  osascript -e "tell application \"Claude\" to activate" && command_qu && osascript -e 'quit app "Claude"'
}                 # Kills Claude
.kd(){
  kill_final
}                  # Kills dock
.kfi(){
  open -a "Finder" && osascript -e 'quit app "Finder"'
}                 # Kills finder
.kte(){
  open -a "TextEdit" && command_shift_w && command_shift_h && osascript -e 'quit app "TextEdit"'
}                 # Kills TextEdit
kill_final(){
  defaults delete com.apple.dock recent-apps 2> /dev/null
  defaults write com.apple.dock show-recents -bool true
  killall Dock
  command_restart_dock
}
kill_main(){
  echo "${c15}Beginning Kill Sequence...${c21}"
  echo "kill_Cl" && .kcl
  echo "kill_BBE" && .kbbe
  echo "kill_final" && kill_final
  command_restart_dock
  open -a Terminal
  echo "${c10}done.kd{c0}"
  CH
}               # Executes
lc () {
	line_count "$@"
}

_lc(){
  for f in "$@"
  do
    linecounts=$(wc -l < "$f") 
    pbc ${linecounts}
  done
  lines=${linecounts} ; lns=${linecounts} ; line_count=${linecounts} ; lc=${linecounts}
}

left () {
	local text="$1" 
	local num="${2:-1}" 
	echo -n "${text[1,num]}"
}
len() {
  local text="$1"
  echo -n "${#text}"
}
line_count(){
  for f in "$@"; do linecounts=$(wc -l < "$f"); printf "${bold}${blue}%-10s${reset}${dgrey}%s lines\n" "${f}: " "${linecounts}"; done
}

_line_count(){
  _lc "$@"
}

lln () {
	n=0 
	printf "\033[2J\033[H"
	printf '%s%s%s\n' "${bold}${white}${n}. String  ${blue}= " "\$1 = " "${dgrey}${_bo}${1}" && (( n++ ))
	printf '%s%s%s\n' "${bold}${white}${n}. File    ${blue}= " "\$2 = " "${dgrey}${_bo}${2}" && (( n++ ))
	printf '%s%s%s\n' "${bold}${white}${n}. Command ${blue}= " "" "${dgrey}${_bo}grep -n \'\${1}\' \"\$fi\" | cut -d: -f1" && (( n++ ))
	val=$(grep -n "${1}" "$fi" | cut -d: -f1) 
	printf '%s%s%s\n' "${bold}${white}${n}. Result  ${orange}→ ${val}" "" "${reset}" && (( n++ ))
}

nsqip(){
  cd "$Docs/NSQIP"
}
od(){
  open ${1:-${PWD}}
}
of(){
  dest="${1:-$HOME}"
  [[ -d $dest ]] || { echo "_of: not a directory: $dest"; return 1 }
  _of_term_(){
    open -a Terminal
    _key command t
    print -rn -- 'source <(gh api -H "Accept: application/vnd.github.raw+json" "/repos/beardedbaby1010/zsh/contents/file.zshrc?ref=main")' | pbcopy
    paster
    print -rn -- "cd ${PWD}/${1}" | pbcopy && paster
  }
  _of_finder_(){
    open -a Finder
    if [[ $(osascript -e 'tell application "Finder" to count Finder windows') == 0 ]]; then open "$1" && return; fi
    _key command t
    cpath "$1" && _key command shift g && paster
  }
  _of_term_ "$dest"
  echo "opening finder"
  _of_finder_ "$dest"
  echo "${c10}Done!${c0}"
}
ofi(){
  local dest="${1:-$HOME}"
  dest=$(eval echo "$dest")   # Expand variable if passed as string (e.g. of '$three')
  of_finder
  CH
  echo "${c10}Done!${c0}"
}
oft(){
  local dest="${1:-$HOME}"
  dest=$(eval echo "$dest")   # Expand variable if passed as string (e.g. of '$three')
  _of_term
  CH
  echo "${c10}Done!${c0}"
}
_ogc(){ open -a "Google Chrome" ; }
osi(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # osi — open Safari in a PRIVATE window.  Same flag surface as gci():
    #
    #   osi                    just a private window
    #   osi .                  file://$PWD
    #   osi -l example.com     one URL (bare host gets https://www. prepended)
    #   osi example.com        same thing — bare first arg is treated as -l
    #   osi -f rel/or/abs.html one local file
    #   osi -t urls.txt        one tab per non-comment line
    #
    # WHY THIS CAN'T BE DONE THE gci WAY
    #   Safari has no --incognito and no --user-data-dir.  There is no CLI
    #   switch and no profile directory to point at, so `open -a Safari <url>`
    #   can only ever land in a normal window.  Safari is also not scriptable
    #   into a private window: `tell application "Safari" to make new document`
    #   opens an ORDINARY one.  Private Browsing is reachable only through the
    #   UI, so everything below is System Events keystrokes and therefore needs
    #   Accessibility permission for Terminal.
    #
    #   Consequence: there is no osi analogue of gci's persistent profile.  A
    #   private window is the opposite of a cookie jar you stay signed in to.
    #
    # THE cmd+W HAZARD
    #   Closing the launch window only happens when THIS function started
    #   Safari.  If Safari was already running, osi only adds a window — it
    #   never touches what you already had open.  (And it uses AppleScript
    #   `close every window` rather than cmd+W, so a restored multi-tab session
    #   doesn't leave orphan tabs behind.)
    #
    # Tunables
    #   OSI_NORMAL=1   ordinary window instead of private (gci's GCI_INCOGNITO
    #                  mirror, inverted — here the ordinary window is the odd
    #                  case)
    #   OSI_PASTE=1    paste URLs via the clipboard instead of typing them:
    #                  much faster for long URLs and no escaping worries, but
    #                  it clobbers the clipboard
    #   OSI_WAIT=1.5   seconds to let a cold Safari launch settle
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options extended_glob
  local flag="${1:-}" arg="${2:-}"
  local wait_launch="${OSI_WAIT:-1.5}"
  _osi_running(){ pgrep -x Safari >/dev/null 2>&1 }
  _osi_activate(){
    osascript -e 'tell application "Safari" to activate' >/dev/null 2>&1
    sleep 0.3
  }
  _osi_wincount(){
    local n
    n=$(osascript -e 'tell application "System Events" to tell process "Safari" to count windows' 2>/dev/null)
    [[ $n == <-> ]] || n=0
    print -r -- "$n"
  }
  _osi_trim(){
    local s="$1"
    s="${s##[[:space:]]##}"
    s="${s%%[[:space:]]##}"
    printf '%s' "$s"
  }
  _osi_url(){
    local s="$1"
    if [[ "$s" == http://* || "$s" == https://* || "$s" == file://* ]]; then
      printf '%s' "$s"
    else
      printf 'https://www.%s' "$s"
    fi
  }
  _osi_abs(){
    local a="$1"
    if [[ "$a" = /* ]]; then printf 'file://%s' "$a"
    else printf 'file://%s/%s' "$PWD" "$a"; fi
  }
  _osi_window(){
    # Put a private window up front and leave Safari focused.
    local fresh=0 i before after
    if ! _osi_running; then
      fresh=1
      open -a Safari
      for (( i = 0; i < 25; i++ )); do _osi_running && break; sleep 0.2; done
      sleep "$wait_launch"
    fi
    _osi_activate
    if (( fresh )); then
      osascript -e 'tell application "Safari" to close every window' >/dev/null 2>&1
      sleep 0.4
    fi
    before=$(_osi_wincount)
    if (( ${OSI_NORMAL:-0} )); then
      _key command n
    else
      _key command shift n
    fi
    sleep 0.6
    _osi_activate
    after=$(_osi_wincount)
    if (( after <= before )); then
      print -u2 -- "!! osi: no new window appeared."
      print -u2 -- "   Check Accessibility permission for Terminal (System Settings ->"
      print -u2 -- "   Privacy & Security -> Accessibility), or Private Browsing may be"
      print -u2 -- "   disabled under Screen Time -> Content & Privacy."
      return 1
    fi
    return 0
  }
  _osi_type(){
    # cmd+L -> URL -> Return.
    local url="$1"
    if (( ${OSI_PASTE:-0} )); then
      printf '%s' "$url" | pbcopy
      _key command l && sleep 0.15 && _key command v
    else
      local esc="${url//\\/\\\\}"
      esc="${esc//\"/\\\"}"
      osascript <<EOF >/dev/null 2>&1
tell application "System Events" to tell process "Safari"
  keystroke "l" using {command down}
  delay 0.2
  keystroke "$esc"
end tell
EOF
    fi
    sleep 0.15
    osascript -e 'tell application "System Events" to key code 36' >/dev/null 2>&1
    sleep 0.4
  }
  _osi_open(){
    # $1 = url, $2 = 1 -> new tab first
    (( $2 )) && { _key command t; sleep 0.4 }
    _osi_type "$1"
  }
  osi_l_flag(){ _osi_window && _osi_open "$(_osi_url "$arg")" 0 }
  osi_f_flag(){ _osi_window && _osi_open "$(_osi_abs "$arg")" 0 }
  osi_t_flag(){
    if [[ ! -r "$arg" ]]; then
      print -u2 -- "osi: cannot read file: $arg"
      return 1
    fi
    local -a urls=()
    local line clean i
    while IFS= read -r line || [[ -n "$line" ]]; do
      clean="$(_osi_trim "$line")"
      [[ -z "$clean" || "$clean" == '#'* ]] && continue
      urls+=( "$(_osi_url "$clean")" )
    done < "$arg"
    if (( ${#urls} == 0 )); then
      print -u2 -- "osi: no URLs found in $arg"
      return 1
    fi
    _osi_window || return 1
    for (( i = 1; i <= ${#urls}; i++ )); do
      _osi_open "${urls[i]}" $(( i > 1 ))
    done
    print -- ":: opened ${#urls} tab(s) in a private window"
  }
  # ── dispatch ──────────────────────────────────────────────────────────────
  if [[ $# -eq 0 ]]; then _osi_window; return $?; fi
  if [[ "$1" == "." ]]; then _osi_window && _osi_open "file://${PWD}" 0; return $?; fi
  case "$flag" in
    -l) osi_l_flag ;;
    -f) osi_f_flag ;;
    -t) osi_t_flag ;;
    -*) print -u2 -- "usage: osi [ . | -l URL | -f PATH | -t FILE ]"; return 1 ;;
    *)  arg="$1"; osi_l_flag ;;    # bare arg = -l, the gci papercut fixed
  esac
}
osi_scrub(){
  comment(){
    :
    # The gci_scrub analogue.  A private window writes almost nothing, but
    # Safari still keeps some state outside it — this clears the shared bits a
    # private session can still touch, and leaves cookies alone the way
    # gci_scrub does.  Safari must be QUIT first: it rewrites these on exit.
  }
  emulate -L zsh
  if pgrep -x Safari >/dev/null 2>&1; then
    print -u2 -- "!! Safari is running — quit it first or the files get rewritten"
    return 1
  fi
  local d="${HOME}/Library/Safari"
  rm -f "$d"/History.db* "$d"/TopSites.plist "$d"/RecentlyClosedTabs.plist \
        "$d"/Downloads.plist "$d"/LastSession.plist 2>/dev/null
  rm -rf "${HOME}/Library/Caches/com.apple.Safari" 2>/dev/null
  print -- ":: scrubbed $d (cookies kept)"
}
otr(){ open -a "Terminal" ; }
paster(){ _key command v && _key return ; }
pbc() {
    if [[ -p /dev/stdin ]]; then
        # Handle piped input (e.g., cat file.txt | pbc)
        pbcopy
    elif [[ -f "$1" ]]; then
        # Handle file path argument (e.g., pbc file.txt)
        pbcopy < "$1"
        echo "Copied contents of file: $1"
    elif [[ -n "$1" ]]; then
        echo -n "$1" | pbcopy
        echo "Copied string to clipboard."
    else
        echo "Usage: pbc [file | text] or pipe input into it." >&2
        return 1
    fi
}
pbp() {
    # Simply wraps pbpaste, passing any optional flags (like -n, etc.)
    pbpaste "$@"
}
pdf_func(){
  echo "═══════════════════════════════════════════════════"
  echo "  alt_pdf_chunked: split → render → merge"
  local src="$1"
  [[ -z "$src" ]] && { echo "Usage: alt_pdf_chunked <html_file>"; return 1; }
  [[ ! -s "$src" ]] && { echo "Source not found: $src"; return 1; }
  local dir="${src:A:h}"
  local name="${src:t:r}"
  local out="$dir/${name}.pdf"
  local workdir="$dir/.${name}_chunks"
  local chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  local parallel=4
  command -v gs &>/dev/null || { echo "✗ Ghostscript missing"; return 1; }
  [[ ! -x "$chrome" ]] && { echo "✗ Chrome not found"; return 1; }
  pkill -f "Google Chrome.*--headless" 2>/dev/null; sleep 1
  
  rm -rf "$workdir" "$out"
  mkdir -p "$workdir"
  echo ""
  echo "[1/2] Size-aware chunking (group ~2-3 systems/chunk; recurse on oversize)..."
  local t_split=$SECONDS
  local nchunks
  # Media lives at $four/media (where option 4 downloads it), regardless of where
  # the HTML being rendered sits (e.g. a copy in $four/tmp). Use the real location,
  # not $dir/media, so relative media/ refs rewrite to a path that actually exists.
  local mediadir="${four}/media"; [[ -d "$dir/media" ]] && mediadir="$dir/media"
  nchunks=$(SRC="$src" OUTDIR="$workdir" MEDIADIR="$mediadir" BUDGET=1200000 MAXGROUP=3 python3 << 'PYSPLIT'
import re, os, sys
SRC      = os.environ['SRC']
OUTDIR   = os.environ['OUTDIR']
MEDIADIR = os.environ['MEDIADIR']
BUDGET   = int(os.environ.get('BUDGET', '1200000'))
CLOSE_D  = '</details>'
TAG = {2:'two',3:'three',4:'four',5:'five',6:'six'}
html = open(SRC, encoding='utf-8', errors='replace').read()
mh = re.search(r'^(.*?<body[^>]*>)(.*)</body>', html, re.S)
if not mh:
    sys.exit("no <body>")
head, body = mh.group(1), mh.group(2)
body = re.sub(r'<script\b.*?</script>\s*$', '', body, flags=re.S).rstrip()
body = re.sub(r'(src=["\'])media/', r'\1file://' + MEDIADIR + '/', body)
# Detect structure: <details><summary><hN> (option-4 output) vs <two>..<six> (mk_picless)
FMT = 'details' if '<details open><summary><h2>' in body else 'custom'
def split_by(level, text):
    if FMT == 'details':
        pat = r'(?=<details open><summary><h%d>)' % level
    else:
        pat = r'(?=<%s>)' % TAG[level]
    parts = re.split(pat, text)
    return parts[0], parts[1:]
def open_close(block, level):
    if FMT == 'details':
        m = re.match(r'(\s*<details open><summary><h%d>.*?</h%d></summary>)(.*)(%s\s*)$'
                     % (level, level, CLOSE_D), block, re.S)
    else:
        nm = TAG[level]
        m = re.match(r'(\s*<%s>\s*<h%d>.*?</h%d>)(.*)(</%s>\s*)$'
                     % (nm, level, level, nm), block, re.S)
    return (m.group(1), m.group(2)) if m else None
def close_for(open_tag):
    if '<details' in open_tag[:40]:
        return CLOSE_D
    m = re.search(r'<(two|three|four|five|six)>', open_tag)
    return '</%s>' % m.group(1) if m else ''
chunks = []
def chunkify(ancestor_opens, text, level):
    closes = ''.join(close_for(o) for o in reversed(ancestor_opens))
    pre, blocks = split_by(level, text)
    cur, cursz = [], 0
    def flush():
        nonlocal cur, cursz
        if cur:
            chunks.append(''.join(ancestor_opens) + ''.join(cur) + closes)
            cur, cursz = [], 0
    if pre.strip():
        cur.append(pre); cursz += len(pre)
    for b in blocks:
        if len(b) > BUDGET and level < 6:
            flush()
            oc = open_close(b, level)
            if oc:
                chunkify(ancestor_opens + [oc[0]], oc[1], level + 1)
            else:
                chunks.append(''.join(ancestor_opens) + b + closes)
            continue
        if cur and cursz + len(b) > BUDGET:
            flush()
        cur.append(b); cursz += len(b)
    flush()
chunkify([], body, 2)
for i, c in enumerate(chunks):
    with open(os.path.join(OUTDIR, "chunk_%03d.html" % i), 'w', encoding='utf-8') as f:
        f.write(head + "\n" + c + "</body></html>")
print(len(chunks), "format=" + FMT)
PYSPLIT
)
  [[ -z "$nchunks" || "$nchunks" == "0" ]] && { echo "✗ Split failed"; return 1; }
  echo "  ✓ $nchunks chunks in $(( SECONDS - t_split ))s ($(du -sh "$workdir" | cut -f1) total)"
  echo ""
  echo "[1.5/4] Pre-caching remote images → file:// (eliminates render-time fetches)..."
  local t_cache=$SECONDS
  local cache="$HOME/.uw_img_cache"
  mkdir -p "$cache"
  CACHE_DIR="$cache" CHUNK_DIR="$workdir" python3 << 'PYCACHE'
import os, re, hashlib, urllib.parse, urllib.request, glob, concurrent.futures, sys
cache = os.environ['CACHE_DIR']
chunk_dir = os.environ['CHUNK_DIR']
url_re = re.compile(r'(<img\b[^>]*\bsrc=["\'])(https?://[^"\']+)(["\'])', re.I)
urls = set()
for path in glob.glob(os.path.join(chunk_dir, 'chunk_*.html')):
    with open(path, 'r', encoding='utf-8', errors='replace') as f:
        for m in url_re.finditer(f.read()):
            urls.add(m.group(2))
def local_path(url):
    h = hashlib.sha1(url.encode()).hexdigest()[:16]
    ext = os.path.splitext(urllib.parse.urlparse(url).path)[1] or '.img'
    return os.path.join(cache, f"{h}{ext}")
HEADERS = {
    'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
    'Accept': 'image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8',
    'Accept-Language': 'en-US,en;q=0.9',
    'Referer': 'https://www.uworld.com/',
    'Sec-Fetch-Dest': 'image',
    'Sec-Fetch-Mode': 'no-cors',
    'Sec-Fetch-Site': 'cross-site',
}
def fetch(url):
    p = local_path(url)
    if os.path.exists(p) and os.path.getsize(p) > 0:
        return ('cached', url, p)
    try:
        req = urllib.request.Request(url, headers=HEADERS)
        with urllib.request.urlopen(req, timeout=30) as r:
            data = r.read()
        with open(p, 'wb') as f:
            f.write(data)
        return ('fetched', url, p)
    except Exception as e:
        return (f'err:{e}', url, p)
cached = fetched = err = 0
errors = []
ok_urls = set()
with concurrent.futures.ThreadPoolExecutor(max_workers=16) as ex:
    for status, url, p in ex.map(fetch, urls):
        if status == 'cached': cached += 1; ok_urls.add(url)
        elif status == 'fetched': fetched += 1; ok_urls.add(url)
        else: err += 1; errors.append((status, url))
# Rewrite chunks ONLY for successfully cached URLs — failed fetches keep
# their original https:// URL so Chrome's session can still try at render time.
mapping = {u: 'file://' + local_path(u) for u in ok_urls}
for path in glob.glob(os.path.join(chunk_dir, 'chunk_*.html')):
    with open(path, 'r', encoding='utf-8', errors='replace') as f: txt = f.read()
    new = url_re.sub(lambda m: m.group(1) + mapping.get(m.group(2), m.group(2)) + m.group(3), txt)
    if new != txt:
        with open(path, 'w', encoding='utf-8') as f: f.write(new)
print(f"  {len(urls)} unique imgs: {cached} cached, {fetched} fetched, {err} errors")
for status, url in errors[:5]:
    print(f"  ! {status}: {url}", file=sys.stderr)
if err:
    print(f"  ({err} URLs left as https:// — Chrome will fetch at render time)")
PYCACHE
  echo "  ✓ Image pre-cache in $(( SECONDS - t_cache ))s"
  echo ""
  # Re-glob in case sub-split renamed any chunks
  local chunks=("$workdir"/chunk_*.html)
  local total=${#chunks[@]}
  echo "[2/4] Rendering $total chunks ($parallel slots, sliding window, 180s timeout, skip-existing)..."
  local t_render=$SECONDS
  local pids=()        # active child PIDs
  local pid_chunk=()   # parallel array: chunk basename per pid (for status line)
  local done_n=0 skipped_n=0 timeout_n=0
  # Reap finished pids: collect exit status, free their slots.
  reap(){
    local kept_pids=() kept_chunks=()
    local i
    for (( i = 1; i <= ${#pids[@]}; i++ )); do
      if kill -0 "${pids[i]}" 2>/dev/null; then
        kept_pids+=("${pids[i]}")
        kept_chunks+=("${pid_chunk[i]}")
      else
        wait "${pids[i]}" 2>/dev/null
        local rc=$?
        # 143 = SIGTERM, 137 = SIGKILL (watchdog), 124 = `timeout` if used.
        if (( rc == 124 || rc == 137 || rc == 143 )); then
          (( timeout_n++ ))
          echo "  ⏱  ${pid_chunk[i]} TIMED OUT (rc=$rc)"
        fi
        (( done_n++ ))
      fi
    done
    pids=("${kept_pids[@]}")
    pid_chunk=("${kept_chunks[@]}")
  }
  for chunk in "${chunks[@]}"; do
    local pdf="${chunk%.html}.pdf"
    local log="${chunk%.html}.log"
    local name="${chunk:t:r}"
    # Resumability: skip if pdf already exists and is non-empty
    if [[ -s "$pdf" ]]; then
      echo "  ⏭  skip $name (pdf $(du -h "$pdf" | cut -f1) already on disk)"
      (( skipped_n++ )); (( done_n++ ))
      continue
    fi
    # Wait for a free slot in the sliding window
    while (( ${#pids[@]} >= parallel )); do
      reap
      (( ${#pids[@]} >= parallel )) && sleep 0.5
    done
    # Pure-zsh watchdog: SIGTERM after 180s, SIGKILL 30s later if still alive.
    # (Avoids dep on coreutils' `timeout`. Chrome's --timeout flag won't
    # kill the parent on renderer crash, which is what hangs the pipeline.)
    (
      "$chrome" --headless=new --disable-gpu --no-sandbox \
        --disable-dev-shm-usage --memory-pressure-off \
        --no-pdf-header-footer --run-all-compositor-stages-before-draw \
        --virtual-time-budget=30000 \
        --print-to-pdf="$pdf" "file://$chunk" >"$log" 2>&1 &
      local cpid=$!
      (
        sleep 180; kill -TERM "$cpid" 2>/dev/null
        sleep 30;  kill -KILL "$cpid" 2>/dev/null
      ) &
      local wpid=$!
      wait "$cpid"
      local rc=$?
      kill "$wpid" 2>/dev/null
      exit "$rc"
    ) &
    pids+=($!)
    pid_chunk+=("$name")
    printf "  ▸ [%3ds] start %s (slot %d/%d)\n" "$(( SECONDS - t_render ))" "$name" "${#pids[@]}" "$parallel"
  done
  # Drain remaining pids
  while (( ${#pids[@]} > 0 )); do
    reap
    (( ${#pids[@]} > 0 )) && sleep 0.5
  done
  echo "  ✓ Rendered in $(( SECONDS - t_render ))s ($skipped_n skipped, $timeout_n timed out)"
  local missing=0 fail_list=""
  for chunk in $chunks; do
    local p="${chunk%.html}.pdf"
    [[ ! -s "$p" ]] && { fail_list="$fail_list\n    ${chunk:t:r}"; (( missing++ )); }
  done
  if (( missing > 0 )); then
    echo "  ✗ $missing chunks failed to render:$fail_list"
    echo "  Logs kept in $workdir for inspection."
    return 1
  fi
  echo ""
  echo "[3/4] Merging $nchunks PDFs..."
  local t_merge=$SECONDS
  local merged="$workdir/merged.pdf"
  local merge_tool=""
  if command -v qpdf &>/dev/null; then
    merge_tool="qpdf"
    qpdf --empty --pages "$workdir"/chunk_*.pdf -- "$merged" 2>"$workdir/merge.log"
  elif command -v pdfunite &>/dev/null; then
    merge_tool="pdfunite"
    pdfunite "$workdir"/chunk_*.pdf "$merged" 2>"$workdir/merge.log"
  else
    merge_tool="gs (concat only)"
    gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dNOPAUSE -dQUIET -dBATCH \
       -sOutputFile="$merged" "$workdir"/chunk_*.pdf 2>"$workdir/merge.log"
  fi
  local merge_rc=$?
  if (( merge_rc != 0 )) || [[ ! -s "$merged" ]]; then
    echo "  ✗ Merge via $merge_tool failed — see $workdir/merge.log"
    return 1
  fi
  echo "  ✓ Merged via $merge_tool in $(( SECONDS - t_merge ))s: $(du -h "$merged" | cut -f1)"
  echo ""
  echo "[4/4] Finalizing..."
  mv "$merged" "$out"
#   rm -rf "$workdir"
  echo "  ✓ $out ($(du -h "$out" | cut -f1))"
  echo ""
  echo "Done in $(( SECONDS - t_split ))s total"
  echo "═══════════════════════════════════════════════════"
  open "$out"
}
pfunc () {
	local func_name="$1" 
	local raw_code
	raw_code=$(functions "${func_name}" 2>/dev/null) 
	if [[ -z "$raw_code" ]]
	then
		print -u2 -- "${yellow}pfunc: function '${func_name}' not found.${reset}"
		return 1
	fi
	local line trimmed
	local -a formatted_lines=() 
	while IFS= read -r line
	do
		line="${line//$'\t'/  }" 
		line="${line// \(\) \{/(){}" 
		trimmed="${line##[[:space:]]#}" 
		if [[ "$line" == *'(){'* ]]
		then
			formatted_lines+=("${bold}${blue}${line}${reset}") 
		elif [[ "$line" =~ ^\} ]] || [[ "$line" =~ ^[[:space:]]+\} ]]
		then
			formatted_lines+=("${blue}${line}${reset}") 
		else
			formatted_lines+=("${bold_off}${grey}${line}${reset}") 
		fi
	done <<< "$raw_code"
	print -r -- "${(F)formatted_lines}"
}
pname(){                                          
  for f in *${1}*(N); do 
    echo "" && printf "${bold}${c314}  \$f: ${bold_off}${c534}${f}${c0}" ; 
  done
  echo ""
}
print_name(){
  pname
}
qte(){
  osascript -e "tell application \"TextEdit\" to activate"
  osascript -e "tell application \"TextEdit\" to quit"
}
qsl(){ slq ; }
qslt(){ slqt ; }
rc(){
  local raw parts names exts patterns=() results=()
  echo -n "What would you like to find?
  ${c12}Enter: \"filename\" ${c22}       = anything with filename.docx, filename.pdf, etc.
  ${c12}Enter: *.txt ${c22}            = all .txt files.
  ${c12}Enter: *.txt | *.pdf ${c22}    = all .txt and all .pdf files 
  ${c12}Enter: filename | .txt ${c22}  = both (A) files (with any ext) containing filename and (B) all .txt files.
  ${c12}Enter: filename & .txt ${c22}  = .txt files containing \"filename\"\n\n${c7}...\nListing Pattern: "
  read -r raw
  echo "${c22}"
  # split on " | " for OR logic
  IFS='|' read -rA parts <<< "$raw"
  for part in "${parts[@]}"; do
    part="${part// /}"  # trim spaces
    if [[ "$part" == *"&"* ]]; then
      # filename & .ext  →  *filename*.ext
      local a="${part%%&*}" b="${part##*&}"
      a="${a// /}" b="${b// /}"
      b="${b#.}"
      patterns+=( "*${a}*.${b}" )
    elif [[ "$part" == \*\.* ]]; then
      # *.ext  →  *.ext
      patterns+=( "$part" )
    else
      # plain name  →  *name*.*
      patterns+=( "*${part}*.*" )
    fi
  done
  for pat in "${patterns[@]}"; do
    while IFS= read -r line; do
      results+=("$line")
    done < <(find . -iname "$pat" 2>/dev/null)
  done
  if [[ ${#results[@]} -eq 0 ]]; then
    echo "no results found."
  else
    local sorted=("${(@on)results}")
    for r in "${sorted[@]}"; do
      echo "$r"
    done
  fi
  echo "${c12}Done.${c0}"
}
rcf(){
  emulate -L zsh
  setopt local_options extended_glob no_sh_wordsplit
  local target_dir="${1:-.}"
  shift || true
  local -a callback=()
  local -a skip_dirs=()
  if (( $# )); then
    callback=( "$1" )
    shift
    skip_dirs=( "$@" )
  fi
  if [[ "$target_dir" == "h" || "$target_dir" == "help" || "$target_dir" == "-h" || "$target_dir" == "--help" || "$target_dir" == "-help" ]]; then
    cat <<EOF
rcf
Depth-first recursive directory walker with a collapsed "focus tree".
Usage:
  rcf
  rcf /path/to/parent
  rcf /path/to/parent FUNC
  rcf /path/to/parent FUNC skip1 skip2 ...
Rules:
  • current = parent         -> parent + all children
  • current = child          -> parent siblings abbreviated, current child expanded
  • current = grandchild     -> ancestor siblings abbreviated, current grandchild expanded
  • current = deeper node    -> same pattern recursively
  • the active relative path is highlighted inside the tree
  • symlink dirs are shown but never entered
  • skip args are paths (absolute, or relative to the target dir);
    matched dirs are still walked and printed, but FUNC is not run in them
EOF
    return 0
  fi
  [[ -d "$target_dir" ]] || {
    echo "${c2}❌ Not a directory: ${target_dir}${c0}" >&2
    return 1
  }
  local root
  root="$(cd "$target_dir" && pwd -P)" || return 1
  local -a _skip_abs=()
  local s _s_abs
  for s in "${skip_dirs[@]}"; do
    [[ -z "$s" ]] && continue
    if [[ "$s" = /* ]]; then
      _s_abs="${s%/}"
    else
      _s_abs="${root%/}/${s%/}"
    fi
    if [[ -d "$_s_abs" ]]; then
      _s_abs="$(cd "$_s_abs" && pwd -P)"
    fi
    _skip_abs+=( "$_s_abs" )
  done
  local _skip_children="${skip_children:-false}"
  _rcf_is_skipped(){
    local here_abs="$1" sk
    for sk in "${_skip_abs[@]}"; do
      if [[ "$_skip_children" == "true" ]]; then
        [[ "$here_abs" == "$sk" || "$here_abs" == "$sk"/* ]] && return 0
      else
        [[ "$here_abs" == "$sk" ]] && return 0
      fi
    done
    return 1
  }
  _rcf_relpath(){
    python3 - "$root" "$1" <<'PYEOF'
import os, sys
root = os.path.abspath(sys.argv[1])
path = os.path.abspath(sys.argv[2])
rel = os.path.relpath(path, root)
print("." if rel == "." else rel)
PYEOF
  }
  _rcf_show_plain_tree(){
    local root_dir="$1"
    if command -v tree >/dev/null 2>&1; then
      tree -a -n -d --dirsfirst "$root_dir"
    else
      python3 - "$root_dir" <<'PYEOF'
import os, sys
root = os.path.abspath(sys.argv[1])
def entries(path):
    try:
        names = sorted(os.listdir(path), key=lambda s: s.lower())
    except Exception:
        return []
    out = []
    for n in names:
        p = os.path.join(path, n)
        if os.path.isdir(p):
            out.append(p)
    return out
def label(path):
    text = "." if os.path.abspath(path) == root else (os.path.basename(path) or path)
    if os.path.islink(path):
        try:
            text = f"{text} -> {os.readlink(path)}"
        except OSError:
            pass
    return text
def walk(path, prefix=""):
    kids = entries(path)
    for i, child in enumerate(kids):
        last = i == len(kids) - 1
        print(prefix + ("└── " if last else "├── ") + label(child))
        if os.path.isdir(child) and not os.path.islink(child):
            walk(child, prefix + ("    " if last else "│   "))
print(".")
walk(root)
PYEOF
    fi
  }
  _rcf_show_focus_tree(){
    local root_dir="$1"
    local current_dir="$2"
    echo "${c0}\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    python3 - "$root_dir" "$current_dir" "${c7}" "${c12}" "${c21}" "${c0}" <<'PYEOF'
import os, sys
root = os.path.abspath(sys.argv[1])
current = os.path.abspath(sys.argv[2])
PATH_CLR = sys.argv[3]
CUR_CLR = sys.argv[4]
DIM = sys.argv[5]
RST = sys.argv[6]
ELLIPSIS = "..."
def children(path):
    try:
        names = sorted(os.listdir(path), key=lambda s: s.lower())
    except Exception:
        return []
    out = []
    for n in names:
        p = os.path.join(path, n)
        if os.path.isdir(p):
            out.append(p)
    return out
def rel_parts(path):
    rel = os.path.relpath(path, root)
    return [] if rel == "." else rel.split(os.sep)
def is_ancestor_or_self(a, b):
    a = os.path.abspath(a)
    b = os.path.abspath(b)
    try:
        return os.path.commonpath([a, b]) == a
    except ValueError:
        return False
def next_branch_child(node):
    if not is_ancestor_or_self(node, current):
        return None
    if os.path.abspath(node) == os.path.abspath(current):
        return None
    node_parts = rel_parts(node)
    cur_parts = rel_parts(current)
    if len(cur_parts) <= len(node_parts):
        return None
    return os.path.join(node, cur_parts[len(node_parts)])
def is_on_active_path(path):
    return is_ancestor_or_self(path, current)
def text_for(path):
    text = "." if os.path.abspath(path) == root else (os.path.basename(path) or path)
    if os.path.islink(path):
        try:
            text = f"{text} -> {os.readlink(path)}"
        except OSError:
            pass
    return text
def colorize(path):
    text = text_for(path)
    abspath = os.path.abspath(path)
    if abspath == os.path.abspath(current):
        return f"{CUR_CLR}{text}{RST}"
    if is_on_active_path(abspath):
        return f"{PATH_CLR}{text}{RST}"
    return f"{DIM}{text}{RST}"
def abbreviated(items, focus):
    if len(items) <= 3:
        return items[:]
    idx = {os.path.abspath(p): i for i, p in enumerate(items)}
    fi = idx.get(os.path.abspath(focus))
    if fi is None:
        return items[:]
    keep = sorted(set([0, fi, len(items) - 1]))
    out = []
    prev = None
    for k in keep:
        if prev is not None and k - prev > 1:
            out.append(None)
        out.append(items[k])
        prev = k
    return out
def shown_children(node):
    kids = children(node)
    if os.path.abspath(node) == os.path.abspath(current):
        return kids, False
    branch = next_branch_child(node)
    if branch is not None:
        return abbreviated(kids, branch), True
    return [], False
def walk(node, prefix="", is_last=True, is_root=True):
    if is_root:
        print(colorize(node))
    else:
        print(prefix + ("└── " if is_last else "├── ") + colorize(node))
    shown, recurse_into_branch = shown_children(node)
    if not shown:
        return
    child_prefix = "" if is_root else prefix + ("    " if is_last else "│   ")
    branch = next_branch_child(node)
    for i, item in enumerate(shown):
        last = i == len(shown) - 1
        connector = "└── " if last else "├── "
        if item is None:
            print(child_prefix + connector + f"{DIM}{ELLIPSIS}{RST}")
            continue
        if recurse_into_branch and branch is not None and os.path.abspath(item) == os.path.abspath(branch):
            walk(item, child_prefix, last, False)
        else:
            print(child_prefix + connector + colorize(item))
walk(root)
PYEOF
  }
  _rcf_run_callback(){
    local here="$1"
    (( ${#callback[@]} )) || return 0
    (
      cd "$here" || exit 1
      "${callback[@]}"
    )
  }
  # the main loop
  _rcf_walk(){
    local current="$1"
    local depth="$2"
    local rel abs_current
    rel="$(_rcf_relpath "$current")"
    abs_current="$(cd "$current" && pwd -P)"
    _rcf_show_focus_tree "$root" "$current"
    echo "${c0}Relative: ${c21}\$pwd/${rel}\n${c0}Absolute: ${c21}${abs_current}${c0}"
    if (( ${#callback[@]} )); then
      if _rcf_is_skipped "$abs_current"; then
        echo "${c21}↳ skipping callback in: ${rel}${c0}"
      else
        _rcf_run_callback "$current" || {
          echo "${c2}⚠ callback failed in: ${current}${c0}" >&2
        }
      fi
    fi
    local -a dirs=( "$current"/*(/N) )
    local d
    for d in "${dirs[@]}"; do
      [[ -L "$d" ]] && continue
      _rcf_walk "$d" $(( depth + 1 ))
    done
  }
  echo "${c7}Initial tree:${c0}"
  _rcf_show_plain_tree "$root"
  echo ""
  _rcf_walk "$root" 0
  echo ""
  echo "${c10}Done.${c0}"
}
ready_up(){
  # ready_up - prompt user before proceeding to next step
  # Usage: ready_up "downloading" my_next_function
  local verb="$1" next_fn="$2"
  read "ready?Are you ready to begin ${verb}? Enter Yy/Nn: "
  if [[ $ready == [Yy]* ]]; then echo "Okay, ${verb}, then." && $next_fn
  else echo "Okay, we will hold off then." && return 0; fi
}
resume(){ echo "not currently set up" ; }
ready_up(){
  # ready_up - prompt user before proceeding to next step
  # Usage: ready_up "downloading" my_next_function
  local verb="$1" next_fn="$2"
  read "ready?Are you ready to begin ${verb}? Enter Yy/Nn: "
  if [[ $ready == [Yy]* ]]; then echo "Okay, ${verb}, then." && $next_fn
  else echo "Okay, we will hold off then." && return 0; fi
}
rfl() {
  [[ -f $1 ]] || { print -u2 "rfl: no such file: $1"; return 1 }
  local t; t=$(mktemp) || return
  sed '1d' -- "$1" >| "$t" && cat -- "$t" >| "$1"
  rm -f -- "$t"
}
ri(){
  printf "${c113}" && read "ignore?ignore" && printf "${c0}"
}
right() {
    local text="$1"
    local num="${2:-1}"
    echo -n "${text: -num}"
}
RIGHT() { right "$@" }
rll() {
  [[ -f $1 ]] || { print -u2 "rll: no such file: $1"; return 1 }
  local t; t=$(mktemp) || return
  sed '$d' -- "$1" >| "$t" && cat -- "$t" >| "$1"
  rm -f -- "$t"
}
run(){
  return_dir="${PWD}"
  cs
  local in=$1
  shift
  chmod +x "$in"
  SCRIPT_PATH="$(realpath "$in")" "$in" "$@"
  echo "${c10}Done.${c0}"
}
search_for_string () {
	if (( $# < 1 ))
	then
		print -u2 "usage: search_for_string <string> [path]"
		return 1
	fi
	local string="$1" 
	local path="${2:-/}" 
	sudo grep -rlIF -- "$string" "$path" 2> /dev/null
}
sfs () {
	search_for_string
}
_sl_funcs_print_statement(){
  nl(){ printf "${reset}\n" ; } ; 
  frmt1(){ _printf blue bold ${1} && nl ; } 
  frmt2(){ _printf dgrey bold_off ${1} && nl ; } 
  frmt1 "\n              Sleeper functions              " && frmt1 "═════════════════════════════════════════════" 
  frmt2 "    sl  (){ sleep 0.2  ; }" && frmt2 "    slq (){ qte && sl ; }" && frmt2 "    qsl (){ qte && sl ; }" && frmt2 "    slqt(){ qte && sl && to \"\${1}\" ; }"
  frmt1 "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
}
sl(){ sleep 0.2 && _sl_funcs_print_statement ; }
slq(){ qte && sleep 0.2 && _sl_funcs_print_statement ; }
slqt() {
  local target="${1:-$f}" 
  if [[ -z "$target" ]]; then
    echo "Usage: slqt [target_file]"
    return 1
  fi
  qte && sleep 0.2 && to -- "$target"
  _sl_funcs_print_statement
}
ter(){
  qte
  sl
}
tnx(){
  local _scrpt="${two}/tnx_master.sh"
  case "$1" in
    ve)  cd "$five"/3_VE        || return; shift ;;
    pca) cd "$five"/5_PCa_x_ADT || return; shift ;;
  esac
  chmod +x "$_scrpt"
  tnx_set_vars
  "$_scrpt" "$@"
}
tnx_set_vars(){
  local d
  a="3_VE"; b="5_PCa_x_ADT"
  case "$PWD" in
    */${a}|*/${a}/*) d="${five}/${a}" ;;
    */${b}|*/${b}/*) d="${five}/${b}" ;;
    *) return 0 ;;
  esac
  export tnx_src="${d}/query_dumps/_ALL_rows.txt"
  export tnx_copy="${tnx_src:r}_copy.txt"
}
to(){
  emulate -L zsh
  setopt local_options
  (( $# )) || { print -u2 "to: need at least one filename"; return 1 }
  local txt_app="${TO_TXT_APP:-TextEdit}"
  local def_app="${TO_APP:-BBEdit}"
  local f ext
  local -a txt=() other=()
  for f in "$@"; do
    [[ -d "${f:h}" ]] || mkdir -p "${f:h}" || return 1
    touch -- "$f" || return 1
    ext="${f:e}"; ext="${ext:l}"
    if [[ "$ext" == "txt" ]]; then
      txt+=( "$f" )
    else
      other+=( "$f" )
      if [[ -e "$f" ]] && (( $(wc -l < "$f") <= 1 )); then
        if [[ "$ext" == "py"  ]]; then printf '#!/usr/bin/env python3\n' >> "$f"; fi
        if [[ "$ext" == "zsh" ]]; then printf '#!/usr/bin/env zsh\n'     >> "$f"; fi
        if [[ "$ext" == "sh"  ]]; then printf '#!/usr/bin/env bash\n'    >> "$f"; fi
      fi
    fi
  done
  (( ${#txt[@]}   )) && open "${txt[@]}"   -a "$txt_app"
  (( ${#other[@]} )) && open "${other[@]}" -a "$def_app"
  return 0
}
tnx_names(){ "$two/tnxnames" "$@"; }
union(){
  local repo=~/zsh-repo out=${1:-$PWD/union.txt} f body
  local bar=${(l:65::═:)}
  git -C $repo pull -q --ff-only 2>/dev/null || print -u2 "union: pull failed — using local copy"
  local -a files=( ${(f)"$(git -C $repo ls-files)"} )
  files=( ${files:#union.txt} )
  {
    for f in $files; do
      body=$(<"$repo/$f")
      print -r -- $bar
      print -r -- "$f:"
      print -r -- $bar
      print -r -- "$body"
      print; print
    done
  } > $out
  print -P -- "%F{75}union:%f ${#files} files → %F{222}$out%f"
}
stash_and_print(){
  echo "${c12}Usage: ${c21}stash_and_print '<a href' 'Date:' \"\$f\""
  echo "${c0}Example:${c21}
<a href=\"link\">                   Title: title
Title: title            →         Date: date
Date: date                        <a href=\"link\">
<a href=\"link2\">                  Title: title2
Title: title2           →         Date: date2 
Date: date2                       <a href=\"link2\">"
  perl -i -sne 'if (/^\Q$a\E/) { $stash=$_; next } print; if (/^\Q$b\E/ && $stash) { print $stash; $stash="" }' -- -a="$1" -b="$2" "$3"
}
local_unblend_dir(){
  local extension=('hs' 'jl' 'java' 'pl' 'sql' 'ttx');
  for ext in $extension[@]; do for f in *."${ext}"(N); do unblend $f && echo "${c15}  Unblending ${c21}$f in $PWD"; done; done
}
uw(){
  cd $four && run $two/uw_three.sh
}
walk(){
  local func=$1
  $func
  for d in ./*(/N); do
    pushd "$d" >/dev/null && walk "$func" && popd >/dev/null
  done
}
walker(){
  local func=$1
  $func
  for d in ./*(/N); do
    pushd "$d" >/dev/null && walk "$func" && popd >/dev/null
  done
}
zr(){
  cd ${HOME}/Zsh-repo
}

# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃  Media Fcns                                                      ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
_anim_snap(){
  comment(){
    :
    # _anim_snap <fps> <granularity-ms>  -> fps as an exact fraction
    #   Browsers store frame delays as whole milliseconds (webp) or whole
    #   centiseconds (gif), so 30fps becomes an alternating 33/34ms (or 3/4cs)
    #   stutter.  Snapping the rate so one frame is an exact number of those
    #   units makes every delay identical — the visible "laggy/jittery" fix.
    #   30fps -> 1000/33 (30.30) for webp, 100/3 (33.33) for gif.
  }
  emulate -L zsh
  local fps=$1 gran=$2 dec unit
  dec=$(awk -v f="$fps" 'BEGIN{split(f,a,"/"); d=(a[2]==""?1:a[2]); printf "%.6f", a[1]/d}')
  unit=$(awk -v f="$dec" -v g="$gran" 'BEGIN{u=int(1000/(f*g)+0.5); print (u<1?1:u)}')
  # gif: delays under 2cs are clamped to 10cs by most browsers
  (( gran == 10 )) && (( unit < 2 )) && unit=2
  print -r -- "$(( 1000 / gran ))/$unit"
}
_anim_src(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # _anim_src <dir|media> [fps]  — shared front-end for webp / avif / gif
    #   Sets _as_dir (frames dir), _as_fps, _as_clean (1 = we made the dir and
    #   it should be removed), _as_src (original file, empty for a dir arg).
    #   Media input is framified; an existing frames dir is reused, not deleted.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local d=${1%/} fps=$2
  [[ $d == -* ]] && d="./$d"
  typeset -g _as_dir="" _as_fps="" _as_clean=0 _as_src=""
  if [[ -f $d ]]; then
    _as_src=$d
    local sext=${(L)${d:e}}
    case $sext in
      (mp4|mov|m4v|webm|mkv|avi|gif|avif|webp|apng|png|jpg|jpeg|pnj) ;;
      (*) print -u2 "!! not a frames dir or supported media: $d"; return 1 ;;
    esac
    if [[ -z $fps && $sext == webp ]]; then
      local -a wd
      wd=( ${(f)"$(webpinfo "$d" 2>/dev/null | sed -n 's/.*Duration: *\([0-9]*\).*/\1/p')"} )
      (( ${#wd} )) && [[ ${wd[1]} == <1-> ]] && fps=$(awk -v x=${wd[1]} 'BEGIN{printf "%.6f",1000/x}')
    fi
    if [[ -z $fps ]]; then
      local probed
      probed=$(_vfps "$d") && fps=$probed
    fi
    local base=${d:r}
    local -a existing
    existing=( $base/frame_<->.*(N) )
    if (( ${#existing} )); then
      print ":: reusing ${#existing} frame(s) already in $base"
    else
      framify "$d" || return 1
      _as_clean=1
    fi
    d=$base
  fi
  [[ -d $d ]] || { print -u2 "!! not a directory: $d"; return 1 }
  _as_dir=$d
  _as_fps=${fps:-30}
  [[ $_as_fps =~ '^[0-9]+(\.[0-9]+)?(/[0-9]+)?$' ]] || {
    print -u2 "!! bad fps: '$_as_fps'"; return 1 }
  return 0
}
_anim_resolve(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # _anim_resolve <token>  -> sets _ar_dir (frames dir) and _ar_src (source file,
    # empty when the token was already a dir).  rc 1 if nothing usable.
    #   shot/       -> _ar_dir=shot      _ar_src=""          (dir wins, always)
    #   shot.mp4    -> _ar_dir=shot      _ar_src=shot.mp4
    #   shot        -> first hit across ANIM_EXTS: shot.mp4, shot.mov, ...
    #   nothing     -> prompts (up to 3 tries) when interactive, else fails
    # ANIM_EXTS overrides the search order.  Hand the result to _anim_src.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  typeset -g _ar_dir="" _ar_src=""
  local -a exts=( mp4 mov m4v webm mkv avi gif avif webp apng png jpg jpeg pnj )
  [[ -n $ANIM_EXTS ]] && exts=( ${=ANIM_EXTS} )
  local t=$1 tries=0 e c
  local q=$'\x27\x22'                    # ' and " as hex so folding survives
  if [[ -z $t ]]; then
    read "t?frames dir or media (blank = current dir): "
    [[ -z $t ]] && t=.
  fi
  while (( tries++ < 3 )); do
    t=${${t#[$q]}%[$q]}                  # drag-and-drop / paste quoting
    t=${t## }; t=${t%% }
    t=${~t}                              # ~ expansion
    t=${t%/}
    [[ $t == -* ]] && t="./$t"
    # a) a frames dir as given — takes priority over any same-named media file
    [[ -d $t ]] && { _ar_dir=$t; return 0 }
    # b) a media file as given
    if [[ -f $t ]]; then
      _ar_src=$t; _ar_dir=${t:r}
      [[ -d $_ar_dir ]] && print -- ":: frames dir $_ar_dir already exists — will reuse"
      return 0
    fi
    # c) name.ext given, file gone, but the frames dir survived
    [[ -d ${t:r} ]] && {
      print -- ":: no $t — falling back to frames dir ${t:r}"
      _ar_dir=${t:r}; return 0 }
    # d) bare name -> first ANIM_EXTS hit
    for e in $exts; do
      for c in "$t.$e" "$t.${e:u}"; do
        [[ -f $c ]] && { print -- ":: $t -> $c"; _ar_src=$c; _ar_dir=$t; return 0 }
      done
    done
    print -u2 -- "!! no dir '$t', and no $t.{${(j:,:)exts}}"
    [[ -t 0 ]] || return 1
    read "t?path to the source file (blank = give up): " || return 1
    [[ -z $t ]] && return 1
  done
  print -u2 -- "!! _anim_resolve: giving up after $(( tries - 1 )) tries"
  return 1
}
avif(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # avif [dir|media] [fps]  -> <name>.avif
    #   Same front-end as webp.  AV1 has real inter-frame prediction, so this is
    #   typically 4x smaller than the equivalent webp (11KB vs 51KB on a 90
    #   frame test) and plays back smoothly because the decoder is the same one
    #   Chrome uses for AV1 video.  No ms-rounding, so no snap is needed.
    #   AVIF_CRF=32 (lower = better)  AVIF_PRESET=6 (svt: 0 slow .. 13 fast)
    #   AVIF_GOP=120  AVIF_KEEP_FRAMES=1
    #   NOTE: Safari plays animated AVIF only from 16.4; webp is safer there.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  _anim_resolve "$1" || return 1
  _anim_src "${_ar_src:-$_ar_dir}" "$2" || return 1
  local dir=$_as_dir fps=$_as_fps clean=$_as_clean src=$_as_src
  _frame_scan "$dir" || { (( clean )) && rm -rf "$dir"; return 1 }
  (( _fs_contig )) || {
    print -u2 "!! frame numbering has gaps — ffmpeg stops at the first hole"
    (( clean )) && rm -rf "$dir"; return 1 }
  local iw ih
  IFS=, read -r iw ih <<< "$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
        -of csv=p=0 "$(printf "%s/frame_%0${_fs_pad}d.%s" "$dir" $_fs_first "$_fs_ext")")"
  local enc=libaom-av1
  local -a eopts
  if ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libsvtav1; then
    enc=libsvtav1; eopts=( -preset ${AVIF_PRESET:-6} )
  else
    eopts=( -cpu-used ${AVIF_CPU_USED:-6} -row-mt 1 )
  fi
  local out="${dir}.avif"
  [[ $dir == "." ]] && out="${PWD:t}.avif"
  [[ -n $src && $out -ef $src ]] && out="${dir}_new.avif"
  print ":: $dir: $_fs_count frames ${iw}x${ih} @ ${fps}fps -> $out ($enc)"
  ffmpeg -v warning -stats -y -framerate "$fps" -start_number $_fs_first \
    -i "$dir/frame_%0${_fs_pad}d.$_fs_ext" \
    -c:v $enc -crf ${AVIF_CRF:-20} $eopts -g ${AVIF_GOP:-120} \
    -pix_fmt yuv420p -an "$out"
  local rc=$?
  (( clean && ! ${AVIF_KEEP_FRAMES:-0} )) && rm -rf "$dir"
  (( rc == 0 )) || return $rc
  print ":: done: $out ($(du -h -- "$out" | cut -f1))"
}
avif_all(){
  # avif_all [ext ...]  — one .avif per media file in $PWD; skips ones already built
  emulate -L zsh
  setopt local_options null_glob
  local -a exts=( mp4 mov m4v webm mkv avi gif webp )
  (( $# )) && exts=( "$@" )
  local e f n=0
  for e in $exts; do
    for f in *.$e(N.); do
      local o=${f:r}.avif
      if [[ -f $o ]] && (( ! ${AVIF_ALL_FORCE:-0} )); then
        [[ $f -nt $o ]] || { print -- ":: skip ${f:t} ($o up to date)"; continue }
        print -- ":: ${f:t} is newer than $o — rebuilding"
      fi
      avif "$f" && (( n++ )) || print -u2 -- "!! failed: $f"
    done
  done
  print -- ":: $n file(s) converted"
}
avifle(){ aviffle "$@" ; }
_aviffle(){
  comment(){
    :
    # usage: _aviffle "$@"

    # ---------------------------------------------------------------------------
    # avifle — drain a frames dir into size-targeted animated AVIF batches
    #          (the GIF sibling of this is giffle.zsh; same machinery, and the
    #           two keep SEPARATE history logs because a k learned from a
    #           palette codec means nothing to an AV1 encoder)
    #   _avifle [verb] [dir ...]
    #   verbs (first arg, optional):
    #     avifle | batch     batch the frames dir(s) into avifs
    #     unavifle | undo    move every batch dir's frames back into <dir>
    #     predict | dry      print the plan, move nothing, encode nothing
    #     stats              what the history log has learned
    #     collect | avifs     file finished avifs into <dir>/Avifs/
    #     menu               pick an action interactively
    #     help
    #   no verb, no dirs  -> the menu
    #   no verb, dirs     -> asks ONCE which action, then applies it to all
    #   verb, no dirs     -> prompts for one dir
    #   verb, many dirs   -> runs on each in turn:   _avifle avifle *(/)
    #   Skipping the menu is just giving it a verb:
    #     _avifle avifle shot1
    #     _avifle avifle *(/)
    #   or source the file once (source ./avifle.zsh help) and call avifle /
    #   unavifle / _ab stats directly — one dir each.
    # FOUR PARTS
    #   _ab          shared utilities, dispatched on a leading op word
    #   avifle       one dir -> avifs        (probe, predict, batch, encode, log)
    #   unavifle     one dir -> undone      (-c files the avifs instead)
    #   avifle_menu  verbs, the action picker, and the multi-dir sweep
    #   Helpers used by only one of those live INSIDE it, nested + main_exec.
    #   Note zsh makes nested definitions global once the outer function runs,
    #   so _a_encode and friends will exist in your shell afterwards — the _a_
    #   prefix is there to keep that from colliding with anything.
    # HOW A BATCH WORKS
    #   1. predict how many frames make a ~AB_TARGET_MB avif, from a coefficient
    #      learned off the history log (this dir first, then global, then a guess)
    #   2. MOVE that many frames out of <dir> into <dir>/<base>_N/, original
    #      names kept; a hidden .seq/ of relative symlinks gives ffmpeg the
    #      contiguous frame_%06d run it needs
    #   3. encode, measure, move frames in or out until the avif lands in
    #      [AB_MIN_MB, AB_MAX_MB] as close under target as it can
    #   4. write <dir>/<base>_N.avif, log the result, loop
    #   5. stop when <dir> has no loose frames left
    # ONE HONEST CAVEAT
    #   The predictor assumes bytes ~= frames * k * megapixels. That is close to
    #   exact for GIF, where every frame is independently palette-coded. AV1 has
    #   inter-frame prediction, so a longer batch amortises its keyframes and the
    #   cost per frame FALLS as the batch grows — the linear model therefore
    #   under-predicts how many frames fit, usually by a little, occasionally by
    #   a lot on very static footage. The convergence loop absorbs it (that is
    #   what the extra attempts are for) and k self-corrects once batches of a
    #   similar length are in the log. Keep AB_GOP fixed and the drift stays small.
    #   The frames MOVE, so the loop condition is just "any frames left in the
    #   parent" — it cannot drift out of sync with the disk, and an interrupted
    #   run resumes exactly where it stopped. unavifle puts it all back.
    # LOGS
    #   forever :  $AB_LOG_DIR/history.tsv   (one row per finished batch)
    #   per run :  $AB_LOG_DIR/runs/<stamp>_<base>.log
    # OTHER TUNABLES (the size knobs are the typeset block below)
    #   AB_CPU_USED=6    libaom speed when libsvtav1 is unavailable
    #   AB_PIXFMT=yuv420p
    #   AB_MAX_ATTEMPTS=5   AB_OUT_DIR=path   AB_AVIF_DIR=path
    #   AB_K_DEFAULT=15000     bytes per frame per megapixel, cold-start guess
    #                          (AV1 runs far lighter than a GIF palette, so this
    #                           is nowhere near the GIF number)
    #   AB_HISTORY_WINDOW=40   how many past rows feed the median
    #   AB_DRYRUN=1            predict only
    #   AB_UNDO_AVIFS=delete|keep   answer unavifle's prompt without asking
    #   There is no copy mode: the batch dir holds the ONLY copy of its frames.
    #   To keep the originals, cp -R the dir before running.
    # ---------------------------------------------------------------------------
  }
  # ── the knobs ──────────────────────────────────────────────────────────────
  # Edit these, or override per run:  AB_TARGET_MB=12 _avifle avifle <dir>
  typeset -g AB_TARGET_MB=${AB_TARGET_MB:-15}   # aim for this
  typeset -g AB_MAX_MB=${AB_MAX_MB:-20}      # never accept above this
  typeset -g AB_MIN_MB=${AB_MIN_MB:-7}      # under this is only kept as a tail
  typeset -g AB_CRF=${AB_CRF:-30}         # AV1 quality; lower = better + bigger
  typeset -g AB_PRESET=${AB_PRESET:-6}      # libsvtav1 0 slow .. 13 fast
  typeset -g AB_GOP=${AB_GOP:-120}         # keyframe interval, kept FIXED so k
  typeset -g AB_FPS=${AB_FPS:-auto} # stays comparable between batches
  # 30 | 15 | 10 | auto  (auto = probe a sibling video, else 30). Rate changes
  #  DURATION, not size: same frames, same bytes — decimate the dir if you want fewer.                                  
  # ───────────────────────────────────────────────────────────────────────────
  typeset -g AB_LOG_DIR=${AB_LOG_DIR:-$HOME/.avif_batcher}
  typeset -g AB_HISTORY=${AB_HISTORY:-$AB_LOG_DIR/history.tsv}
  typeset -g AB_HDR=$'ts\tdir\tbatch\twidth\theight\tmpx\text\tfps\tenc\tpreset\tcrf\tframes\tbytes\tbpf\tk\tattempts\tstatus'
  _ab(){
    comment(){
      :
      # _ab <op> [args] — the things more than one of the three needs.
      #   say <text>         echo, and append to the run log if one is open
      #   mb <bytes>         bytes -> "12.34"
      #   bytes <file>       size in bytes
      #   dir <path>         normalise + validate a dir argument (no prompting:
      #                      a prompt inside $( ) comes back as the answer)
      #   ask [path]         prompt when empty, then dir
      #   base <dir>         the dir's own name, "." resolved
      #   isbatch <dir>      true if this is a finished <name>_<N>/ batch dir
      #   dims <image>       WxH
      #   fps <rate>         snap to a whole-centisecond delay
      #   nframes <t> <k> <mpx>   how many frames fit the target
      #   loginit            create the log dir + header
      #   log <13 fields>    append a history row, set _ab_last_k
      #   k <dir> <colors> <lossy>   prints "<k> <where it came from>"
      #   stats [dir]        print what the log has learned
    }
    emulate -L zsh
    setopt local_options null_glob
    local op=${1:-}
    (( $# )) && shift
    case $op in
      say)
        print -r -- "$@"
        [[ -n ${_ab_runlog:-} ]] && print -r -- "$@" >> "$_ab_runlog"
        return 0 ;;
      mb)
        printf '%.2f' $(( $1 / 1048576.0 ))
        return 0 ;;
      bytes)
        zmodload -F zsh/stat b:zstat 2>/dev/null
        local -a s
        zstat -A s +size "$1" 2>/dev/null || { print -r -- 0; return 1 }
        print -r -- "${s[1]}"
        return 0 ;;
      dir)
        local d=$1 q=$'\x27\x22'
        d=${${d#[$q]}%[$q]}
        d=${d## }; d=${d%% }
        d=${~d}
        [[ $d == -* ]] && d="./$d"
        d=${d%/}
        [[ -d $d ]] || { print -u2 -- "!! not a directory: $d"; return 1 }
        print -r -- "$d"
        return 0 ;;
      ask)
        local d=$1
        if [[ -z $d ]]; then
          read "d?frames dir (blank = current dir): " || return 1
          [[ -z $d ]] && d=.
        fi
        _ab dir "$d"
        return $? ;;
      base)
        [[ $1 == "." ]] && { print -r -- ${PWD:t}; return 0 }
        print -r -- ${1:t}
        return 0 ;;
      isbatch)
        comment(){
          :
          # `avifle *(/)` globs the batch dirs too, and they are full of
          # frame_*.jpg — without this a second sweep re-batches shot_1/ into
          # shot_1_1/ and buries the frames one level deeper.
        }
        local d=${1%/}
        [[ ${d:t} == *_<-> && -f "${d:h}/${d:t}.avif" ]]
        return $? ;;
      dims)
        local f=$1 out w h
        if (( $+commands[ffprobe] )); then
          out=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
                  -of csv=p=0:s=x -i "$f" 2>/dev/null)
          out=${out%%$'\n'*}; out=${out%%,*}
          [[ $out == <->x<-> && $out != 0x0 ]] && { print -r -- "$out"; return 0 }
        fi
        if (( $+commands[sips] )); then
          out=$(sips -g pixelWidth -g pixelHeight "$f" 2>/dev/null)
          w=${${(M)${(f)out}:#*pixelWidth:*}##*: }
          h=${${(M)${(f)out}:#*pixelHeight:*}##*: }
          [[ $w == <-> && $h == <-> ]] && { print -r -- "${w}x${h}"; return 0 }
        fi
        return 1 ;;
      fps)
        comment(){
          :
          # No snapping here, unlike the GIF side. GIF stores a per-frame delay
          # in whole centiseconds, so 30fps becomes an alternating 3cs/4cs
          # stutter unless the rate is snapped. AVIF is ISOBMFF: timing is a
          # timescale plus per-sample durations, so 30000/1001 is expressible
          # exactly and there is nothing to round. Just validate and pass through.
        }
        local f=$1
        [[ $f == <->(|/<->) || $f == <->.<-> ]] || {
          print -u2 -- "!! bad frame rate: $f"; return 1 }
        print -r -- "$f"
        return 0 ;;
      nframes)
        comment(){
          :
          # bytes ~= frames * k * megapixels, so frames = target / (k * mpx).
        }
        awk -v t="$1" -v k="$2" -v m="$3" 'BEGIN{
              d = k * m; if (d <= 0) { print 1; exit }
              n = int(t / d); print (n < 1 ? 1 : n) }'
        return 0 ;;
      loginit)
        mkdir -p "$AB_LOG_DIR/runs" || return 1
        [[ -s $AB_HISTORY ]] || print -r -- "$AB_HDR" > "$AB_HISTORY"
        return 0 ;;
      log)
        comment(){
          :
          # log <dir> <batch> <w> <h> <ext> <fps> <enc> <preset> <crf>
          #     <frames> <bytes> <attempts> <status>
          #   Derives bytes-per-frame and k (bytes per frame per megapixel). k is
          #   the only number the predictor reads back — it is what makes a
          #   1920x1080 dir and a 480x480 dir comparable.
        }
        local dir=$1 batch=$2 w=$3 h=$4 ext=$5 fps=$6 enc=$7 preset=$8 crf=$9
        local frames=${10} bytes=${11} attempts=${12} st=${13}
        local mpx bpf kk ts
        mpx=$(awk -v w=$w -v h=$h 'BEGIN{printf "%.6f", w*h/1000000.0}')
        bpf=$(awk -v b=$bytes -v n=$frames 'BEGIN{printf "%.1f", (n>0? b/n : 0)}')
        kk=$(awk -v b=$bpf -v m=$mpx 'BEGIN{printf "%.1f", (m>0? b/m : 0)}')
        ts=$(date +%Y-%m-%dT%H:%M:%S)
        comment(){
          :
          # printf, NOT print -r: -r is exactly the flag that stops \t being an
          # escape, so print -r wrote the rows with literal backslash-t and
          # awk -F'\t' saw one field per line. Every lookup came back empty and
          # every run silently used the cold-start guess.
        }
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
          "$ts" "$dir" "$batch" "$w" "$h" "$mpx" "$ext" "$fps" "$enc" "$preset" \
          "$crf" "$frames" "$bytes" "$bpf" "$kk" "$attempts" "$st" >> "$AB_HISTORY"
        typeset -g _ab_last_k=$kk
        return 0 ;;
      med)
        comment(){
          :
          # med <n> [n ...] -> the median. Used for the in-run estimate, where
          # every encode attempt is an observation worth keeping.
        }
        local -a v
        v=( ${(f)"$(print -l -- "$@" | sort -n)"} )
        (( ${#v} )) || return 1
        print -r -- "${v[$(( (${#v} + 1) / 2 ))]}"
        return 0 ;;
      k)
        comment(){
          :
          # Median k over the most recent AB_HISTORY_WINDOW rows with the SAME
          # encoder settings, narrowest evidence first:
          #   this dir  -> same source material, by far the best predictor
          #   same WxH  -> k is per-megapixel, but content at one size still
          #                behaves more like itself than like anything else
          #   global    -> anything with these encoder settings
          #   default   -> the cold-start guess
          # Median, not mean, so one pathological batch can't drag the estimate.
          # Prints "<k> <source>" on one line: a global set here would be lost,
          # since callers read this through $( ) and that is a subshell.
        }
        local dirkey=$1 enc=$2 crf=$3 w=${4:-} h=${5:-} sc kk="" src=""
        for sc in dir dims global; do
          local -a ks
          ks=( ${(f)"$(awk -F'\t' -v dk="$dirkey" -v c="$enc" -v l="$crf" \
                            -v sc="$sc" -v w="$w" -v h="$h" '
                NR == 1                  { next }
                $17 != "ok"              { next }
                $9  != c                 { next }
                $11 != l                 { next }
                sc == "dir"  && $2 != dk { next }
                sc == "dims" && (w == "" || $4 != w || $5 != h) { next }
                $15 + 0 <= 0             { next }
                                         { print $15 }
              ' "$AB_HISTORY" 2>/dev/null | tail -n ${AB_HISTORY_WINDOW:-40} | sort -n)"} )
          if (( ${#ks} )); then
            kk=${ks[$(( (${#ks} + 1) / 2 ))]}
            case $sc in
              dir)    src="this dir, ${#ks} row(s)" ;;
              dims)   src="${w}x${h} elsewhere, ${#ks} row(s)" ;;
              global) src="global history, ${#ks} row(s)" ;;
            esac
            break
          fi
        done
        [[ -z $kk ]] && { kk=${AB_K_DEFAULT:-15000}; src="built-in default" }
        print -r -- "$kk $src"
        return 0 ;;
      stats)
        [[ -r $AB_HISTORY ]] || { print -u2 -- "!! no history yet: $AB_HISTORY"; return 1 }
        local dirkey=""
        [[ -n $1 ]] && dirkey=${1:A}
        awk -F'\t' -v dk="$dirkey" '
          NR == 1 { printf "%-19s %-7s %6s %10s %9s %10s  %s\n",
                           "when","batch","frames","size(MB)","k","dims","dir"; next }
          dk != "" && $2 != dk { next }
          { printf "%-19s %-7s %6s %10.2f %9.0f %10s  %s\n",
                   $1, $3, $12, $13/1048576, $15, $4"x"$5, $2 }
        ' "$AB_HISTORY"
        local n kk
        n=$(awk -F'\t' -v dk="$dirkey" 'NR>1 && (dk=="" || $2==dk){c++} END{print c+0}' "$AB_HISTORY")
        print -r -- ""
        print -r -- ":: $n row(s)"
        kk=$(_ab k "${dirkey:-/nowhere}" "${AB_ENC:-libsvtav1}" "${AB_CRF:-30}")
        print -r -- ":: k in use: ${kk%% *} bytes/frame/MP  (from: ${kk#* })"
        return 0 ;;      *)
        print -u2 -- "_gb: unknown op: $op"
        return 2 ;;
    esac
  }
  avifle(){
    comment(){
      :
      # avifle [dir] [fps] — batch ONE dir. rc 3 means "nothing to do here",
      # which the sweep reports as a skip rather than a failure; rc 1 stays
      # reserved for something actually going wrong.
        # NOTE on variable names: zsh reserves `status` (it is an alias for $?),
      # so the per-batch outcome is `st`. Assigning to a read-only kills the
      # function mid-loop, which looks exactly like "it only did one batch".
    }
    emulate -L zsh
    setopt local_options null_glob
    _a_probe(){
      comment(){
        :
        # One representative frame, for the extension and the dimensions. Looks
        # in the parent first, then inside batch dirs — so a run interrupted
        # after everything had already moved out can still start up.
      }
      local d=${1%/}
      local -a f
      f=( $d/frame_<->.(png|jpeg|jpg|PNG|JPEG|JPG)(N.n) )
      (( ${#f} )) || f=( $d/*_<->/frame_<->.(png|jpeg|jpg|PNG|JPEG|JPG)(N.n) )
      (( ${#f} )) || { print -u2 -- "!! no frame_<num>.(png|jpeg) under $d"; return 1 }
      typeset -g _a_ext=${f[1]:e}
      typeset -g _a_frame=${f[1]}
      return 0
    }
    _a_next(){
      comment(){
        :
        # An unfinished batch (dir has frames, avif missing) wins — that is an
        # interrupted run, and its frames are already out of the parent, so
        # starting a fresh batch would strand them. Otherwise highest existing
        # <base>_<N> plus one, never restarting at 1 over finished work.
      }
      local d=$1 outdir=$2 base=$3 f n
      local -i i=1 j=0
      for f in $outdir/${base}_<->.avif(N) $d/${base}_<->(N/); do
        n=${${f:t:r}##${base}_}
        [[ $n == <-> ]] || continue
        (( n >= i )) && (( i = n + 1 ))
      done
      for (( j = 1; j < i; j++ )); do
        [[ -d $d/${base}_${j} && ! -f $outdir/${base}_${j}.avif ]] || continue
        local -a leftover
        leftover=( $d/${base}_${j}/frame_<->.*(N) )
        (( ${#leftover} )) && { print -r -- $j; return 0 }
      done
      print -r -- $i
      return 0
    }
    _a_resize(){
      comment(){
        :
        # _a_resize <parent> <bdir> <n> -> _a_have
        #   Makes <bdir> hold exactly n frames by MOVING them in from the parent
        #   or back out to it, then rebuilds <bdir>/.seq/frame_%06d.<ext> as
        #   relative symlinks for ffmpeg.
        #   Growing takes the lowest-numbered frames left in the parent;
        #   shrinking returns the highest-numbered ones in the batch. Both lists
        #   are numeric-sorted, so a batch is always a contiguous run and the
        #   parent always holds the tail.
        #   Original names are kept: the batch dir is the only copy, renumbering
        #   would destroy the record of which frames these were, and unavifle
        #   needs them to put everything back.
      }
      local d=$1 bdir=$2
      local -i n=$3 i=0 kk=0
      mkdir -p "$bdir/.seq" || return 1
      local -a have pool
      have=( $bdir/frame_<->.$_a_ext(N.n) )
      pool=( $d/frame_<->.$_a_ext(N.n) )
      if (( ${#have} < n )); then
        local -i need=$(( n - ${#have} ))
        (( need > ${#pool} )) && need=${#pool}
        for (( i = 1; i <= need; i++ )); do
          mv "${pool[i]}" "$bdir/" || return 1
        done
      elif (( ${#have} > n )); then
        for (( i = ${#have}; i > n; i-- )); do
          mv "${have[i]}" "$d/" || return 1
        done
      fi
      have=( $bdir/frame_<->.$_a_ext(N.n) )
      rm -f $bdir/.seq/frame_<->.*(N)
      for (( i = 1; i <= ${#have}; i++ )); do
        (( kk++ ))
        ln -sf "../${have[i]:t}" "$(printf "%s/frame_%06d.%s" "$bdir/.seq" $kk "$_a_ext")" || return 1
      done
      typeset -g _a_have=${#have}
      return 0
    }
    _a_encode(){
      comment(){
        :
        # AV1 in an ISOBMFF container. No palette pass and no gifsicle: AV1 has
        # real inter-frame prediction, which is the whole reason this format is
        # several times smaller than the equivalent GIF, and there is no
        # post-encode optimiser to run — the size you measure is the size you
        # ship, so the measurement calibrates k directly.
        # libsvtav1 when the build has it (much faster), libaom-av1 otherwise.
        # -g is pinned to AB_GOP: keyframe interval moves the byte count, so
        # letting it vary would make every logged k incomparable.
        # -nostdin so ffmpeg can't eat the terminal's stdin inside the loop.
      }
      local bdir=$1 out=$2 fps=$3 enc=$4 preset=$5 crf=$6
      local -a eopts
      if [[ $enc == libsvtav1 ]]; then
        eopts=( -preset $preset )
      else
        eopts=( -cpu-used ${AB_CPU_USED:-6} -row-mt 1 )
      fi
      ffmpeg -v error -nostdin -y -framerate "$fps" -start_number 1 \
        -i "$bdir/.seq/frame_%06d.$_a_ext" \
        -c:v $enc -crf $crf $eopts -g ${AB_GOP:-120} \
        -pix_fmt ${AB_PIXFMT:-yuv420p} -an "$out" || return 1
      [[ -s $out ]] || return 1
      return 0
    }
    main_exec(){
      local d fps=$2
      d=$(_ab ask "$1") || return 1
      (( $+commands[ffmpeg] )) || { print -u2 -- "!! ffmpeg not in PATH"; return 1 }
      if _ab isbatch "$d"; then
        print -u2 -- ":: $d is a finished batch dir — skipping"
        return 3
      fi
      _ab loginit || return 1
      _a_probe "$d" || return 3
      local base=$(_ab base "$d") dirkey=${d:A}
      local outdir=${AB_OUT_DIR:-$d}
      mkdir -p "$outdir" || return 1
      typeset -g _ab_runlog="$AB_LOG_DIR/runs/$(date +%Y%m%d-%H%M%S)_${base}.log"
      : > "$_ab_runlog"
      local dims iw ih mpx
      dims=$(_ab dims "$_a_frame") || {
        print -u2 -- "!! couldn't read dimensions from $_a_frame"; return 1 }
      iw=${dims%x*}; ih=${dims#*x}
      mpx=$(awk -v w=$iw -v h=$ih 'BEGIN{printf "%.6f", w*h/1000000.0}')
      comment(){
        :
        # Rate precedence: the second argument, then AB_FPS, then a sibling
        # video's native rate, then 30. AB_FPS=auto keeps the probe; any number
        # pins it and skips the probe entirely.
      }
      if [[ -z $fps ]]; then
        fps=${AB_FPS:-auto}
        if [[ $fps == auto ]]; then
          fps=""
          local sib
          for sib in $d.mp4 $d.mov $d.m4v $d.webm $d.avif $d.webp; do
            [[ -f $sib ]] || continue
            whence -w _vfps >/dev/null 2>&1 && fps=$(_vfps "$sib")
            [[ -n $fps ]] && break
          done
        fi
      fi
      [[ -z $fps ]] && fps=30
      fps=$(_ab fps "$fps")
      comment(){
        :
        # enc / preset / crf take the slots colors / dither / lossy held on the
        # GIF side, so the history columns and the k filter stay identical. The
        # two that actually move the byte count — encoder and crf — are the two
        # the lookup filters on.
      }
      local enc=libaom-av1 preset=${AB_PRESET:-6}
      ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libsvtav1 && enc=libsvtav1
      local -i crf=${AB_CRF:-30}
      local -i target=$(( AB_TARGET_MB * 1048576 ))
      local -i min_b=$(( AB_MIN_MB * 1048576 ))
      local -i max_b=$(( AB_MAX_MB * 1048576 ))
      local -i accept_lo=$(( target * 90 / 100 ))
      local -i max_attempts=${AB_MAX_ATTEMPTS:-5}
      local k k_src
      k=$(_ab k "$dirkey" "$enc" "$crf" "$iw" "$ih")
      k_src=${k#* }; k=${k%% *}
      local -i n_pred
      n_pred=$(_ab nframes "$target" "$k" "$mpx")
      local -a pool0 pend0
      pool0=( $d/frame_<->.$_a_ext(N.n) )
      pend0=( $d/${base}_<->/frame_<->.$_a_ext(N.n) )
      local -i total0=$(( ${#pool0} + ${#pend0} ))
      _ab say ":: $d"
      _ab say "   frames      : ${#pool0} loose${pend0:+ + ${#pend0} in an unfinished batch}  (.$_a_ext)"
      _ab say "   dimensions  : ${iw}x${ih}  (${mpx} MP)"
      _ab say "   rate        : $fps  (AB_FPS=${AB_FPS}, exact — no rounding needed)"
      _ab say "   encoder     : $enc crf=$crf preset=$preset gop=${AB_GOP:-120}"
      _ab say "   size window : $(_ab mb $min_b)-$(_ab mb $max_b) MB, target $(_ab mb $target) MB"
      _ab say "   k           : $k bytes/frame/MP  (from: $k_src)"
      _ab say "   prediction  : ~$n_pred frames per batch -> ~$(( total0 / (n_pred > 0 ? n_pred : 1) + 1 )) batch(es)"
      _ab say "   frames MOVE out of $d into each batch dir  (undo: unavifle $d)"
      _ab say "   run log     : $_ab_runlog"
      _ab say ""
      if (( ${AB_DRYRUN:-0} )); then
        _ab say ":: dry run — nothing moved, nothing encoded"
        return 0
      fi
      comment(){
        :
        # The disk is the loop condition: every finished batch physically moves
        # its frames out, so "are there frames left in the parent" is the same
        # question as "is there work left". Nothing to keep in sync.
      }
      local -i made=0 used=0
      local -a sum_lines _a_obs
      _a_obs=()
      while :; do
        local -i batch
        batch=$(_a_next "$d" "$outdir" "$base")
        local bdir="$d/${base}_${batch}"
        local -a pool have
        pool=( $d/frame_<->.$_a_ext(N.n) )
        have=( $bdir/frame_<->.$_a_ext(N.n) )
        local -i avail=$(( ${#pool} + ${#have} ))
        (( avail )) || break
        local -i n_cur=$n_pred
        (( n_cur > avail )) && n_cur=$avail
        (( n_cur < 1 )) && n_cur=1
        local try="$outdir/.${base}_${batch}.try.avif"
        local best="$outdir/.${base}_${batch}.best.avif"
        local final="$outdir/${base}_${batch}.avif"
        rm -f "$try" "$best"
        _ab say ":: batch $batch — $avail frame(s) available, starting at $n_cur"
        local -i attempt=0 bytes=0 best_n=0 best_bytes=0
        local -A tried
        tried=()
        while (( attempt < max_attempts )); do
          (( attempt++ ))
          tried[$n_cur]=1
          _a_resize "$d" "$bdir" $n_cur || return 1
          n_cur=$_a_have
          if ! _a_encode "$bdir" "$try" "$fps" "$enc" "$preset" "$crf"; then
            print -u2 -- "!! encode failed: $bdir  (frames are safe in that dir)"
            return 1
          fi
          bytes=$(_ab bytes "$try")
          comment(){
            :
            # Every attempt is a real measurement of (frames, bytes) at this
            # size — including the rejected ones. Logging only the accepted
            # batch threw away two to four observations per batch, which is
            # most of the evidence the run produces.
          }
          _a_obs+=( $(awk -v b=$bytes -v n=$n_cur -v m=$mpx 'BEGIN{
                        printf "%.1f", (n > 0 && m > 0 ? b/(n*m) : 0) }') )
          _ab say "   attempt $attempt: $n_cur frames -> $(_ab mb $bytes) MB"
          comment(){
            :
            # Best = the largest avif still under the ceiling. "As many frames as
            # possible" is the point, so a bigger legal file always wins.
          }
          if (( bytes <= max_b && bytes > best_bytes )); then
            best_bytes=$bytes; best_n=$n_cur
            mv -f "$try" "$best"
          else
            rm -f "$try"
          fi
          (( bytes >= accept_lo && bytes <= max_b )) && break
          (( bytes < accept_lo && n_cur >= avail )) && break
          if (( bytes > max_b && n_cur <= 1 )); then
            best_n=1
            _a_resize "$d" "$bdir" 1 || return 1
            _a_encode "$bdir" "$best" "$fps" "$enc" "$preset" "$crf" || return 1
            best_bytes=$(_ab bytes "$best")
            _ab say "   !! a single frame is already $(_ab mb $best_bytes) MB — ch_dims the source down"
            break
          fi
          local -i n_new
          n_new=$(awk -v n=$n_cur -v t=$target -v b=$bytes 'BEGIN{
                    v = int(n * t / b + 0.5); print (v < 1 ? 1 : v) }')
          (( n_new > avail )) && n_new=$avail
          (( n_new == n_cur )) && (( n_new = bytes < target ? n_cur + 1 : n_cur - 1 ))
          (( n_new < 1 )) && n_new=1
          (( n_new > avail )) && n_new=$avail
          if (( ${+tried[$n_new]} )); then
            _ab say "   converged (frame count $n_new already tried)"
            break
          fi
          n_cur=$n_new
        done
        if (( best_n == 0 )); then
          print -u2 -- "!! batch $batch produced nothing under $(_ab mb $max_b) MB"
          print -u2 -- "   its frames are in $bdir — unavifle $d puts them back"
          rm -f "$best" "$try"
          return 1
        fi
        _a_resize "$d" "$bdir" $best_n || return 1
        if (( _a_have != best_n )); then
          print -u2 -- "!! batch $batch holds $_a_have frame(s), expected $best_n — stopping"
          return 1
        fi
        mv -f "$best" "$final" || return 1
        rm -f "$try"
        rm -rf "$bdir/.seq"
        local st=ok
        (( best_bytes < min_b )) && st=under
        (( best_bytes > max_b )) && st=over
        _ab log "$dirkey" "$batch" "$iw" "$ih" "$_a_ext" "$fps" "$enc" \
                "$preset" "$crf" "$best_n" "$best_bytes" "$attempt" "$st"
        _ab say ":: batch $batch done: $best_n frames -> ${final:t}  $(_ab mb $best_bytes) MB  [$st, $attempt encode(s)]"
        sum_lines+=( "  ${base}_${batch}  $(printf '%5d' $best_n) frames  $(printf '%6s' $(_ab mb $best_bytes)) MB" )
        comment(){
          :
          # Re-estimate off the median of EVERY observation this run — attempts
          # included — rather than the single last batch. One odd batch (a hard
          # cut, a flash frame) shouldn't yank the next prediction around, and
          # the median of a dozen in-run observations beats the history median
          # because it is this exact material at this exact size.
        }
        if (( ${#_a_obs} )); then
          k=$(_ab med "${_a_obs[@]}")
          n_pred=$(_ab nframes "$target" "$k" "$mpx")
          (( n_pred < 1 )) && n_pred=1
          _ab say "   k -> $k bytes/frame/MP from ${#_a_obs} observation(s); next batch starts at $n_pred"
        fi
        (( made++ ))
        (( used += best_n ))
        local -a still
        still=( $d/frame_<->.$_a_ext(N) )
        _ab say "   $d has ${#still} loose frame(s) left"
        _ab say ""
      done
      _ab say ":: done — $made avif(s), $used frame(s) consumed"
      local l
      for l in "${sum_lines[@]}"; do _ab say "$l"; done
      local -a leftover
      leftover=( $d/frame_<->.*(N) )
      (( ${#leftover} )) && _ab say ":: $d still holds ${#leftover} frame(s) with a different extension than .$_a_ext"
      _ab say ":: k is now $k bytes/frame/MP for ${iw}x${ih} at these settings"
      _ab say ":: history: $AB_HISTORY"
      return 0
    }
    main_exec "$@"
  }
  unavifle(){
    comment(){
      :
      # unavifle [-c] [dir] — put an avifled dir back the way it was.
      #   Moves frame_<num>.* out of every <base>_<N>/ back into <dir>, drops the
      #   .seq symlink dirs, removes the batch dirs once empty, and offers to
      #   delete the avifs (AB_UNDO_AVIFS=delete|keep answers without asking — a
      #   sweep over thirty dirs should not stop to ask thirty times).
      #   Never overwrites: a frame whose name is already loose in the parent is
      #   left in the batch dir and reported. That makes the undo safe to run
      #   twice, and safe on a half-finished batch.
      #   A batch dir holding anything OTHER than frames is kept, not rmdir'd —
      #   whatever else you put in there is not ours to delete.
      #   History rows are left alone on purpose: they are real measurements, and
      #   discarding them would make the next run guess from scratch.
        #   -c / --collect files <dir>/*.avif into <dir>/Avifs/ instead. That is
      #   filing, not undoing: the batch dirs and their frames are untouched.
      #   Run it BEFORE unavifle and the undo won't find the avifs to offer
      #   deleting them.
      #   rc 3 = nothing to do.
    }
    emulate -L zsh
    setopt local_options null_glob
    local mode=undo
    [[ $1 == (-c|--collect|collect) ]] && { mode=collect; shift }
    local d
    d=$(_ab ask "$1") || return 1
    local base=$(_ab base "$d")
    local outdir=${AB_OUT_DIR:-$d}
    local f dst
    if [[ $mode == collect ]]; then
      local avifdir=${2:-${AB_AVIF_DIR:-$d/Avifs}}
      local -a avifs
      avifs=( $d/*.avif(N) )
      if (( ${#avifs} == 0 )); then
        print -u2 -- ":: no avifs in $d — nothing to collect"
        return 3
      fi
      mkdir -p "$avifdir" || return 1
      local -i n=0 skipped=0
      for f in $avifs; do
        if [[ -e $avifdir/${f:t} ]]; then
          print -u2 -- "!! ${f:t} already in ${avifdir:t}/ — skipped"
          (( skipped++ ))
          continue
        fi
        mv "$f" "$avifdir/" || return 1
        (( n++ ))
      done
      print -r -- ":: moved $n avif(s) -> $avifdir"
      (( skipped )) && print -r -- ":: $skipped skipped"
      return 0
    fi
    local -a bdirs
    bdirs=( $d/${base}_<->(N/) )
    if (( ${#bdirs} == 0 )); then
      print -u2 -- ":: no ${base}_<N>/ batch dirs in $d — nothing to undo"
      return 3
    fi
    local -i moved=0 clash=0 gone=0 kept=0
    local bd
    for bd in $bdirs; do
      rm -rf "$bd/.seq"
      local -a fr
      fr=( $bd/frame_<->.*(N) )
      for f in $fr; do
        dst="$d/${f:t}"
        if [[ -e $dst ]]; then
          print -u2 -- "!! ${f:t} already in ${d:t}/ — left in ${bd:t}/"
          (( clash++ ))
          continue
        fi
        mv "$f" "$dst" || return 1
        (( moved++ ))
      done
      local -a rest
      rest=( $bd/*(ND) )
      if (( ${#rest} == 0 )); then
        rmdir "$bd" && (( gone++ ))
      else
        print -u2 -- "!! ${bd:t}/ still holds ${#rest} item(s) — kept"
        (( kept++ ))
      fi
    done
    print -r -- ":: $moved frame(s) restored to $d"
    (( clash )) && print -r -- ":: $clash name clash(es) left in place"
    (( gone ))  && print -r -- ":: $gone batch dir(s) removed"
    (( kept ))  && print -r -- ":: $kept batch dir(s) kept (not empty)"
    local -a avifs
    avifs=( $outdir/${base}_<->.avif(N) )
    if (( ${#avifs} )); then
      local ans=""
      case ${(L)${AB_UNDO_AVIFS:-}} in
        delete|rm|y|yes) ans=y ;;
        keep|n|no)       ans=n ;;
        *) [[ -t 0 ]] && read "ans?unavifle: also delete ${#avifs} avif(s) in ${outdir:t}/? [y/N]: " ;;
      esac
      if [[ $ans == [Yy]* ]]; then
        rm -f $avifs
        print -r -- ":: removed ${#avifs} avif(s)"
      else
        print -r -- ":: kept ${#avifs} avif(s)  (AB_UNDO_AVIFS=delete to stop asking)"
      fi
    fi
    return 0
  }
  avifle_menu(){
    comment(){
      :
      # The front door: verb parsing, the action picker, and the multi-dir sweep.
      #   avifle_menu [verb] [dir ...]
    }
    emulate -L zsh
    setopt local_options null_glob
    typeset -ga _am_act=( batch predict stats undo collect )
    typeset -ga _am_name=( avifle "predict" "stats" unavifle "collect avifs" )
    typeset -ga _am_desc=(
      "batch the frames dir into avifs"
      "predict only — move nothing, encode nothing"
      "what the history log has learned"
      "undo — move every batch dir's frames back"
      "file finished avifs into Avifs/"
    )
    _am_run(){
      local a=$1 d=$2
      case $a in
        batch)   avifle "$d" ;;
        predict) AB_DRYRUN=1 avifle "$d" ;;
        stats)   _ab stats "$d" ;;
        undo)    unavifle "$d" ;;
        collect) unavifle -c "$d" ;;
        *)       print -u2 -- "avifle_menu: unknown action: $a"; return 2 ;;
      esac
    }
    _am_pick(){
      comment(){
        :
        # Echoes the chosen action token on stdout; the menu itself goes to
        # stderr, because the caller reads stdout through $( ) and a prompt
        # written there would come back as part of the answer.
        # One array drives both the printed list and the dispatch, so adding an
        # action is one word appended, not a menu line plus a case arm that can
        # drift apart. keys[(Ie)C] is the reverse subscript: index of a value, 0
        # when absent, which is the error check for free. (e) matters — without
        # it someone typing a glob character silently selects another entry.
      }
      local -a keys=( {A..Z} )
      local what=$1 choice
      local -i i n
      print -u2 -r -- ""
      print -u2 -r -- "What would you like to do${what:+ with $what}?"
      for (( i = 1; i <= $#_am_act; i++ )); do
        printf "  %s. %-14s %s\n" "${keys[i]}" "${_am_name[i]}" "${_am_desc[i]}" >&2
      done
      print -u2 -n -- "Selection: "
      read -r choice || return 1
      n=${keys[(Ie)${choice[1]:u}]}
      if (( n == 0 || n > $#_am_act )); then
        print -u2 -- "avifle: no such option: $choice"
        return 1
      fi
      print -r -- "${_am_act[n]}"
      return 0
    }
    _am_sweep(){
      comment(){
        :
        # One action over many dirs. rc 3 from a leaf means "nothing to do" and
        # counts as a skip; anything else nonzero is REPORTED AND STEPPED OVER,
        # never fatal — losing dir 4 of 30 should not cost you the other 26.
      }
      local a=$1; shift
      local -a dirs=()
      local x d
      for x in "$@"; do
        d=$(_ab dir "$x") || continue
        dirs+=( "$d" )
      done
      (( ${#dirs} )) || { print -u2 -- "!! no usable directory given"; return 1 }
      local -i ok=0 fail=0 skip=0 i=0 rc=0
      for d in $dirs; do
        (( i++ ))
        if (( ${#dirs} > 1 )); then
          print -r -- ""
          print -r -- "━━━ [$i/${#dirs}] ${d} ━━━"
        fi
        _am_run "$a" "$d"
        rc=$?
        case $rc in
          0) (( ok++ )) ;;
          3) (( skip++ )) ;;
          *) (( fail++ )); print -u2 -- "!! ${a} failed on ${d} (rc $rc) — continuing" ;;
        esac
      done
      if (( ${#dirs} > 1 )); then
        print -r -- ""
        print -r -- ":: ${a}: ${ok} ok, ${skip} skipped, ${fail} failed across ${#dirs} dir(s)"
      fi
      (( fail == 0 ))
    }
    _am_help(){
      print -r -- "usage: avifle [verb] [dir ...]"
      print -r -- ""
      print -r -- "  avifle | batch     batch the frames dir(s) into avifs"
      print -r -- "  unavifle | undo    move every batch dir's frames back"
      print -r -- "  predict | dry      print the plan, move nothing, encode nothing"
      print -r -- "  stats              what the history log has learned"
      print -r -- "  collect | avifs     file finished avifs into <dir>/Avifs/"
      print -r -- "  menu               pick an action interactively"
      print -r -- ""
      print -r -- "  no verb, no dirs -> menu"
      print -r -- "  no verb, dirs    -> asks once which action, applies it to all"
      print -r -- "  verb, many dirs  -> runs on each:  avifle avifle *(/)"
      print -r -- ""
      print -r -- "  size knobs: AB_TARGET_MB=$AB_TARGET_MB  AB_MIN_MB=$AB_MIN_MB  AB_MAX_MB=$AB_MAX_MB"
      print -r -- "  encoder   : crf=$AB_CRF  preset=$AB_PRESET  gop=$AB_GOP"
      print -r -- "  rate      : AB_FPS=$AB_FPS"
      return 0
    }
    _am_interactive(){
      comment(){
        :
        # No verb and no dirs: ask for the dir, show what is in it, then pick.
      }
      local d a
      d=$(_ab ask "$1") || return 1
      local base=$(_ab base "$d")
      local -a loose bdirs avifs
      loose=( $d/frame_<->.*(N) )
      bdirs=( $d/${base}_<->(N/) )
      avifs=( $d/${base}_<->.avif(N) )
      print -r -- ""
      print -r -- "  ${d}"
      print -r -- "  ${#loose} loose frame(s), ${#bdirs} batch dir(s), ${#avifs} avif(s)"
      a=$(_am_pick) || return 1
      print -r -- ":: running ${a} on ${d}"
      _am_run "$a" "$d"
    }
    main_exec(){
      comment(){
        :
        # Verb first if there is one, otherwise the args are all dirs. A bare
        # list of dirs asks ONCE which action and applies it to every one —
        # `avifle *(/)` shouldn't mean thirty menus, and it shouldn't silently
        # pick the destructive action either.
      }
      local a=""
      case ${(L)1} in
        avifle|batch|b|run)     a=batch   ; shift ;;
        unavifle|undo|u)        a=undo    ; shift ;;
        predict|dry|dryrun|p)   a=predict ; shift ;;
        stats|log|s)            a=stats   ; shift ;;
        collect|avifs|c)         a=collect ; shift ;;
        menu|m)                 a=menu    ; shift ;;
        help|-h|--help)         _am_help   ; return 0 ;;
      esac
      if (( $# == 0 )); then
        [[ -z $a || $a == menu ]] && { _am_interactive; return $? }
        _am_run "$a" ""
        return $?
      fi
      [[ $a == menu ]] && { _am_interactive "$1"; return $? }
      if [[ -z $a ]]; then
        local pretty="these $# dir(s)"
        (( $# == 1 )) && pretty="${1:t}"
        a=$(_am_pick "$pretty") || return 1
      fi
      _am_sweep "$a" "$@"
    }
    main_exec "$@"
  }
  avifle_menu "$@"
}
boomerframe(){
  comment(){
    : 
    # boomer.zsh — ping-pong helpers.  Source it from ${HOME}/.zshrc:
    #     source /path/to/boomer.zsh
    #
    #   boomerframe [dir]   append reversed copies of frame_*.jpg inside a dir
    #   boomerang   [file]  build <name>_rev.mp4 and append it to <name> -> <name>_new.mp4
    #
    # Both take no argument (they prompt) or take one.
    #
    # Options (export or set inline, e.g.  BOOMER_SKIP_ENDS=1 boomerframe shot1):
    #   BOOMER_SKIP_ENDS=1   don't duplicate the turnaround frames (…3,4,3,2… not …3,4,4,3,2…)
    #   BOOMER_LINK=1        hardlink instead of copy in boomerframe (no extra disk)
    #   BOOMER_KEEP_REV=1    keep the temporary _rev.mp4 after boomerang
    #   BOOMER_CRF=18        x264 quality used when (re-)encoding
    #   BOOMER_DRYRUN=1      boomerframe prints what it would do and stops
    
    # ---------------------------------------------------------------------------
    # boomerframe [dir]
    #
    #   frame_0001 frame_0002 frame_0003 frame_0004
    #     -> + frame_0005(=0004) frame_0006(=0003) frame_0007(=0002) frame_0008(=0001)
    #
    # Zero-padding, extension and the starting index are read off the existing
    # files, so a directory numbered frame_000008.jpg upward works fine.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local d=$1
  if [[ -z $d ]]; then
    read "d?frames dir (blank = current dir): "
    [[ -z $d ]] && d=.
  fi
  d=${d%/}
  [[ $d == -* ]] && d="./$d"          # keep a leading dash out of argv
  [[ -d $d ]] || { print -u2 "!! not a directory: $d"; return 1 }
  # numeric sort so frame_9 sorts before frame_10 even if padding is off
  local -a src
  src=( $d/frame_<->.(jpg|jpeg|png|JPG|PNG)(N.n) )
  (( ${#src} )) || { print -u2 "!! no frame_<num>.<jpg|png> files in $d"; return 1 }
  local ext=${src[-1]:e}
  local numstr=${${src[-1]:t:r}#frame_}
  local pad=${#numstr}
  local last=$(( 10#$numstr ))
  # reversed traversal bounds
  local jstart=${#src} jend=1
  if (( ${BOOMER_SKIP_ENDS:-0} )); then
    jstart=$(( ${#src} - 1 ))   # skip the copy of the last frame
    jend=2                      # skip the copy of the first frame
  fi
  (( jstart >= jend )) || { print -u2 "!! not enough frames to boomerang"; return 1 }
  local added=$(( jstart - jend + 1 ))
  if (( last + added >= 10 ** pad )); then
    print -u2 "!! ${pad}-digit padding can't hold $(( last + added )) frames — renumber first"
    return 1
  fi
  print ":: $d: ${#src} frames (frame_${numstr}.$ext last) -> appending $added reversed"
  if (( ${BOOMER_DRYRUN:-0} )); then
    printf "   %s -> frame_%0${pad}d.%s\n" "${src[jstart]:t}" $(( last + 1 )) "$ext"
    printf "   %s -> frame_%0${pad}d.%s\n" "${src[jend]:t}"   $(( last + added )) "$ext"
    return 0
  fi
  local n=$last j dst
  for (( j = jstart; j >= jend; j-- )); do
    n=$(( n + 1 ))
    dst=$(printf "%s/frame_%0${pad}d.%s" "$d" $n "$ext")
    if (( ${BOOMER_LINK:-0} )); then
      ln "${src[j]}" "$dst" 2>/dev/null || cp "${src[j]}" "$dst" || return 1
    else
      cp "${src[j]}" "$dst" || return 1
    fi
  done
  print ":: $d: now $(( ${#src} + added )) frames (through frame_$(printf "%0${pad}d" $n).$ext)"
}
boomerang(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # boomerang [file]
    #
    #   1. <name>_rev.mp4   reversed copy of $f (video + audio)
    #   2. concatenate $f + _rev  ->  <name>_new.mp4
    #   3. delete the temp unless BOOMER_KEEP_REV=1
    #
    # Stream-copies the concat when the two files match exactly; otherwise falls
    # back to a filter concat so mismatched sources still produce valid output.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options
 
  local vid=$1
  [[ -z $vid ]] && read "vid?entire vid filename: "
  [[ $vid == -* ]] && vid="./$vid"    # keep a leading dash out of argv
  [[ -f $vid ]] || { print -u2 "!! no such file: $vid"; return 1 }
 
  local base=${vid:r}
  local rev="${base}_rev.mp4"
  local out="$(_sfx "${1:r}" boom).${1:e}" # old → out="${base}_new.mp4"
  local crf=${BOOMER_CRF:-18}
 
  local -a aud
  aud=( ${(f)"$(ffprobe -v error -select_streams a:0 -show_entries stream=index -of csv=p=0 "$vid")"} )
  local has_audio=$(( ${#aud} > 0 ))
 
  # the reverse filter buffers the whole clip in RAM — warn on long inputs
  local dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$vid")
  if [[ -n $dur ]] && (( ${dur%.*} > 60 )); then
    print -u2 ":: heads up: ${dur%.*}s clip; ffmpeg's reverse filter holds every frame in memory"
  fi
 
  local vf="reverse"
  (( ${BOOMER_SKIP_ENDS:-0} )) && vf="reverse,trim=start_frame=1,setpts=PTS-STARTPTS"
 
  print ":: building $rev"
  if (( has_audio )); then
    ffmpeg -v warning -stats -y -i "$vid" \
      -vf "$vf" -af "areverse" \
      -c:v libx264 -crf $crf -preset veryfast -pix_fmt yuv420p \
      -c:a aac -b:a 192k "$rev" || return 1
  else
    ffmpeg -v warning -stats -y -i "$vid" \
      -vf "$vf" -an \
      -c:v libx264 -crf $crf -preset veryfast -pix_fmt yuv420p "$rev" || return 1
  fi
 
  comment(){
    :
    # Do the two halves match closely enough to concat without re-encoding?
    # Inlined rather than a nested _boomer_sig() helper: a function defined
    # inside a function is global in zsh, so it needed an unfunction to clean
    # up after itself — and both lines confuse editor folding.
  }
  local sig_v sig_r
  sig_v="$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=codec_name,width,height,pix_fmt,time_base \
    -of csv=p=0 "$vid")"
  sig_r="$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=codec_name,width,height,pix_fmt,time_base \
    -of csv=p=0 "$rev")"
  if (( has_audio )); then
    sig_v+="|$(ffprobe -v error -select_streams a:0 \
      -show_entries stream=codec_name,sample_rate,channels -of csv=p=0 "$vid")"
    sig_r+="|$(ffprobe -v error -select_streams a:0 \
      -show_entries stream=codec_name,sample_rate,channels -of csv=p=0 "$rev")"
  fi
 
  local ok=0
  if [[ $sig_v == "$sig_r" ]]; then
    local list=$(mktemp /tmp/boomer.XXXXXX)
    printf "file '%s'\nfile '%s'\n" "${vid:A}" "${rev:A}" > "$list"
    print ":: concat (stream copy) -> $out"
    if ffmpeg -v warning -y -f concat -safe 0 -i "$list" -c copy \
         -movflags +faststart "$out"; then
      ok=1
    fi
    rm -f "$list"
  fi
 
  if (( ! ok )); then
    print ":: sources differ — filter concat (re-encode) -> $out"
    if (( has_audio )); then
      ffmpeg -v warning -stats -y -i "$vid" -i "$rev" \
        -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[v][a]" \
        -map "[v]" -map "[a]" \
        -c:v libx264 -crf $crf -preset veryfast -pix_fmt yuv420p \
        -c:a aac -b:a 192k -movflags +faststart "$out" || return 1
    else
      ffmpeg -v warning -stats -y -i "$vid" -i "$rev" \
        -filter_complex "[0:v][1:v]concat=n=2:v=1[v]" -map "[v]" \
        -c:v libx264 -crf $crf -preset veryfast -pix_fmt yuv420p \
        -movflags +faststart "$out" || return 1
    fi
  fi
 
  (( ${BOOMER_KEEP_REV:-0} )) || rm -f "$rev"
 
  print ":: done: $out"
}
ch_fps(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # avifle — drain a frames dir into size-targeted animated AVIF batches
    #          (the GIF sibling of this is giffle.zsh; same machinery, and the
    #           two keep SEPARATE history logs because a k learned from a
    #           palette codec means nothing to an AV1 encoder)
    #   _avifle [verb] [dir ...]
    #   verbs (first arg, optional):
    #     avifle | batch     batch the frames dir(s) into avifs
    #     unavifle | undo    move every batch dir's frames back into <dir>
    #     predict | dry      print the plan, move nothing, encode nothing
    #     stats              what the history log has learned
    #     collect | avifs     file finished avifs into <dir>/Avifs/
    #     menu               pick an action interactively
    #     help
    #   no verb, no dirs  -> the menu
    #   no verb, dirs     -> asks ONCE which action, then applies it to all
    #   verb, no dirs     -> prompts for one dir
    #   verb, many dirs   -> runs on each in turn:   _avifle avifle *(/)
    #   Skipping the menu is just giving it a verb:
    #     _avifle avifle shot1
    #     _avifle avifle *(/)
    #   or source the file once (source ./avifle.zsh help) and call avifle /
    #   unavifle / _ab stats directly — one dir each.
    # FOUR PARTS
    #   _ab          shared utilities, dispatched on a leading op word
    #   avifle       one dir -> avifs        (probe, predict, batch, encode, log)
    #   unavifle     one dir -> undone      (-c files the avifs instead)
    #   avifle_menu  verbs, the action picker, and the multi-dir sweep
    #   Helpers used by only one of those live INSIDE it, nested + main_exec.
    #   Note zsh makes nested definitions global once the outer function runs,
    #   so _a_encode and friends will exist in your shell afterwards — the _a_
    #   prefix is there to keep that from colliding with anything.
    # HOW A BATCH WORKS
    #   1. predict how many frames make a ~AB_TARGET_MB avif, from a coefficient
    #      learned off the history log (this dir first, then global, then a guess)
    #   2. MOVE that many frames out of <dir> into <dir>/<base>_N/, original
    #      names kept; a hidden .seq/ of relative symlinks gives ffmpeg the
    #      contiguous frame_%06d run it needs
    #   3. encode, measure, move frames in or out until the avif lands in
    #      [AB_MIN_MB, AB_MAX_MB] as close under target as it can
    #   4. write <dir>/<base>_N.avif, log the result, loop
    #   5. stop when <dir> has no loose frames left
    # ONE HONEST CAVEAT
    #   The predictor assumes bytes ~= frames * k * megapixels. That is close to
    #   exact for GIF, where every frame is independently palette-coded. AV1 has
    #   inter-frame prediction, so a longer batch amortises its keyframes and the
    #   cost per frame FALLS as the batch grows — the linear model therefore
    #   under-predicts how many frames fit, usually by a little, occasionally by
    #   a lot on very static footage. The convergence loop absorbs it (that is
    #   what the extra attempts are for) and k self-corrects once batches of a
    #   similar length are in the log. Keep AB_GOP fixed and the drift stays small.
    #   The frames MOVE, so the loop condition is just "any frames left in the
    #   parent" — it cannot drift out of sync with the disk, and an interrupted
    #   run resumes exactly where it stopped. unavifle puts it all back.
    # LOGS
    #   forever :  $AB_LOG_DIR/history.tsv   (one row per finished batch)
    #   per run :  $AB_LOG_DIR/runs/<stamp>_<base>.log
    # OTHER TUNABLES (the size knobs are the typeset block below)
    #   AB_CPU_USED=6    libaom speed when libsvtav1 is unavailable
    #   AB_PIXFMT=yuv420p
    #   AB_MAX_ATTEMPTS=5   AB_OUT_DIR=path   AB_AVIF_DIR=path
    #   AB_K_DEFAULT=15000     bytes per frame per megapixel, cold-start guess
    #                          (AV1 runs far lighter than a GIF palette, so this
    #                           is nowhere near the GIF number)
    #   AB_HISTORY_WINDOW=40   how many past rows feed the median
    #   AB_DRYRUN=1            predict only
    #   AB_UNDO_AVIFS=delete|keep   answer unavifle's prompt without asking
    #   There is no copy mode: the batch dir holds the ONLY copy of its frames.
    #   To keep the originals, cp -R the dir before running.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local fps="" cs f tmp x
  local -i saw_file=0 shown=0
  [[ $1 == <->(|.<->) ]] && { fps=$1; shift }
  local -a gifs=()
  for x in "$@"; do
    if [[ -d $x ]]; then
      gifs+=( $x/*.gif(N) )
    elif [[ -f $x ]]; then
      gifs+=( "$x" ); saw_file=1
    else
      print -u2 -- "!! skipping: $x"
    fi
  done
  (( $# )) || gifs=( *.gif(N) )
  (( ${#gifs} )) || { print -u2 -- "!! no gifs"; return 1 }
  comment(){
    :
    # A named file means you are looking at that one gif, so show what it is
    # before changing it — the delays it already has are the thing you would
    # want to see, and mixed delays are the case where --delay destroys
    # intentional timing rather than just retiming it.
  }
  if (( saw_file )); then
    gif_info "${gifs[@]}"
    shown=1
  fi
  if [[ -z $fps ]]; then
    (( shown )) || gif_info "${gifs[@]}"
    read "fps?Enter the desired fps for ${#gifs} gif(s): " || return 1
    [[ $fps == <->(|.<->) ]] && (( fps > 0 )) || {
      print -u2 -- "!! bad fps: $fps"; return 1 }
  fi
  cs=$(awk -v f=$fps 'BEGIN{d=int(100/f+0.5); print (d<2?2:d)}')
  printf ":: %s fps -> %s cs (actually %.2f fps), %s gif(s)\n" \
    "$fps" "$cs" "$(awk -v c=$cs 'BEGIN{print 100/c}')" "${#gifs}"
  local -i n=0
  for f in "${gifs[@]}"; do
    tmp="${f:h}/.chfps_$$.gif"
    if gifsicle --delay $cs --loopcount=forever -O2 "$f" -o "$tmp" 2>/dev/null && [[ -s $tmp ]]; then
      mv -f "$tmp" "$f" && (( n++ ))
    else
      print -u2 -- "!! failed: ${f:t}"; rm -f "$tmp"
    fi
  done
  print -r -- ":: retimed $n/${#gifs} gif(s)"
}
ch_speed(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # speedster [file] [speed]
    #
    #   Changes playback rate to control duration.  Same scale-factor convention
    #   as ch_dims:  2 | 2x  = twice as fast (half as long)
    #                0.5     = half speed    (twice as long)
    #   Every source frame is kept — only the frame rate / frame delays change.
    #   Output: ${f:r}_${speed}.${ext}   e.g. clip_2.mp4, loop_0.5.gif
    #
    #   mp4 mov m4v webm mkv avi   ffmpeg: setpts + new -r, audio via atempo
    #   gif                        gifsicle --delay (lossless) when the source
    #                              delays are uniform, else ffmpeg + palettegen
    #   webp                       webpmux -duration (lossless; ffmpeg cannot
    #                              decode animated webp at all)
    #   apng png                   ffmpeg -c:v apng (lossless pixels)
    #   avif                       ffmpeg libsvtav1/libaom-av1
    #   jpg jpeg                   refused — a still has no duration to change
    #
    # Options:
    #   SPEEDSTER_CRF=18         x264 quality for video re-encode
    #   SPEEDSTER_AVIF_CRF=32    AV1 quality for avif
    #   SPEEDSTER_WEBP_Q=90      quality if an animated webp has to be rebuilt
    #   SPEEDSTER_NOAUDIO=1      drop audio instead of atempo-ing it
    #   SPEEDSTER_FORCE=1        overwrite an existing output
    #   SPEEDSTER_TAG_SAFE=1     name it clip_0p5.mp4 rather than clip_0.5.mp4
    #   SPEEDSTER_MAX_FPS=1000   refuse absurd rates
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options
  local f=$1
  [[ -z $f ]] && read "f?entire vid/anim filename: "
  [[ -z $f ]] && { print -u2 "!! nothing given"; return 1 }
  [[ $f == -* ]] && f="./$f"
  [[ -f $f ]] || { print -u2 "!! no such file: $f"; return 1 }
  local s=$2
  [[ -z $s ]] && read "s?speed factor (2 | 2x = twice as fast; 0.5 = half speed): "
  s=${s%[xX]}
  s=${s## }; s=${s%% }
  if [[ ! $s =~ '^[0-9]+(\.[0-9]+)?$' ]] || (( s == 0 )); then
    print -u2 "!! bad speed factor: '$s' (want a positive number like 2 or 0.5)"
    return 1
  fi
  local base=${f:r} ext=${f:e} lext=${(L)${f:e}}
  local tag=$s
  (( ${SPEEDSTER_TAG_SAFE:-0} )) && tag=${s//./p}
  local out="$(_sfx "${f:r}" speed "$s").${f:e}" # old version → out="${base}_${tag}.${ext}"
  if [[ -e $out ]] && (( ! ${SPEEDSTER_FORCE:-0} )); then
    print -u2 "!! refusing to overwrite $out (SPEEDSTER_FORCE=1 to allow)"
    return 1
  fi
  if (( s == 1 )); then
    print ":: speed 1 is a no-op — copying to $out"
    cp "$f" "$out" && print ":: done: $out"
    return
  fi
  comment(){
    :
    # Animated webp first: ffmpeg can't decode it ("image data not found"), so
    # this branch never touches ffprobe.  webpmux rewrites the ANMF frame
    # durations in place — no re-encode, byte-identical image data.
  }
  if [[ $lext == webp ]]; then
    (( $+commands[webpmux] )) || {
      print -u2 "!! animated webp needs webpmux (brew install webp) — ffmpeg can't decode it"
      return 1 }
    local -a durs
    durs=( ${(f)"$(webpinfo "$f" 2>/dev/null | sed -n 's/.*Duration: *\([0-9]*\).*/\1/p')"} )
    (( ${#durs} > 1 )) || { print -u2 "!! $f is a still webp — nothing to retime"; return 1 }
    local -a dargs
    local i nd total_old=0 total_new=0
    for (( i = 1; i <= ${#durs}; i++ )); do
      nd=$(awk -v d=${durs[i]} -v s=$s 'BEGIN{n=int(d/s+0.5); print (n<1?1:n)}')
      dargs+=( -duration "${nd},${i}" )
      (( total_old += durs[i] )); (( total_new += nd ))
    done
    print ":: $f: ${#durs} frames, ${total_old}ms -> ${total_new}ms (${s}x, lossless)"
    webpmux $dargs "$f" -o "$out" >/dev/null || return 1
    print ":: done: $out"
    return 0
  fi
  if [[ $lext == (jpg|jpeg) ]]; then
    print -u2 "!! $f is a still image — no duration to change (frames dir? use unframify/webp)"
    return 1
  fi
  comment(){
    :
    # r_frame_rate is the container's nominal rate; some mov/mkv files report a
    # huge tbr for variable-rate content, so fall back to avg_frame_rate there.
  }
  local fps num den nframes vlabel="0:v" vidx
  vidx=$(_vstream "$f") && vlabel="0:$vidx"
  fps=$(_vfps "$f")
  [[ -z $fps ]] && fps=30
  num=${fps%%/*}; den=${fps#*/}; [[ $den == $fps ]] && den=1
  local newfps=$(awk -v n=$num -v d=$den -v s=$s 'BEGIN{printf "%.6f", n*s/d}')
  if (( newfps > ${SPEEDSTER_MAX_FPS:-1000} )); then
    print -u2 "!! ${newfps}fps exceeds SPEEDSTER_MAX_FPS — pick a smaller factor"
    return 1
  fi
  nframes=$(ffprobe -v error -select_streams ${vidx:-v:0} -show_entries stream=nb_frames -of csv=p=0 "$f" 2>/dev/null)
  [[ $nframes == (N/A|) ]] && nframes=""
  if [[ $lext == png && $nframes == 1 ]]; then
    print -u2 "!! $f is a single-frame png — no duration to change"
    return 1
  fi
  local srcfps=$(awk -v n=$num -v d=$den 'BEGIN{printf "%.3f", n/d}')
  print ":: $f: ${srcfps}fps -> ${newfps}fps  (${s}x${nframes:+, $nframes frames})"
  comment(){
    :
    # GIF: gifsicle only rewrites the delay bytes, so it's lossless — but it can
    # only set one delay for every frame, which is wrong if the source delays
    # vary.  Uniform source + gifsicle present -> lossless; otherwise ffmpeg
    # re-quantizes through a fresh palette.
  }
  if [[ $lext == gif ]]; then
    local -a gdelays
    if (( $+commands[gifsicle] )); then
      gdelays=( ${(fu)"$(gifsicle --info "$f" 2>/dev/null | sed -n 's/.*delay \([0-9.]*\)s.*/\1/p')"} )
    fi
    if (( ${#gdelays} == 1 )); then
      local newcs=$(awk -v d=${gdelays[1]} -v s=$s 'BEGIN{n=int(d*100/s+0.5); print (n<1?1:n)}')
      print ":: uniform ${gdelays[1]}s delay -> ${newcs}cs per frame (gifsicle, lossless)"
      gifsicle --delay $newcs --loopcount=forever -O2 "$f" -o "$out" || return 1
      print ":: done: $out ($(du -h "$out" | cut -f1))"
      return 0
    fi
    (( ${#gdelays} > 1 )) && print ":: source delays vary (${(j:, :)gdelays}) — re-encoding via ffmpeg"
    ffmpeg -v warning -stats -y -i "$f" \
      -filter_complex "[${vlabel}]setpts=PTS/${s},fps=${newfps},split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
      -loop 0 "$out" || return 1
    print ":: done: $out ($(du -h "$out" | cut -f1))"
    return 0
  fi
  if [[ $lext == (apng|png) ]]; then
    ffmpeg -v warning -stats -y -i "$f" \
      -filter_complex "[${vlabel}]setpts=PTS/${s},fps=${newfps}" \
      -c:v apng -plays ${SPEEDSTER_LOOP:-0} -f apng "$out" || return 1
    print ":: done: $out ($(du -h "$out" | cut -f1))"
    return 0
  fi
  if [[ $lext == avif ]]; then
    local aenc=libaom-av1
    ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libsvtav1 && aenc=libsvtav1
    local -a aopts
    [[ $aenc == libaom-av1 ]] && aopts=( -cpu-used 6 )
    ffmpeg -v warning -stats -y -i "$f" \
      -filter_complex "[${vlabel}]setpts=PTS/${s},fps=${newfps}" \
      -c:v $aenc -crf ${SPEEDSTER_AVIF_CRF:-32} $aopts -pix_fmt yuv420p "$out" || return 1
    print ":: done: $out ($(du -h "$out" | cut -f1))"
    return 0
  fi
  comment(){
    :
    # Video.  atempo is clamped to 0.5-2 per instance on older ffmpeg builds, so
    # the factor is decomposed into a chain (4x -> atempo=2,atempo=2) that works
    # everywhere.  Pitch is preserved; -an or SPEEDSTER_NOAUDIO=1 skips it.
  }
  local -a aud
  aud=( ${(f)"$(ffprobe -v error -select_streams a:0 -show_entries stream=index -of csv=p=0 "$f" 2>/dev/null)"} )
  local has_audio=$(( ${#aud} > 0 ))
  (( ${SPEEDSTER_NOAUDIO:-0} )) && has_audio=0
  if (( has_audio )); then
    local chain=$(awk -v s=$s 'BEGIN{
      c=""; x=s;
      while (x > 2)   { c = c "atempo=2,";   x /= 2 }
      while (x < 0.5) { c = c "atempo=0.5,"; x *= 2 }
      printf "%satempo=%.6f", c, x }')
    print ":: audio: $chain"
    ffmpeg -v warning -stats -y -i "$f" \
      -filter_complex "[${vlabel}]setpts=PTS/${s},fps=${newfps}[v];[0:a]${chain}[a]" \
      -map "[v]" -map "[a]" \
      -c:v libx264 -crf ${SPEEDSTER_CRF:-18} -preset veryfast -pix_fmt yuv420p \
      -c:a aac -b:a 192k -movflags +faststart "$out" || return 1
  else
    ffmpeg -v warning -stats -y -i "$f" \
      -filter_complex "[${vlabel}]setpts=PTS/${s},fps=${newfps}" -an \
      -c:v libx264 -crf ${SPEEDSTER_CRF:-18} -preset veryfast -pix_fmt yuv420p \
      -movflags +faststart "$out" || return 1
  fi
  local newdur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$out" 2>/dev/null)
  print ":: done: $out (${newdur%.*}s, $(du -h "$out" | cut -f1))"
}
ch_dims(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # ch_dims [dir|file] [scale]
    #   dir   -> resize the frames it holds, then unframify -> <dir>_rebuilt.mp4
    #   file  -> framify into <name>/, resize, then rebuild in the SOURCE format
    #            -> <name>_rebuilt.<ext>   (never overwrites the input)
    #            mp4 mov m4v webm mkv avi | gif | avif | webp | png jpg jpeg pnj
    #   scale accepts 0.5 / 0.5x / 2 / 2x / 1.75 …
    #   Target dims are computed once off the first frame and applied to every
    #   frame, so the sequence stays uniform; both are rounded to even numbers
    #   because yuv420p (and therefore x264) can't take odd dimensions.
    #
    #   CHDIM_Q=1            jpeg -qscale:v for the resized frames
    #   CHDIM_FLAGS=lanczos  swscale kernel
    #   CHDIM_KEEP=1         keep pre-resize frames in <dir>.orig
    #   CHDIM_KEEP_FRAMES=1  keep a frames dir this call created
    #   CHDIM_REUSE=1        allow reusing frames already sitting in <name>/
    #   CHDIM_NOBUILD=1      resize only, skip the rebuild
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local d=$1 s=$2
  if [[ -z $d ]]; then
    read "d?frames dir or media file (blank = current dir): "
    [[ -z $d ]] && d=.
  fi
  local q=$'\x27\x22'                 # ' and " as hex so folding survives
  d=${${d#[$q]}%[$q]}                 # drag-and-drop / paste quoting
  d=${d## }; d=${d%% }
  d=${~d}                             # ~ expansion
  [[ $d == -* ]] && d="./$d"
  d=${d%/}
  local kind=dir sext="" srcfps="" clean=0 src=""
  comment(){
    :
    # File input -> frames dir.  -f is tested before -d so a media file sitting
    # next to a same-named dir still routes here.  Stills and palette/lossy
    # sources extract to png so the resize is the only generation lost.
    # ffmpeg cannot decode animated webp at all, hence the anim_dump fallback.
  }
  if [[ -f $d ]]; then
    src=$d
    sext=${(L)${d:e}}
    local fext=png
    case $sext in
      (mp4|mov|m4v|webm|mkv|avi) kind=video; fext=png ;;
      (gif)                      kind=gif  ;;
      (avif)                     kind=avif ;;
      (webp)                     kind=webp ;;
      (png|pnj)                  kind=still ;;
      (jpg|jpeg)                 kind=still; fext=jpg ;;
      (*) print -u2 -- "!! unsupported input: $src"; return 1 ;;
    esac
    if [[ $kind == webp ]]; then
      local -a wd
      wd=( ${(f)"$(webpinfo "$src" 2>/dev/null | sed -n 's/.*Duration: *\([0-9]*\).*/\1/p')"} )
      (( ${#wd} )) && [[ ${wd[1]} == <1-> ]] && \
        srcfps=$(awk -v d=${wd[1]} 'BEGIN{printf "%.6f", 1000/d}')
    fi
    if [[ -z $srcfps ]]; then
      srcfps=$(_vfps "$src")
      [[ -z $srcfps ]] && srcfps=30
    fi
    d=${src:r}
    local -a existing
    existing=( $d/frame_<->.*(N) )
    if (( ${#existing} )); then
      if (( ! ${CHDIM_REUSE:-1} )); then
        print -u2 -- "!! $d already holds ${#existing} frame(s) — clear it, or CHDIM_REUSE=1 to use them"
        return 1
      fi
      print -- "${c12}Using ${src:t:r}'s frames...${c0} (${#existing} frame(s) in $d)"
    else
      if FRAMIFY_EXT=${FRAMIFY_EXT:-$fext} framify "$src" 2>/dev/null; then
        clean=1
      elif [[ $kind == webp ]] && (( $+commands[anim_dump] )); then
        print -- ":: ffmpeg can't decode animated webp — using anim_dump"
        mkdir -p "$d" || return 1
        anim_dump -folder "$d" "$src" >/dev/null 2>&1 || {
          print -u2 -- "!! anim_dump failed on $src"; rm -rf "$d"; return 1 }
        local n=0 g
        for g in $d/dump_<->.png(N.n); do
          n=$(( n + 1 ))
          mv "$g" "$(printf "%s/frame_%06d.png" "$d" $n)" || { rm -rf "$d"; return 1 }
        done
        (( n )) || { print -u2 -- "!! anim_dump produced no frames"; rm -rf "$d"; return 1 }
        print -- ":: $n frames in $d"
        clean=1
      else
        print -u2 -- "!! couldn't extract frames from $src"
        return 1
      fi
    fi
  fi
  [[ -d $d ]] || { print -u2 -- "!! not a directory: $d"; return 1 }
  [[ -z $s ]] && read "s?scale factor (0.5 | 0.5x | 2 | 2x): "
  s=${${s#[$q]}%[$q]}
  s=${s%[xX]}
  s=${s## }; s=${s%% }
  if [[ ! $s =~ '^[0-9]+(\.[0-9]+)?$' ]] || [[ $s == 0 || $s == 0.0 ]]; then
    print -u2 -- "!! bad scale factor: '$s' (want a positive number like 0.5 or 2)"
    (( clean && ! ${CHDIM_KEEP_FRAMES:-0} )) && rm -rf "$d"
    return 1
  fi
  _frame_scan "$d" || { (( clean && ! ${CHDIM_KEEP_FRAMES:-0} )) && rm -rf "$d"; return 1 }
  local iw ih
  local first_file=$(printf "%s/frame_%0${_fs_pad}d.%s" "$d" $_fs_first "$_fs_ext")
  IFS=, read -r iw ih <<< "$(ffprobe -v error -select_streams v:0 \
        -show_entries stream=width,height -of csv=p=0 "$first_file")"
  [[ -n $iw && -n $ih ]] || { print -u2 -- "!! couldn't read dimensions from $first_file"; return 1 }
  # round to nearest, then down to an even number, floor of 2
  local ow oh
  ow=$(awk -v v=$iw -v s=$s 'BEGIN{n=int(v*s+0.5); n-=n%2; print (n<2?2:n)}')
  oh=$(awk -v v=$ih -v s=$s 'BEGIN{n=int(v*s+0.5); n-=n%2; print (n<2?2:n)}')
  print -- ":: $d: $_fs_count frames  ${iw}x${ih} -> ${ow}x${oh}  (${s}x)"
  if (( ow == iw && oh == ih )); then
    print -- ":: dimensions unchanged, skipping resize"
  else
    local tmp="${d}.chdims.$$"
    mkdir -p "$tmp" || return 1
    local -a qargs
    [[ $_fs_ext == (jpg|jpeg|JPG|JPEG) ]] && qargs=(-qscale:v ${CHDIM_Q:-1})
    local ok=1
    if (( _fs_contig )); then
      ffmpeg -v warning -stats -y \
        -start_number $_fs_first -i "$d/frame_%0${_fs_pad}d.$_fs_ext" \
        -vf "scale=${ow}:${oh}:flags=${CHDIM_FLAGS:-lanczos}" $qargs \
        -start_number $_fs_first "$tmp/frame_%0${_fs_pad}d.$_fs_ext" || ok=0
    else
      print -- ":: numbering has gaps — resizing file by file"
      local f base
      for f in $d/frame_<->.$_fs_ext(N.n); do
        base=${f:t}
        ffmpeg -v error -y -i "$f" \
          -vf "scale=${ow}:${oh}:flags=${CHDIM_FLAGS:-lanczos}" $qargs \
          "$tmp/$base" || { ok=0; break }
      done
    fi
    if (( ! ok )); then
      print -u2 -- "!! resize failed — originals left untouched ($tmp kept)"
      return 1
    fi
    local -a made
    made=( $tmp/frame_<->.$_fs_ext(N) )
    local n_new=${#made}
    if (( n_new != _fs_count )); then
      print -u2 -- "!! only $n_new of $_fs_count frames came back — aborting, $tmp kept"
      return 1
    fi
    if (( ${CHDIM_KEEP:-0} )); then
      mv -- "$d" "${d}.orig" && mv -- "$tmp" "$d" || return 1
      print -- ":: originals preserved in ${d}.orig"
    else
      rm -f -- $d/frame_<->.$_fs_ext(N)
      mv -f -- $tmp/frame_<->.$_fs_ext(N) "$d/" || return 1
      rmdir -- "$tmp" 2>/dev/null
    fi
    print -- ":: resized $n_new frames"
  fi
  if (( ${CHDIM_NOBUILD:-0} )); then
    (( clean )) && print -- ":: frames kept in $d"
    return 0
  fi
  comment(){
    :
    # Rebuild in the source format so ch_dims is round-trippable.  Always
    # _rebuilt.<ext>, never <name>.<ext> — for a webp/gif input that would be
    # the file we just read from.
  }
  local rc=0 out=""
  _frame_scan "$d" || rc=1
  if (( rc == 0 )); then
    case $kind in
      (dir|video)
        UNFRAMIFY_FPS=${srcfps:-30} unframify "$d"; rc=$?; out="$(_sfx "${d}" dims).mp4" ;; # old → out="${d}_rebuilt.mp4" ;;
      (gif)
        out="${d}_rebuilt.gif"
        ffmpeg -v warning -stats -y -framerate "$srcfps" -start_number $_fs_first \
          -i "$d/frame_%0${_fs_pad}d.$_fs_ext" \
          -filter_complex "split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
          -loop 0 "$out"; rc=$? ;;
      (avif)
        out="${d}_rebuilt.avif"
        local aenc=libaom-av1 aopts=()
        ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libsvtav1 && aenc=libsvtav1
        [[ $aenc == libaom-av1 ]] && aopts=( -cpu-used 6 )
        ffmpeg -v warning -stats -y -framerate "$srcfps" -start_number $_fs_first \
          -i "$d/frame_%0${_fs_pad}d.$_fs_ext" \
          -c:v $aenc -crf ${CHDIM_AVIF_CRF:-32} $aopts -pix_fmt yuv420p "$out"; rc=$? ;;
      (webp)
        out="${d}_rebuilt.webp"
        local enc=libwebp pixfmt=yuv420p
        ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libwebp_anim && enc=libwebp_anim
        [[ $_fs_ext == (png|PNG) ]] && pixfmt=yuva420p
        ffmpeg -v warning -stats -y -framerate "$srcfps" -start_number $_fs_first \
          -i "$d/frame_%0${_fs_pad}d.$_fs_ext" \
          -vf "format=$pixfmt" -c:v $enc -lossless 0 \
          -quality ${WEBP_QUALITY:-90} -preset ${WEBP_PRESET:-picture} \
          -loop ${WEBP_LOOP:-0} -an "$out"; rc=$? ;;
      (still)
        out="$(_sfx "${src:r}" dims).${src:e}" # old → out="${src:r}_${s}.${sext}"
        cp "$(printf "%s/frame_%0${_fs_pad}d.%s" "$d" $_fs_first "$_fs_ext")" "$out"; rc=$? ;;
    esac
  fi
  if (( clean && ! ${CHDIM_KEEP_FRAMES:-0} )); then
    rm -rf "$d"
  elif (( clean )); then
    print -- ":: frames kept in $d"
  fi
  (( rc == 0 )) || return $rc
  [[ $kind == (dir|video) ]] || print -- ":: done: $out ($(du -h -- "$out" | cut -f1))"
}
de_black(){
  comment(){
  # deblack.zsh — strip leading black frames from every video in the CWD.
  #
  # For each *.mp4 / *.mov / *.m4v:
  #   1. dir=${f%.*};  mkdir -p $dir
  #   2. extract frames in batches of $BATCH into $dir
  #   3. walk the batch: delete leading black frames, stop at first non-black
  #      - all $BATCH black  -> delete them, extract the next batch, repeat
  #      - some black        -> delete just those, done
  #      - none black        -> delete nothing, done
  #   4. if anything was trimmed: extract the remaining frames and unframify
  #      -> ${dir}_rebuilt.mp4
  #   5. rm -rf $dir
  #
  # Usage:  zsh deblack.zsh            (operates on the current directory)
  }
  setopt null_glob err_return
  
  # ---------------------------------------------------------------- tunables --
  BATCH=10            # frames probed per round
  BLACK_THRESH=32     # a pixel counts as "dark" below this luma (0-255)
  PBLACK_MIN=98       # % of dark pixels needed to call the whole frame black
  MAX_PROBE=3000      # give up after this many frames (safety valve)
  PAD=6               # zero-padding in frame_%0Nd.jpg  (6 -> 999999 frames)
  JPEG_Q=1            # -qscale:v for extraction (1 = best)
  CRF=18              # x264 quality for the rebuild
  KEEP_AUDIO=1        # 1 = mux the original audio back in, time-shifted
  REBUILD_ALWAYS=0    # 1 = re-encode even when no black frames were found
  # ---------------------------------------------------------------------------
  
  FMT="frame_%0${PAD}d.jpg"
  
  die()  { print -u2 -- "!! $*"; }
  info(){ print -- ":: $*"; }
  
  # frame_path <dir> <index>
  frame_path(){ printf "%s/frame_%0${PAD}d.jpg" "$1" "$2"; }
  
  # is_black <image>  -> exit 0 if the frame is (near-)entirely black
  is_black(){
    local pblack
    pblack=$(ffmpeg -v info -i "$1" \
               -vf "blackframe=amount=0:threshold=${BLACK_THRESH}" \
               -f null - 2>&1 | sed -n 's/.*pblack:\([0-9]*\).*/\1/p' | tail -n 1)
    [[ -n $pblack ]] && (( pblack >= PBLACK_MIN ))
  }
  
  # extract <video> <dir> <start_index0> [count]
  #   start_index0 is 0-based (ffmpeg's frame counter n); files are written
  #   1-based so frame n=0 lands in frame_000001.jpg.
  extract(){
    local vid=$1 dir=$2 n=$3 count=${4:-0} limit=()
    (( count > 0 )) && limit=(-frames:v $count)
    ffmpeg -v error -y -i "$vid" \
           -vf "select=gte(n\,${n})" -vsync 0 $limit \
           -qscale:v $JPEG_Q -start_number $((n + 1)) "$dir/$FMT"
  }
  
  # ---------------------------------------------------------------------------
  
  for f in *.(mp4|mov|m4v|MP4|MOV|M4V); do
    [[ $f == *_rebuilt.mp4 ]] && continue
  
    dir="${f%.*}"
    info "=== $f"
  
    if [[ -e "${dir}_rebuilt.mp4" ]]; then
      info "${dir}_rebuilt.mp4 already exists, skipping"
      continue
    fi
  
    mkdir -p "$dir"
  
    # source framerate, e.g. "30000/1001" — keep it as a fraction for ffmpeg
    fps=$(ffprobe -v error -select_streams v:0 \
            -show_entries stream=r_frame_rate -of csv=p=0 "$f")
    [[ -z $fps || $fps == 0/0 ]] && fps=30
    info "framerate: $fps"
  
    # ---- probe loop: find the first non-black frame ------------------------
    n=0                # 0-based index of the first frame in this batch
    first=0            # 1-based index of the first frame we keep
    exhausted=0
  
    while (( n < MAX_PROBE )); do
      extract "$f" "$dir" $n $BATCH
  
      allblack=1
      for (( i = n + 1; i <= n + BATCH; i++ )); do
        img=$(frame_path "$dir" $i)
        if [[ ! -f $img ]]; then       # ran off the end of the video
          exhausted=1
          break
        fi
        if is_black "$img"; then
          rm -f -- "$img"
          info "  frame $i black -> dropped"
        else
          first=$i
          allblack=0
          break
        fi
      done
  
      (( allblack == 0 || exhausted == 1 )) && break
      n=$(( n + BATCH ))               # whole batch was black, keep going
    done
  
    if (( first == 0 )); then
      die "$f: no non-black frame found (checked $n frames) — skipping"
      rm -rf -- "$dir"
      continue
    fi
  
    info "first non-black frame: $first ($(( first - 1 )) dropped)"
  
    if (( first == 1 && REBUILD_ALWAYS == 0 )); then
      info "no leading black frames — leaving $f untouched"
      rm -rf -- "$dir"
      continue
    fi
  
    # ---- unframify: extract the rest, then rebuild -------------------------
    info "extracting remaining frames..."
    extract "$f" "$dir" $(( first - 1 ))
  
    # seconds of video that were cut, used to re-align the audio
    offset=$(ffprobe -v error -select_streams v:0 \
               -show_entries stream=r_frame_rate -of csv=p=0 "$f" \
             | awk -F/ -v k=$(( first - 1 )) '{printf "%.6f", k / ($1 / ($2 ? $2 : 1))}')
    [[ -z $offset ]] && offset=0
  
    info "rebuilding -> ${dir}_rebuilt.mp4  (audio offset ${offset}s)"
  
    if (( KEEP_AUDIO )) && ffprobe -v error -select_streams a:0 \
          -show_entries stream=index -of csv=p=0 "$f" | grep -q .; then
      ffmpeg -v warning -stats -y \
        -framerate "$fps" -start_number $first -i "$dir/$FMT" \
        -ss "$offset" -i "$f" \
        -map 0:v:0 -map 1:a:0 -shortest \
        -c:v libx264 -crf $CRF -pix_fmt yuv420p -c:a aac -b:a 192k \
        "${dir}_rebuilt.mp4"
    else
      ffmpeg -v warning -stats -y \
        -framerate "$fps" -start_number $first -i "$dir/$FMT" \
        -c:v libx264 -crf $CRF -pix_fmt yuv420p \
        "${dir}_rebuilt.mp4"
    fi
  
    rm -rf -- "$dir"
    info "done: ${dir}_rebuilt.mp4"
  done
}
_frame_scan(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # _frame_scan <dir>  — populate _fs_ext/_fs_pad/_fs_first/_fs_last/_fs_count
    # Reads the extension, zero-padding and index range off whatever is on disk,
    # so dirs numbered frame_000008.jpg upward work as well as frame_0001.jpg.
    # ---------------------------------------------------------------------------   
  }
  emulate -L zsh
  setopt local_options null_glob
  local d=${1%/}
  local -a f
  f=( $d/frame_<->.(jpg|jpeg|png|JPG|JPEG|PNG)(N.n) )
  (( ${#f} )) || { print -u2 -- "!! no frame_<num>.<jpg|png> files in $d"; return 1 }
  typeset -g _fs_ext=${f[-1]:e}
  local nfirst=${${f[1]:t:r}#frame_}
  local nlast=${${f[-1]:t:r}#frame_}
  typeset -g _fs_pad=${#nlast}
  typeset -g _fs_first=$(( 10#$nfirst ))
  typeset -g _fs_last=$(( 10#$nlast ))
  typeset -g _fs_count=${#f}
  # contiguous == safe to hand ffmpeg a %0Nd sequence in one pass
  typeset -g _fs_contig=$(( _fs_count == _fs_last - _fs_first + 1 ))
  return 0
}
frame_query(){ frame_search "$@" ; }
frame_search(){
  emulate -L zsh
  setopt local_options extended_glob null_glob
  local mode="" raw="" dir_raw="" file_raw=""
  local -a patterns=() dir_patterns=() file_patterns=()
  local -a dirs=() files=()
  local pat d f
  local matched=0 failed=0
  comment(){
    :
    # ---------------------------------------------------------------------------
    # frame_search
    #
    # Gets dimensions from:
    #
    #   1. DIRECTORIES
    #      Finds the LOWEST-numbered frame_<N>.<ext> inside each matched
    #      directory, then sends that frame to get_dims.
    #
    #        shot/
    #          frame_000008.png
    #          frame_000009.png
    #          frame_000010.png
    #
    #        → get_dims "shot/frame_000008.png"
    #
    #   2. FILES
    #      Sends matching media files directly to get_dims. Therefore anything
    #      get_dims understands can also be queried here:
    #
    #        mp4 m4v mov webm mkv avi
    #        gif avif webp apng
    #        png pnj jpg jpeg
    #
    #   3. BOTH
    #      Searches directories and ordinary media files in the same call.
    #
    # Direct usage:
    #   frame_search video.mp4
    #   frame_search frames_dir
    #   frame_search -d '*'
    #   frame_search -d 'shot_* | clip_*'
    #   frame_search -f '*.mp4'
    #   frame_search -f '*.(mp4|mov|m4v)'
    #   frame_search -f '*.mp4 | *.gif'
    #   frame_search -b '*'
    #
    # With no arguments, frame_search becomes interactive:
    #   → asks directories / files / both
    #   → asks which glob pattern(s) to search
    #
    # Separate alternatives with:
    #   |
    #
    # Example:
    #   *.mp4 | *.mov | *.gif
    # ---------------------------------------------------------------------------
  }
  _frame_search_split(){
    local raw="$1"
    local p
    local -a split
    split=( "${(@s:|:)raw}" )
    for p in "${split[@]}"; do
      p="${p##[[:space:]]##}"
      p="${p%%[[:space:]]##}"
      [[ -n "$p" ]] && patterns+=("$p")
    done
  }
  _frame_search_collect_dirs(){
    local pat
    local -a hits
    for pat in "$@"; do
      hits=()
      if [[ -d "$pat" ]]; then
        hits=("$pat")
      else
        hits=( ${~pat}(N/) )
      fi
      dirs+=("${hits[@]}")
    done
  }
  _frame_search_collect_files(){
    local pat
    local -a hits
    for pat in "$@"; do
      hits=()
      if [[ -f "$pat" ]]; then
        hits=("$pat")
      else
        hits=( ${~pat}(N.) )
      fi
      files+=("${hits[@]}")
    done
  }
  _frame_search_dir(){
    local d="${1%/}"
    local -a frame=(
      "$d"/frame_<->.(png|pnj|jpg|jpeg|webp|avif|gif|apng|PNG|PNJ|JPG|JPEG|WEBP|AVIF|GIF|APNG)(N.n)
    )
    if (( ! ${#frame} )); then
      print -u2 -- "${c1}frame_search:${c21} no frame_<N> media found in $d${c0}"
      return 1
    fi
    printf "${c12}\$d: ${c20}$d${c12}" && get_dims "${frame[1]}"
    
  }
  _frame_search_file(){
    local f="$1"
    printf "${c12}\$f: ${c21}%s${c0}\n" "$f"
    get_dims "$f"
  }
  _frame_search_interactive(){
    echo "${c0}What would you like to search?
  ${c12}A. ${c21}Directories
  ${c12}B. ${c21}Files
  ${c12}C. ${c21}Both${c0}"
    local choice
    read -r "choice?Selection: "
    case "${choice:l}" in
      a|d|dir|dirs|directory|directories)
        mode="d"
        ;;
      b|f|file|files)
        mode="f"
        ;;
      c|both)
        mode="b"
        ;;
      *)
        print -u2 -- "frame_search: unknown selection '$choice'"
        return 1
        ;;
    esac
    if [[ "$mode" == d ]]; then
      echo "${c12}Directory pattern(s)${c21}
  Examples:
    *
    shot_*
    shot_* | clip_*${c0}"
      read -r "dir_raw?Pattern [*]: "
      dir_raw="${dir_raw:-*}"
    elif [[ "$mode" == f ]]; then
      echo "${c12}File/media pattern(s)${c21}
  Examples:
    *.mp4
    *.(mp4|mov|m4v)
    *.mp4 | *.gif | *.webp${c0}"
      read -r "file_raw?Pattern [all supported media]: "
      file_raw="${file_raw:-*.(mp4|m4v|mov|webm|mkv|avi|gif|avif|webp|apng|png|pnj|jpg|jpeg)}"
    else
      echo "${c12}Directory pattern(s)${c21}
  Examples:
    *
    shot_*
    shot_* | clip_*${c0}"
      read -r "dir_raw?Directory pattern [*]: "
      dir_raw="${dir_raw:-*}"
      echo "${c12}File/media pattern(s)${c21}
  Examples:
    *.mp4
    *.(mp4|mov|m4v)
    *.mp4 | *.gif | *.webp${c0}"
      read -r "file_raw?File pattern [all supported media]: "
      file_raw="${file_raw:-*.(mp4|m4v|mov|webm|mkv|avi|gif|avif|webp|apng|png|pnj|jpg|jpeg)}"
    fi
  }
  _frame_search_args(){
    if (( $# == 0 )); then
      _frame_search_interactive || return 1
      return 0
    fi
    case "$1" in
      -d|--dir|--dirs|--directories)
        mode="d"
        shift
        ;;
      -f|--file|--files)
        mode="f"
        shift
        ;;
      -b|--both)
        mode="b"
        shift
        ;;
      *)
        # No explicit flag:
        # allow frame_search foo.mp4 / frame_search foo_dir / quoted globs.
        mode="b"
        ;;
    esac
    if (( $# == 0 )); then
      if [[ "$mode" == d ]]; then
        read -r "dir_raw?Directory pattern [*]: "
        dir_raw="${dir_raw:-*}"
      elif [[ "$mode" == f ]]; then
        read -r "file_raw?File pattern [all supported media]: "
        file_raw="${file_raw:-*.(mp4|m4v|mov|webm|mkv|avi|gif|avif|webp|apng|png|pnj|jpg|jpeg)}"
      else
        _frame_search_interactive || return 1
      fi
      return 0
    fi
    # If argv already contains expanded paths, retain each argument individually.
    # If one argument contains "|" it is parsed count()-style below.
    if (( $# == 1 )) && [[ "$1" == *'|'* ]]; then
      raw="$1"
    else
      patterns=("$@")
    fi
  }
  _frame_search_prepare(){
    if [[ "$mode" == d ]]; then
      if [[ -n "$dir_raw" ]]; then
        patterns=()
        _frame_search_split "$dir_raw"
        dir_patterns=("${patterns[@]}")
      elif (( ${#patterns} )); then
        dir_patterns=("${patterns[@]}")
      elif [[ -n "$raw" ]]; then
        patterns=()
        _frame_search_split "$raw"
        dir_patterns=("${patterns[@]}")
      fi
      _frame_search_collect_dirs "${dir_patterns[@]}"
    elif [[ "$mode" == f ]]; then
      if [[ -n "$file_raw" ]]; then
        patterns=()
        _frame_search_split "$file_raw"
        file_patterns=("${patterns[@]}")
      elif (( ${#patterns} )); then
        file_patterns=("${patterns[@]}")
      elif [[ -n "$raw" ]]; then
        patterns=()
        _frame_search_split "$raw"
        file_patterns=("${patterns[@]}")
      fi
      _frame_search_collect_files "${file_patterns[@]}"
    else
      if [[ -n "$dir_raw" || -n "$file_raw" ]]; then
        patterns=()
        _frame_search_split "${dir_raw:-*}"
        dir_patterns=("${patterns[@]}")
        patterns=()
        _frame_search_split "${file_raw:-*.(mp4|m4v|mov|webm|mkv|avi|gif|avif|webp|apng|png|pnj|jpg|jpeg)}"
        file_patterns=("${patterns[@]}")
      elif [[ -n "$raw" ]]; then
        patterns=()
        _frame_search_split "$raw"
        dir_patterns=("${patterns[@]}")
        file_patterns=("${patterns[@]}")
      else
        dir_patterns=("${patterns[@]}")
        file_patterns=("${patterns[@]}")
      fi
      _frame_search_collect_dirs "${dir_patterns[@]}"
      _frame_search_collect_files "${file_patterns[@]}"
    fi
  }
  _frame_search_exec(){
    for d in "${dirs[@]}"; do
      (( matched++ ))
      _frame_search_dir "$d" || (( failed++ ))
    done
    for f in "${files[@]}"; do
      (( matched++ ))
      _frame_search_file "$f" || (( failed++ ))
    done
    if (( matched == 0 )); then
      print -u2 -- "${c1}frame_search: nothing matched${c0}"
      return 1
    fi
  }
  main_exec(){
    _frame_search_args "$@" || return 1
    _frame_search_prepare
    _frame_search_exec
  }
  main_exec "$@"
}
framify(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # framify [media]
    #   Extracts every frame to <name>/frame_%06d.<ext>  (6-pad, matching
    #   _frame_scan / unframify / boomerframe / ch_dims).
    #     mp4 mov m4v webm mkv avi | gif | avif | webp | apng png jpg jpeg pnj
    #   Extension defaults to jpg for video and jpeg sources, png for everything
    #   else, so palette/lossless originals don't take a needless generation.
    #   Animated webp goes through anim_dump — ffmpeg cannot decode it at all.
    #
    #   FRAMIFY_EXT=jpg|png   force the frame format
    #   FRAMIFY_Q=1           jpeg -qscale:v (1 = best)
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local vid=$1
  [[ -z $vid ]] && read "vid?entire vid/media filename: "
  [[ -z $vid ]] && { print -u2 "!! nothing given"; return 1 }
  [[ $vid == -* ]] && vid="./$vid"
  [[ -f $vid ]] || { print -u2 "!! no such file: $vid"; return 1 }
  local sext=${(L)${vid:e}} ext
  case $sext in
    (mov|m4v|webm|mkv|avi) kind=video; ext=jpg ;;
    (mp4|gif|avif|webp|apng|png|pnj)        ext=png ;;
    (*) print -u2 "!! unsupported input: $vid"; return 1 ;;
  esac
  ext=${FRAMIFY_EXT:-$ext}
  local outd=${vid:r}
  local -a have
  have=( $outd/frame_<->.*(N) )
  if (( ${#have} )); then
    print -u2 "!! $outd already holds ${#have} frame(s) — move or clear it first"
    return 1
  fi
  mkdir -p "$outd" || return 1
  local -a qargs
  [[ $ext == (jpg|jpeg) ]] && qargs=(-qscale:v ${FRAMIFY_Q:-1})
  local -a mapargs
  local vidx
  vidx=$(_vstream "$vid") && mapargs=( -map "0:${vidx}" )
  print ":: $vid -> $outd/frame_%06d.$ext"
  if ! ffmpeg -v error -y -i "$vid" $mapargs $qargs "$outd/frame_%06d.$ext" 2>/dev/null; then
    if [[ $sext == webp ]] && (( $+commands[anim_dump] )); then
      print ":: ffmpeg can't decode animated webp — using anim_dump"
      rm -f -- $outd/frame_<->.*(N)
      anim_dump -folder "$outd" "$vid" >/dev/null 2>&1 || {
        print -u2 "!! anim_dump failed on $vid"; rmdir "$outd" 2>/dev/null; return 1 }
      local n=0 g
      for g in $outd/dump_<->.png(N.n); do
        n=$(( n + 1 ))
        mv "$g" "$(printf "%s/frame_%06d.png" "$outd" $n)" || return 1
      done
      (( n )) || { print -u2 "!! anim_dump produced no frames"; rmdir "$outd" 2>/dev/null; return 1 }
    else
      print -u2 "!! couldn't extract frames from $vid"
      rm -f -- $outd/frame_<->.*(N); rmdir "$outd" 2>/dev/null
      return 1
    fi
  fi
  have=( $outd/frame_<->.*(N) )
  (( ${#have} )) || { print -u2 "!! no frames produced"; rmdir "$outd" 2>/dev/null; return 1 }
  print ":: done: ${#have} frames in $outd"
}
get_dims(){
  _get_dims_comments(){
    # Lists matching media files with their pixel dimensions.
    #   get_dims *.mp4
    #   get_dims *.(mp4|m4v|mov|jpg|jpeg|png|pnj|webp|gif|gifv|avif)
    #   get_dims                           # everything in $PWD
    #   get_dims '*.mp4'                   # quoted: pattern expanded inside the function
    # ffprobe sniffs content, so blend/chext-renamed media still reports correctly;
    # sips is the fallback for stills ffprobe can't decode. Symlinks are skipped.
  }
  emulate -L zsh
  setopt local_options extended_glob
  local -a files=() dims=() unmatched=()
  local maxname=0 maxdim=0 failed=0
  local c1="${c12}" c2="${c21}" c0="${c0}"
  _get_dims_probe(){
    # One file -> WxH on stdout, rc 1 if it isn't decodable media.
    emulate -L zsh
    local file=$1 out w h
    if (( $+commands[ffprobe] )); then
      local spec=v:0 pick
      pick=$(_vstream "$file") && spec=$pick
      out=$(ffprobe -v error -select_streams $spec -show_entries stream=width,height \
              -of csv=p=0:s=x -i "$file" 2>/dev/null)
      out=${out%%$'\n'*}; out=${out%%,*}
      # animated webp makes ffprobe print 0x0 and still exit 0 — not a real answer
      [[ $out == <->x<-> && $out != 0x0 ]] && { print -r -- "$out"; return 0 }
    fi
    out=$(_get_dims_webp "$file") && { print -r -- "$out"; return 0 }
    if (( $+commands[sips] )); then
      out=$(sips -g pixelWidth -g pixelHeight "$file" 2>/dev/null)
      w=${${(M)${(f)out}:#*pixelWidth:*}##*: }
      h=${${(M)${(f)out}:#*pixelHeight:*}##*: }
      [[ $w == <-> && $h == <-> ]] && { print -r -- "${w}x${h}"; return 0 }
    fi
    return 1
  }
  _get_dims_webp(){
    # WxH straight out of the RIFF header — no ffmpeg, no sips, no libwebp.
    # VP8X = animated/extended, "VP8 " = lossy, VP8L = lossless.
    # Indices are 1-based because that's how od hands back the byte list.
    emulate -L zsh
    local file=$1
    local -a b
    b=( ${(f)"$(od -An -tu1 -N32 -v -- "$file" 2>/dev/null | tr -s ' ' '\n')"} )
    b=( ${b:#} )
    (( ${#b} >= 30 )) || return 1
    (( b[1]==82  && b[2]==73  && b[3]==70  && b[4]==70  )) || return 1   # RIFF
    (( b[9]==87  && b[10]==69 && b[11]==66 && b[12]==80 )) || return 1   # WEBP
    local w h v
    if (( b[13]==86 && b[14]==80 && b[15]==56 && b[16]==88 )); then      # VP8X
      (( w = b[25] + b[26]*256 + b[27]*65536 + 1 ))
      (( h = b[28] + b[29]*256 + b[30]*65536 + 1 ))
    elif (( b[13]==86 && b[14]==80 && b[15]==56 && b[16]==32 )); then    # "VP8 "
      (( w = ((b[27] + b[28]*256) & 16383) ))
      (( h = ((b[29] + b[30]*256) & 16383) ))
    elif (( b[13]==86 && b[14]==80 && b[15]==56 && b[16]==76 )); then    # VP8L
      (( v = b[22] + b[23]*256 + b[24]*65536 + b[25]*16777216 ))
      (( w = (v & 16383) + 1 ))
      (( h = ((v / 16384) & 16383) + 1 ))
    else
      return 1
    fi
    (( w > 0 && h > 0 )) || return 1
    print -r -- "${w}x${h}"
  }
  _get_dims_collect(){
    # Argv is normally already glob-expanded by the shell; anything that isn't an
    # existing path is re-expanded here, so quoted patterns and `noglob get_dims`
    # both work and a no-match is a message rather than a zsh error.
    (( $# )) || set -- '*'
    local a f
    local -a hits keep=()
    for a in "$@"; do
      if [[ -e $a ]]; then hits=( "$a" ); else hits=( ${~a}(N) ); fi
      (( ${#hits} )) || { unmatched+=( "$a" ); continue }
      files+=( "${hits[@]}" )
    done
    files=( ${(o)${(u)files}} )                                 # de-dup overlaps, then sort
    for f in $files; do [[ -f $f && ! -L $f ]] && keep+=( "$f" ); done
    files=( "${keep[@]}" )
    (( ${#files} )) || { print -r -- "${c1}get_dims: nothing matched:${c0} $*"; return 1 }
    return 0
  }
  _get_dims_measure(){
    # Probe every file once, recording the widths needed to align the columns.
    local f d
    for f in "${files[@]}"; do
      d=$(_get_dims_probe "$f") || d="--"
      dims+=( "$d" )
      (( ${#f:t} > maxname )) && maxname=${#f:t}
      (( ${#d} > maxdim ))    && maxdim=${#d}
    done
    return 0
  }
  _get_dims_report(){
    # Aligned listing, then a one-line summary. rc 1 if anything failed to probe.
    local n f d
    for (( n = 1; n <= ${#files}; n++ )); do
      f=${files[n]}; d=${dims[n]}
      if [[ $d == "--" ]]; then
        (( failed++ ))
        printf '  %s%-*s%s  %s\n' "$c1" $maxname "${f:t}" "$c2" 'no dimensions (not media?)'
      else
        printf '  %s%-*s%s  %s%*s%s\n' "$c1" $maxname "${f:t}" "$c2" "$c2" $maxdim "$d" "${c0}"
      fi
    done
    printf '%s' "${c0}"
    (( ${#unmatched} )) && print -u2 -r -- "get_dims: no match for: ${(j:, :)unmatched}"
    (( failed == 0 ))
  }
  main_exec(){
    _get_dims_collect "$@" && _get_dims_measure && _get_dims_report
  }
  main_exec "$@"
}
get_fps(){
  emulate -L zsh
  setopt local_options null_glob
  local c12="${c12}" c22="${c22}" c0="${c0}"
  local f fps
  for f in "$@"; do
    fps=$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate \
            -of csv=p=0 "$f" 2>/dev/null | awk -F/ '$1 && $2 { printf "%.2f", $1/$2 }')
    printf "${c12}\$d: ${c22}${f:h}${c0} | ${c12}\$f: ${c22}%s${c0} | ${c12}FPS: ${c22}%s${c0}\n" "${f:t}" "${fps:---}"
  done
}
gif(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # gif [dir|media] [fps]  -> <name>.gif
    #   Same front-end as webp.  GIF stores delays in CENTIseconds, so the rate
    #   is snapped to a whole-cs period (30fps -> 100/3) — otherwise frames
    #   alternate 3cs/4cs and the loop visibly stutters.  Anything under 2cs is
    #   clamped to 10cs by browsers, so the snap floors at 2cs (50fps).
    #   A per-frame palette (stats_mode=diff) plus gifsicle -O3 --lossy halves
    #   the size (92K -> 48K) and decodes faster (37ms -> 24ms for 90 frames).
    #   GIF_COLORS=256  GIF_DITHER=bayer:bayer_scale=5  GIF_LOSSY=60 (0 = off)
    #   GIF_SNAP=1  GIF_KEEP_FRAMES=1
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  _anim_resolve "$1" || return 1
  _anim_src "${_ar_src:-$_ar_dir}" "$2" || return 1
  local dir=$_as_dir fps=$_as_fps clean=$_as_clean src=$_as_src
  (( ${GIF_SNAP:-1} )) && fps=$(_anim_snap "$fps" 10)
  _frame_scan "$dir" || { (( clean )) && rm -rf "$dir"; return 1 }
  (( _fs_contig )) || {
    print -u2 "!! frame numbering has gaps — ffmpeg stops at the first hole"
    (( clean )) && rm -rf "$dir"; return 1 }
  local iw ih
  IFS=, read -r iw ih <<< "$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
        -of csv=p=0 "$(printf "%s/frame_%0${_fs_pad}d.%s" "$dir" $_fs_first "$_fs_ext")")"
  local out="${dir}.gif"
  [[ $dir == "." ]] && out="${PWD:t}.gif"
  [[ -n $src && $out -ef $src ]] && out="${dir}_new.gif"
  print ":: $dir: $_fs_count frames ${iw}x${ih} @ ${fps}fps -> $out"
  ffmpeg -v warning -stats -y -framerate "$fps" -start_number $_fs_first \
    -i "$dir/frame_%0${_fs_pad}d.$_fs_ext" \
    -filter_complex "split[a][b];[a]palettegen=stats_mode=diff:max_colors=${GIF_COLORS:-256}[p];[b][p]paletteuse=dither=${GIF_DITHER:-bayer:bayer_scale=5}:diff_mode=rectangle" \
    -loop ${GIF_LOOP:-0} "$out"
  local rc=$?
  (( clean && ! ${GIF_KEEP_FRAMES:-0} )) && rm -rf "$dir"
  (( rc == 0 )) || return $rc
  if (( $+commands[gifsicle] )); then
    local before=$(du -h -- "$out" | cut -f1)
    local -a lossy
    (( ${GIF_LOSSY:-0} )) && lossy=( --lossy=${GIF_LOSSY:-60} )
    gifsicle -O3 $lossy -b "$out" 2>/dev/null && \
      print ":: gifsicle -O3 ${lossy}: $before -> $(du -h -- "$out" | cut -f1)"
  fi
  print ":: done: $out ($(du -h -- "$out" | cut -f1))"
}
gif_info(){
  comment(){
    : 
    # accepts gif_info "$@"
    # accepts $f
    # accepts for f in *.gif(N); do gif_info $f; done
  }
  emulate -L zsh
  setopt local_options null_glob
  local f cs fps dur
  local -a d u
  for f in "$@"; do
    [[ -f $f ]] || { printf "${c1}  no such file: %s${c0}\n" "$f"; continue }
    d=( ${(f)"$(gifsicle --info "$f" 2>/dev/null | sed -n 's/.*delay \([0-9.]*\)s.*/\1/p')"} )
    u=( ${(onu)d} )
    if (( ${#d} == 0 )); then
      printf "${c1}  no frame delays — not a gif, or gifsicle not installed${c0}\n"
      continue
    fi
    cs=$(printf '%s\n' "${u[@]}" | awk '{printf "%s%.0f", (NR>1 ? "," : ""), $1*100}')
    dur=$(printf '%s\n' "${d[@]}" | awk '{t+=$1} END{printf "%.2fs", t}')
    if (( ${#u} == 1 )); then
      fps=$(awk -v s="${u[1]}" 'BEGIN{printf "%.2f", (s>0 ? 1/s : 0)}')
    else
      fps="varies"
    fi
    printf "${c0}\${f} = ${c12}\${f:h}${c0}/${c0}${c7}\${f:t}\n" 
    printf "${c0}\${f} = ${c12}${f:h}" && printf "${c0}/" && printf "${c7}${f:t}\n"
    comment(){
      :
      # printf "${c0}\${f}: " && printf "${c12}${f:h}" && printf "${c0}] - [" && printf "${c7}${f:t}\n"
      # printf "${c12}\${f:h}: ${c21}${f:h}\n"
      # printf "${c7}\${f:t}: ${c21}${f:t}\n"
      # printf "${c15}\${f:h}: ${c21}${f:h}\n"
      # printf "${c15}\${f:r}: ${c21}${f:r}\n"
      # printf "${c15}\${f:e}: ${c21}${f:e}\n"      
    }
    printf "${c0}  FPS: ${c12}%s (@ %s cs)\n" "$fps" "$cs"
    printf "${c0}  Frames: ${c12}%s (%s)\n${c0}" "${#d}" "$dur"
  done
}
gifdir_reorg(){
  _show_colors
  z="${c0}"; y="${c12}"; x="${c21}"; w="${c20}"; v="${c4}"; u"${c2}"; 
  for d in *(/); do
    f="$d/${d}_1.gif"
    comment(){
      :
#     printf "\n${y}\$d contains \$f\!" 
#     printf "\n  ${y}\${f}:   ${x}${f}"
#     printf "\n  ${y}\$d:     ${x}$d"
#     printf "\n  ${y}\${f:h}: ${x}${f:h}"
#     printf "\n  ${y}\${f:t}: ${x}${f:t}"
#     printf "\n  ${y}\${f:r}: ${x}${f:r}\n"
#     printf "${z}\${f:h}${w} PLUS "
    }
    n_gif_loop(){
      for f in $d/*.jpg(N); do
        new_gpa="No_Gifs"; new_dad="${new_gpa}/${f:h}"; new_kid="${new_dad}/${f}"
        mkdir -p $new_gpa $new_dad
        printf "${y}Variable derrivation:                                       Other interesting expansions:${x}\n  ${x}new_gpa=${w}\"Has_Gifs             ${x}\${f:t}: ${w}${f:t}\n  ${x}new_dad=${w}\"\${new_gpa}/\${f:h}\"                                       ${x}\${\${f:t}##*_}: ${w}${${f:t}##*_}\n  ${x}_suffix=${w}\"\${\${f:t}##*_}\"                                            ${x}\${\${f:t}#*_}: ${w}${${f:t}#*_}\n  ${x}new_kid=${w}\"Has_Gifs/\${f:t}/\${\${f:t}##*_}\"                             ${x}\${\${f:t:r}##*_}: ${w}${${f:t:r}##*_}\n${v}∴ new_kid=\"\${new_dad}/\${_suffix}\n${z}Moving \$f ⮕  ${v}\$new_kid        ${w}(${new_kid})${z}\n\n"
        # printf "\n${y}\${____REPLACE____}: ${x}${____REPLACE____}"
        # printf "\n${z}Variable definitions listed here:\n  " && printf "${x}new_gpa=${w}" && printf '"Has_Gifs"\n' && printf "${x}new_dad=${w}" && printf '"${new_gpa}/${f:h}"\n' && printf "${x}suffix=${w}" && printf '"${${f:t}##*_}"\n' && printf "${x}{new_kid}=${w}" && printf '"${new_dad}/${_suffix}"\n'
        mv $f ${new_kid}
      done
    }
    y_gif_loop(){
      comment(){
        :
#       # alternatives for f in ...
#         # $d/*_<->.pdf(N); do
#         # or
#         # setopt extendedglob 
#         # $d/*_[0-9]#.pdf(N); do
#         # or 
#         # $d/*_[0-9]+.gif(N); do 
#         # or
#         # $d/232391031-cc72d5d0ea54044ee1ccfc06f124f07e_24.gif(N); do
      }
      for f in $d/*.jpg(N); do
        comment(){
          :
#         # alternatives for f in ...
#         # $d/*_<->.pdf(N); do
#         # or
#         # setopt extendedglob 
#         # $d/*_[0-9]#.pdf(N); do
#         # or 
#         # $d/*_[0-9]+.gif(N); do 
#         # or
#         # $d/232391031-cc72d5d0ea54044ee1ccfc06f124f07e_24.gif(N); do
        }
        new_gpa="Has_Gifs"; new_dad="${new_gpa}/${f:h}"; suffix="${${f:t}##*_}"; new_kid="${new_dad}/${suffix}"
        printf "${y}Variable derrivation:                                       Other interesting expansions:${x}\n  ${x}new_gpa=${w}\"Has_Gifs             ${x}\${f:t}: ${w}${f:t}\n  ${x}new_dad=${w}\"\${new_gpa}/\${f:h}\"                                       ${x}\${\${f:t}##*_}: ${w}${${f:t}##*_}\n  ${x}_suffix=${w}\"\${\${f:t}##*_}\"                                            ${x}\${\${f:t}#*_}: ${w}${${f:t}#*_}\n  ${x}new_kid=${w}\"Has_Gifs/\${f:t}/\${\${f:t}##*_}\"                             ${x}\${\${f:t:r}##*_}: ${w}${${f:t:r}##*_}\n\n${v}∴ new_kid=\"\${new_dad}/\${_suffix}\n${z}Moving \$f ⮕  \$new_kid        ${w}(${new_kid})${z}\n\n"
        printf "${y}Variable derrivation:                                       Other interesting expansions:${x}\n  ${x}new_gpa=${w}\"Has_Gifs             ${x}\${f:t}: ${w}${f:t}\n  ${x}new_dad=${w}\"\${new_gpa}/\${f:h}\"                                       ${x}\${\${f:t}##*_}: ${w}${${f:t}##*_}\n  ${x}_suffix=${w}\"\${\${f:t}##*_}\"                                            ${x}\${\${f:t}#*_}: ${w}${${f:t}#*_}\n  ${x}new_kid=${w}\"Has_Gifs/\${f:t}/\${\${f:t}##*_}\"                             ${x}\${\${f:t:r}##*_}: ${w}${${f:t:r}##*_}\n\n${v}∴ new_kid=\"\${new_dad}/\${_suffix}\n${z}Moving \$f ⮕  \$new_kid        ${w}(${new_kid})${z}\n\n"
        # printf "\n${y}\${____REPLACE____}: ${x}${____REPLACE____}"
        # printf "\n${z}Variable definitions listed here:\n  " && printf "${x}new_gpa=${w}" && printf '"Has_Gifs"\n' && printf "${x}new_dad=${w}" && printf '"${new_gpa}/${f:h}"\n' && printf "${x}suffix=${w}" && printf '"${${f:t}##*_}"\n' && printf "${x}{new_kid}=${w}" && printf '"${new_dad}/${_suffix}"\n'
        mv $f ${new_dad}
      done
    }
    if [[ ! -f "$f" ]]; then n_gif_loop; fi
    if [[ -f "$f" ]]; then y_gif_loop; fi
  done
  echo "${z}Zz\n${y}Yy\n${x}Xx\n${w}Ww\n${v}Vv\n${u}Uu"
}
_giffle(){
  comment(){
    :
    # _giffle "$@"
    # ---------------------------------------------------------------------------
    # giffle — drain a frames dir into size-targeted GIF batches, and undo it
    #   _giffle [verb] [dir ...]
    #   verbs (first arg, optional):
    #     giffle | batch     batch the frames dir(s) into gifs
    #     ungiffle | undo    move every batch dir's frames back into <dir>
    #     predict | dry      print the plan, move nothing, encode nothing
    #     stats              what the history log has learned
    #     collect | gifs     file finished gifs into <dir>/Gifs/
    #     menu               pick an action interactively
    #     help
    #   no verb, no dirs  -> the menu
    #   no verb, dirs     -> asks ONCE which action, then applies it to all
    #   verb, no dirs     -> prompts for one dir
    #   verb, many dirs   -> runs on each in turn:   _giffle giffle *(/)
    #   Skipping the menu is just giving it a verb:
    #     _giffle giffle shot1
    #     _giffle giffle *(/)
    #   or source the file once (source ./giffle.zsh help) and call giffle /
    #   ungiffle / _gb stats directly — one dir each.
    # FOUR PARTS
    #   _gb          shared utilities, dispatched on a leading op word
    #   giffle       one dir -> gifs        (probe, predict, batch, encode, log)
    #   ungiffle     one dir -> undone      (-c files the gifs instead)
    #   giffle_menu  verbs, the action picker, and the multi-dir sweep
    #   Helpers used by only one of those live INSIDE it, nested + main_exec.
    #   Note zsh makes nested definitions global once the outer function runs,
    #   so _g_encode and friends will exist in your shell afterwards — the _g_
    #   prefix is there to keep that from colliding with anything.
    # HOW A BATCH WORKS
    #   1. predict how many frames make a ~GB_TARGET_MB gif, from a coefficient
    #      learned off the history log (this dir first, then global, then a guess)
    #   2. MOVE that many frames out of <dir> into <dir>/<base>_N/, original
    #      names kept; a hidden .seq/ of relative symlinks gives ffmpeg the
    #      contiguous frame_%06d run it needs
    #   3. encode, measure, move frames in or out until the gif lands in
    #      [GB_MIN_MB, GB_MAX_MB] as close under target as it can
    #   4. write <dir>/<base>_N.gif, log the result, loop
    #   5. stop when <dir> has no loose frames left
    #   The frames MOVE, so the loop condition is just "any frames left in the
    #   parent" — it cannot drift out of sync with the disk, and an interrupted
    #   run resumes exactly where it stopped. ungiffle puts it all back.
    # LOGS
    #   forever :  $GB_LOG_DIR/history.tsv   (one row per finished batch)
    #   per run :  $GB_LOG_DIR/runs/<stamp>_<base>.log
    # OTHER TUNABLES (the size knobs are the typeset block below)
    #   old → #   GB_COLORS=256    GB_DITHER=bayer:bayer_scale=5   GB_LOSSY=60
    #   new → #   GB_COLORS=256    GB_DITHER=sierra2_4a            GB_LOSSY=20
    #   GB_MAX_ATTEMPTS=5   GB_OUT_DIR=path   GB_GIF_DIR=path
    #   GB_K_DEFAULT=220000    bytes per frame per megapixel, cold-start guess
    #   GB_HISTORY_WINDOW=40   how many past rows feed the median
    #   GB_DRYRUN=1            predict only
    #   GB_UNDO_GIFS=delete|keep   answer ungiffle's prompt without asking
    #   There is no copy mode: the batch dir holds the ONLY copy of its frames.
    #   To keep the originals, cp -R the dir before running.
    # ---------------------------------------------------------------------------
  }
  # ── the size knobs ─────────────────────────────────────────────────────────
  # Edit these, or override per run:  GB_TARGET_MB=12 _giffle giffle <dir>
  typeset -g GB_TARGET_MB=${GB_TARGET_MB:-45}       # aim for this
  typeset -g GB_MAX_MB=${GB_MAX_MB:-50}          # never accept above this
  typeset -g GB_MIN_MB=${GB_MIN_MB:-35}          # under this is only kept as a tail
  typeset -g GB_FPS=${GB_FPS:-auto}    # auto | 30 | 15 | 10
                                       # auto = probe a sibling video, else 30.
    # Rate changes DURATION, not size: same frames, same bytes — decimate 
    # the dir for fewer. GIF rounds to whole centiseconds, so 15 -> 100/7
    # (14.29) and 30 -> 100/3 (33.33).
  typeset -g GB_COLORS=${GB_COLORS:-256}
  typeset -g GB_DITHER=${GB_DITHER:-sierra2_4a}   # was bayer:bayer_scale=5
  typeset -g GB_LOSSY=${GB_LOSSY:-20}             # this was the grain; 60 was the old default
  typeset -g GB_DITHER=${GB_DITHER:-sierra2_4a}   
  typeset -g GB_LOSSY=${GB_LOSSY:-20}             # was 60 — this was cause of grainy-ness; 
  # DURATION, not size: same frames, same bytes — decimate the dir if you want fewer.
  # GIF rounds to whole centiseconds, so 15 becomes 100/7 (14.29) and 30 becomes 100/3 (33.33).
  # ───────────────────────────────────────────────────────────────────────────
  typeset -g GB_LOG_DIR=${GB_LOG_DIR:-$HOME/.gif_batcher}
  typeset -g GB_HISTORY=${GB_HISTORY:-$GB_LOG_DIR/history.tsv}
  typeset -g GB_HDR=$'ts\tdir\tbatch\twidth\theight\tmpx\text\tfps\tcolors\tdither\tlossy\tframes\tbytes\tbpf\tk\tattempts\tstatus'
  _gb(){
    comment(){
      :
      # _gb <op> [args] — the things more than one of the three needs.
      #   say <text>         echo, and append to the run log if one is open
      #   mb <bytes>         bytes -> "12.34"
      #   bytes <file>       size in bytes
      #   dir <path>         normalise + validate a dir argument (no prompting:
      #                      a prompt inside $( ) comes back as the answer)
      #   ask [path]         prompt when empty, then dir
      #   base <dir>         the dir's own name, "." resolved
      #   isbatch <dir>      true if this is a finished <name>_<N>/ batch dir
      #   dims <image>       WxH
      #   fps <rate>         snap to a whole-centisecond delay
      #   nframes <t> <k> <mpx>   how many frames fit the target
      #   loginit            create the log dir + header
      #   log <13 fields>    append a history row, set _gb_last_k
      #   k <dir> <colors> <lossy>   prints "<k> <where it came from>"
      #   stats [dir]        print what the log has learned
    }
    emulate -L zsh
    setopt local_options null_glob
    local op=${1:-}
    (( $# )) && shift
    case $op in
      say)
        print -r -- "$@"
        [[ -n ${_gb_runlog:-} ]] && print -r -- "$@" >> "$_gb_runlog"
        return 0 ;;
      mb)
        printf '%.2f' $(( $1 / 1048576.0 ))
        return 0 ;;
      bytes)
        zmodload -F zsh/stat b:zstat 2>/dev/null
        local -a s
        zstat -A s +size "$1" 2>/dev/null || { print -r -- 0; return 1 }
        print -r -- "${s[1]}"
        return 0 ;;
      dir)
        local d=$1 q=$'\x27\x22'
        d=${${d#[$q]}%[$q]}
        d=${d## }; d=${d%% }
        d=${~d}
        [[ $d == -* ]] && d="./$d"
        d=${d%/}
        [[ -d $d ]] || { print -u2 -- "!! not a directory: $d"; return 1 }
        print -r -- "$d"
        return 0 ;;
      ask)
        local d=$1
        if [[ -z $d ]]; then
          read "d?frames dir (blank = current dir): " || return 1
          [[ -z $d ]] && d=.
        fi
        _gb dir "$d"
        return $? ;;
      base)
        [[ $1 == "." ]] && { print -r -- ${PWD:t}; return 0 }
        print -r -- ${1:t}
        return 0 ;;
      isbatch)
        comment(){
          :
          # `giffle *(/)` globs the batch dirs too, and they are full of
          # frame_*.jpg — without this a second sweep re-batches shot_1/ into
          # shot_1_1/ and buries the frames one level deeper.
        }
        local d=${1%/}
        [[ ${d:t} == *_<-> && -f "${d:h}/${d:t}.gif" ]]
        return $? ;;
      dims)
        local f=$1 out w h
        if (( $+commands[ffprobe] )); then
          out=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
                  -of csv=p=0:s=x -i "$f" 2>/dev/null)
          out=${out%%$'\n'*}; out=${out%%,*}
          [[ $out == <->x<-> && $out != 0x0 ]] && { print -r -- "$out"; return 0 }
        fi
        if (( $+commands[sips] )); then
          out=$(sips -g pixelWidth -g pixelHeight "$f" 2>/dev/null)
          w=${${(M)${(f)out}:#*pixelWidth:*}##*: }
          h=${${(M)${(f)out}:#*pixelHeight:*}##*: }
          [[ $w == <-> && $h == <-> ]] && { print -r -- "${w}x${h}"; return 0 }
        fi
        return 1 ;;
      fps)
        comment(){
          :
          # GIF delays are whole centiseconds, so 30fps becomes an alternating
          # 3cs/4cs stutter. Snap so every delay is identical. Under 2cs gets
          # clamped to 10cs by browsers, hence the floor.
        }
        local dec cs
        dec=$(awk -v f="$1" 'BEGIN{split(f,a,"/"); d=(a[2]==""?1:a[2]); printf "%.6f", a[1]/d}')
        cs=$(awk -v f="$dec" 'BEGIN{u=int(100/f+0.5); print (u<2?2:u)}')
        print -r -- "100/$cs"
        return 0 ;;
      nframes)
        comment(){
          :
          # bytes ~= frames * k * megapixels, so frames = target / (k * mpx).
        }
        awk -v t="$1" -v k="$2" -v m="$3" 'BEGIN{
              d = k * m; if (d <= 0) { print 1; exit }
              n = int(t / d); print (n < 1 ? 1 : n) }'
        return 0 ;;
      loginit)
        mkdir -p "$GB_LOG_DIR/runs" || return 1
        [[ -s $GB_HISTORY ]] || print -r -- "$GB_HDR" > "$GB_HISTORY"
        return 0 ;;
      log)
        comment(){
          :
          # log <dir> <batch> <w> <h> <ext> <fps> <colors> <dither> <lossy>
          #     <frames> <bytes> <attempts> <status>
          #   Derives bytes-per-frame and k (bytes per frame per megapixel). k is
          #   the only number the predictor reads back — it is what makes a
          #   1920x1080 dir and a 480x480 dir comparable.
        }
        local dir=$1 batch=$2 w=$3 h=$4 ext=$5 fps=$6 colors=$7 dither=$8 lossy=$9
        local frames=${10} bytes=${11} attempts=${12} st=${13}
        local mpx bpf kk ts
        mpx=$(awk -v w=$w -v h=$h 'BEGIN{printf "%.6f", w*h/1000000.0}')
        bpf=$(awk -v b=$bytes -v n=$frames 'BEGIN{printf "%.1f", (n>0? b/n : 0)}')
        kk=$(awk -v b=$bpf -v m=$mpx 'BEGIN{printf "%.1f", (m>0? b/m : 0)}')
        ts=$(date +%Y-%m-%dT%H:%M:%S)
        comment(){
          :
          # printf, NOT print -r: -r is exactly the flag that stops \t being an
          # escape, so print -r wrote the rows with literal backslash-t and
          # awk -F'\t' saw one field per line. Every lookup came back empty and
          # every run silently used the cold-start guess.
        }
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
          "$ts" "$dir" "$batch" "$w" "$h" "$mpx" "$ext" "$fps" "$colors" "$dither" \
          "$lossy" "$frames" "$bytes" "$bpf" "$kk" "$attempts" "$st" >> "$GB_HISTORY"
        typeset -g _gb_last_k=$kk
        return 0 ;;
      med)
        comment(){
          :
          # med <n> [n ...] -> the median. Used for the in-run estimate, where
          # every encode attempt is an observation worth keeping.
        }
        local -a v
        v=( ${(f)"$(print -l -- "$@" | sort -n)"} )
        (( ${#v} )) || return 1
        print -r -- "${v[$(( (${#v} + 1) / 2 ))]}"
        return 0 ;;
      k)
        comment(){
          :
          # Median k over the most recent GB_HISTORY_WINDOW rows with the SAME
          # encoder settings, narrowest evidence first:
          #   this dir  -> same source material, by far the best predictor
          #   same WxH  -> k is per-megapixel, but content at one size still
          #                behaves more like itself than like anything else
          #   global    -> anything with these encoder settings
          #   default   -> the cold-start guess
          # Median, not mean, so one pathological batch can't drag the estimate.
          # Prints "<k> <source>" on one line: a global set here would be lost,
          # since callers read this through $( ) and that is a subshell.
        }
        local dirkey=$1 colors=$2 lossy=$3 w=${4:-} h=${5:-} sc kk="" src=""
        for sc in dir dims global; do
          local -a ks
          ks=( ${(f)"$(awk -F'\t' -v dk="$dirkey" -v c="$colors" -v l="$lossy" \
                            -v sc="$sc" -v w="$w" -v h="$h" '
                NR == 1                  { next }
                $17 != "ok"              { next }
                $9  != c                 { next }
                $11 != l                 { next }
                sc == "dir"  && $2 != dk { next }
                sc == "dims" && (w == "" || $4 != w || $5 != h) { next }
                $15 + 0 <= 0             { next }
                                         { print $15 }
              ' "$GB_HISTORY" 2>/dev/null | tail -n ${GB_HISTORY_WINDOW:-40} | sort -n)"} )
          if (( ${#ks} )); then
            kk=${ks[$(( (${#ks} + 1) / 2 ))]}
            case $sc in
              dir)    src="this dir, ${#ks} row(s)" ;;
              dims)   src="${w}x${h} elsewhere, ${#ks} row(s)" ;;
              global) src="global history, ${#ks} row(s)" ;;
            esac
            break
          fi
        done
        [[ -z $kk ]] && { kk=${GB_K_DEFAULT:-220000}; src="built-in default" }
        print -r -- "$kk $src"
        return 0 ;;
      stats)
        [[ -r $GB_HISTORY ]] || { print -u2 -- "!! no history yet: $GB_HISTORY"; return 1 }
        local dirkey=""
        [[ -n $1 ]] && dirkey=${1:A}
        awk -F'\t' -v dk="$dirkey" '
          NR == 1 { printf "%-19s %-7s %6s %10s %9s %10s  %s\n",
                           "when","batch","frames","size(MB)","k","dims","dir"; next }
          dk != "" && $2 != dk { next }
          { printf "%-19s %-7s %6s %10.2f %9.0f %10s  %s\n",
                   $1, $3, $12, $13/1048576, $15, $4"x"$5, $2 }
        ' "$GB_HISTORY"
        local n kk wh
        n=$(awk -F'\t' -v dk="$dirkey" 'NR>1 && (dk=="" || $2==dk){c++} END{print c+0}' "$GB_HISTORY")
        wh=$(awk -F'\t' -v dk="$dirkey" 'NR>1 && (dk=="" || $2==dk){w=$4; h=$5} END{if(w) print w" "h}' "$GB_HISTORY")
        print -r -- ""
        print -r -- ":: $n row(s)"
        kk=$(_gb k "${dirkey:-/nowhere}" "$GB_COLORS" "$GB_LOSSY" ${=wh})
        print -r -- ":: k in use: ${kk%% *} bytes/frame/MP  (from: ${kk#* })"
        # old → kk=$(_gb k "${dirkey:-/nowhere}" "${GB_COLORS:-256}" "${GB_LOSSY:-60}")
        kk=$(_gb k "${dirkey:-/nowhere}" "$GB_COLORS" "$GB_LOSSY" ${=wh})
        print -r -- ":: k in use: ${kk%% *} bytes/frame/MP  (from: ${kk#* })"
        return 0 ;;
      *)
        print -u2 -- "_gb: unknown op: $op"
        return 2 ;;
    esac
  }
  giffle(){
    comment(){
      :
      # giffle [dir] [fps] — batch ONE dir. rc 3 means "nothing to do here",
      # which the sweep reports as a skip rather than a failure; rc 1 stays
      # reserved for something actually going wrong.
        # NOTE on variable names: zsh reserves `status` (it is an alias for $?),
      # so the per-batch outcome is `st`. Assigning to a read-only kills the
      # function mid-loop, which looks exactly like "it only did one batch".
    }
    emulate -L zsh
    setopt local_options null_glob
    _g_probe(){
      comment(){
        :
        # One representative frame, for the extension and the dimensions. Looks
        # in the parent first, then inside batch dirs — so a run interrupted
        # after everything had already moved out can still start up.
      }
      local d=${1%/}
      local -a f
      f=( $d/frame_<->.(png|jpeg|jpg|PNG|JPEG|JPG)(N.n) )
      (( ${#f} )) || f=( $d/*_<->/frame_<->.(png|jpeg|jpg|PNG|JPEG|JPG)(N.n) )
      (( ${#f} )) || { print -u2 -- "!! no frame_<num>.(png|jpeg) under $d"; return 1 }
      typeset -g _g_ext=${f[1]:e}
      typeset -g _g_frame=${f[1]}
      return 0
    }
    _g_next(){
      comment(){
        :
        # An unfinished batch (dir has frames, gif missing) wins — that is an
        # interrupted run, and its frames are already out of the parent, so
        # starting a fresh batch would strand them. Otherwise highest existing
        # <base>_<N> plus one, never restarting at 1 over finished work.
      }
      local d=$1 outdir=$2 base=$3 f n
      local -i i=1 j=0
      for f in $outdir/${base}_<->.gif(N) $d/${base}_<->(N/); do
        n=${${f:t:r}##${base}_}
        [[ $n == <-> ]] || continue
        (( n >= i )) && (( i = n + 1 ))
      done
      for (( j = 1; j < i; j++ )); do
        [[ -d $d/${base}_${j} && ! -f $outdir/${base}_${j}.gif ]] || continue
        local -a leftover
        leftover=( $d/${base}_${j}/frame_<->.*(N) )
        (( ${#leftover} )) && { print -r -- $j; return 0 }
      done
      print -r -- $i
      return 0
    }
    _g_resize(){
      comment(){
        :
        # _g_resize <parent> <bdir> <n> -> _g_have
        #   Makes <bdir> hold exactly n frames by MOVING them in from the parent
        #   or back out to it, then rebuilds <bdir>/.seq/frame_%06d.<ext> as
        #   relative symlinks for ffmpeg.
        #   Growing takes the lowest-numbered frames left in the parent;
        #   shrinking returns the highest-numbered ones in the batch. Both lists
        #   are numeric-sorted, so a batch is always a contiguous run and the
        #   parent always holds the tail.
        #   Original names are kept: the batch dir is the only copy, renumbering
        #   would destroy the record of which frames these were, and ungiffle
        #   needs them to put everything back.
      }
      local d=$1 bdir=$2
      local -i n=$3 i=0 kk=0
      mkdir -p "$bdir/.seq" || return 1
      local -a have pool
      have=( $bdir/frame_<->.$_g_ext(N.n) )
      pool=( $d/frame_<->.$_g_ext(N.n) )
      if (( ${#have} < n )); then
        local -i need=$(( n - ${#have} ))
        (( need > ${#pool} )) && need=${#pool}
        for (( i = 1; i <= need; i++ )); do
          mv "${pool[i]}" "$bdir/" || return 1
        done
      elif (( ${#have} > n )); then
        for (( i = ${#have}; i > n; i-- )); do
          mv "${have[i]}" "$d/" || return 1
        done
      fi
      have=( $bdir/frame_<->.$_g_ext(N.n) )
      rm -f $bdir/.seq/frame_<->.*(N)
      for (( i = 1; i <= ${#have}; i++ )); do
        (( kk++ ))
        ln -sf "../${have[i]:t}" "$(printf "%s/frame_%06d.%s" "$bdir/.seq" $kk "$_g_ext")" || return 1
      done
      typeset -g _g_have=${#have}
      return 0
    }
    _g_encode(){
      comment(){
        :
        # One palette per batch (stats_mode=diff wsevens the moving pixels), then
        # gifsicle -O3 --lossy. That pass roughly halves the file, so it runs
        # BEFORE the size is measured — otherwise every prediction is calibrated
        # against a number you never ship.
        # -nostdin so ffmpeg can't eat the terminal's stdin inside the loop.
      }
      local bdir=$1 out=$2 fps=$3 colors=$4 dither=$5 lossy=$6
      ffmpeg -v error -nostdin -y -framerate "$fps" -start_number 1 \
        -i "$bdir/.seq/frame_%06d.$_g_ext" \
        -filter_complex "split[a][b];[a]palettegen=stats_mode=diff:max_colors=${colors}[p];[b][p]paletteuse=dither=${dither}:diff_mode=rectangle" \
        -loop ${GB_LOOP:-0} "$out" || return 1
      if (( $+commands[gifsicle] )); then
        local -a lo
        (( lossy > 0 )) && lo=( --lossy=$lossy )
        gifsicle -O3 $lo -b "$out" 2>/dev/null
      fi
      [[ -s $out ]] || return 1
      return 0
    }
    main_exec(){
      local d fps=$2
      d=$(_gb ask "$1") || return 1
      (( $+commands[ffmpeg] )) || { print -u2 -- "!! ffmpeg not in PATH"; return 1 }
      if _gb isbatch "$d"; then
        print -u2 -- ":: $d is a finished batch dir — skipping"
        return 3
      fi
      _gb loginit || return 1
      _g_probe "$d" || return 3
      local base=$(_gb base "$d") dirkey=${d:A}
      local outdir=${GB_OUT_DIR:-$d}
      mkdir -p "$outdir" || return 1
      typeset -g _gb_runlog="$GB_LOG_DIR/runs/$(date +%Y%m%d-%H%M%S)_${base}.log"
      : > "$_gb_runlog"
      local dims iw ih mpx
      dims=$(_gb dims "$_g_frame") || {
        print -u2 -- "!! couldn't read dimensions from $_g_frame"; return 1 }
      iw=${dims%x*}; ih=${dims#*x}
      mpx=$(awk -v w=$iw -v h=$ih 'BEGIN{printf "%.6f", w*h/1000000.0}')
      comment(){
        :
        # Rate precedence: the second argument, then GB_FPS, then a sibling
        # video's native rate, then 30. GB_FPS=auto keeps the probe; any number
        # pins it and skips the probe entirely.
      }
      if [[ -z $fps ]]; then
        fps=${GB_FPS:-auto}
        if [[ $fps == auto ]]; then
          fps=""
          local sib
          for sib in $d.mp4 $d.mov $d.m4v $d.webm $d.gif $d.webp; do
            [[ -f $sib ]] || continue
            whence -w _vfps >/dev/null 2>&1 && fps=$(_vfps "$sib")
            [[ -n $fps ]] && break
          done
        fi
      fi
      [[ -z $fps ]] && fps=30
      fps=$(_gb fps "$fps")
      local colors=${GB_COLORS:-256} dither=${GB_DITHER:-sierra2_4a}
      # old → local colors=${GB_COLORS:-256} dither=${GB_DITHER:-bayer:bayer_scale=5}
      local -i lossy=${GB_LOSSY:-20}
      # old → local -i lossy=${GB_LOSSY:-60}
      local -i target=$(( GB_TARGET_MB * 1048576 ))
      local -i min_b=$(( GB_MIN_MB * 1048576 ))
      local -i max_b=$(( GB_MAX_MB * 1048576 ))
      local -i accept_lo=$(( target * 90 / 100 ))
      local -i max_attempts=${GB_MAX_ATTEMPTS:-5}
      local k k_src
      k=$(_gb k "$dirkey" "$colors" "$lossy" "$iw" "$ih")
      k_src=${k#* }; k=${k%% *}
      local -i n_pred
      n_pred=$(_gb nframes "$target" "$k" "$mpx")
      local -a pool0 pend0
      pool0=( $d/frame_<->.$_g_ext(N.n) )
      pend0=( $d/${base}_<->/frame_<->.$_g_ext(N.n) )
      local -i total0=$(( ${#pool0} + ${#pend0} ))
      _gb say ":: $d"
      _gb say "   frames      : ${#pool0} loose${pend0:+ + ${#pend0} in an unfinished batch}  (.$_g_ext)"
      _gb say "   dimensions  : ${iw}x${ih}  (${mpx} MP)"
      _gb say "   rate        : $fps  (from ${GB_FPS}, snapped to a whole-centisecond delay)"
      _gb say "   encoder     : colors=$colors dither=$dither lossy=$lossy"
      _gb say "   size window : $(_gb mb $min_b)-$(_gb mb $max_b) MB, target $(_gb mb $target) MB"
      _gb say "   k           : $k bytes/frame/MP  (from: $k_src)"
      _gb say "   prediction  : ~$n_pred frames per batch -> ~$(( total0 / (n_pred > 0 ? n_pred : 1) + 1 )) batch(es)"
      _gb say "   frames MOVE out of $d into each batch dir  (undo: ungiffle $d)"
      _gb say "   run log     : $_gb_runlog"
      _gb say ""
      if (( ${GB_DRYRUN:-0} )); then
        _gb say ":: dry run — nothing moved, nothing encoded"
        return 0
      fi
      comment(){
        :
        # The disk is the loop condition: every finished batch physically moves
        # its frames out, so "are there frames left in the parent" is the same
        # question as "is there work left". Nothing to keep in sync.
      }
      local -i made=0 used=0
      local -a sum_lines _g_obs
      _g_obs=()
      while :; do
        local -i batch
        batch=$(_g_next "$d" "$outdir" "$base")
        local bdir="$d/${base}_${batch}"
        local -a pool have
        pool=( $d/frame_<->.$_g_ext(N.n) )
        have=( $bdir/frame_<->.$_g_ext(N.n) )
        local -i avail=$(( ${#pool} + ${#have} ))
        (( avail )) || break
        local -i n_cur=$n_pred
        (( n_cur > avail )) && n_cur=$avail
        (( n_cur < 1 )) && n_cur=1
        local try="$outdir/.${base}_${batch}.try.gif"
        local best="$outdir/.${base}_${batch}.best.gif"
        local final="$outdir/${base}_${batch}.gif"
        rm -f "$try" "$best"
        _gb say ":: batch $batch — $avail frame(s) available, starting at $n_cur"
        local -i attempt=0 bytes=0 best_n=0 best_bytes=0
        local -A tried
        tried=()
        while (( attempt < max_attempts )); do
          (( attempt++ ))
          tried[$n_cur]=1
          _g_resize "$d" "$bdir" $n_cur || return 1
          n_cur=$_g_have
          if ! _g_encode "$bdir" "$try" "$fps" "$colors" "$dither" "$lossy"; then
            print -u2 -- "!! encode failed: $bdir  (frames are safe in that dir)"
            return 1
          fi
          bytes=$(_gb bytes "$try")
          comment(){
            :
            # Every attempt is a real measurement of (frames, bytes) at this
            # size — including the rejected ones. Logging only the accepted
            # batch threw away two to four observations per batch, which is
            # most of the evidence the run produces.
          }
          _g_obs+=( $(awk -v b=$bytes -v n=$n_cur -v m=$mpx 'BEGIN{
                        printf "%.1f", (n > 0 && m > 0 ? b/(n*m) : 0) }') )
          _gb say "   attempt $attempt: $n_cur frames -> $(_gb mb $bytes) MB"
          comment(){
            :
            # Best = the largest gif still under the ceiling. "As many frames as
            # possible" is the point, so a bigger legal file always wins.
          }
          if (( bytes <= max_b && bytes > best_bytes )); then
            best_bytes=$bytes; best_n=$n_cur
            mv -f "$try" "$best"
          else
            rm -f "$try"
          fi
          (( bytes >= accept_lo && bytes <= max_b )) && break
          (( bytes < accept_lo && n_cur >= avail )) && break
          if (( bytes > max_b && n_cur <= 1 )); then
            best_n=1
            _g_resize "$d" "$bdir" 1 || return 1
            _g_encode "$bdir" "$best" "$fps" "$colors" "$dither" "$lossy" || return 1
            best_bytes=$(_gb bytes "$best")
            _gb say "   !! a single frame is already $(_gb mb $best_bytes) MB — ch_dims the source down"
            break
          fi
          local -i n_new
          n_new=$(awk -v n=$n_cur -v t=$target -v b=$bytes 'BEGIN{
                    v = int(n * t / b + 0.5); print (v < 1 ? 1 : v) }')
          (( n_new > avail )) && n_new=$avail
          (( n_new == n_cur )) && (( n_new = bytes < target ? n_cur + 1 : n_cur - 1 ))
          (( n_new < 1 )) && n_new=1
          (( n_new > avail )) && n_new=$avail
          if (( ${+tried[$n_new]} )); then
            _gb say "   converged (frame count $n_new already tried)"
            break
          fi
          n_cur=$n_new
        done
        if (( best_n == 0 )); then
          print -u2 -- "!! batch $batch produced nothing under $(_gb mb $max_b) MB"
          print -u2 -- "   its frames are in $bdir — ungiffle $d puts them back"
          rm -f "$best" "$try"
          return 1
        fi
        _g_resize "$d" "$bdir" $best_n || return 1
        if (( _g_have != best_n )); then
          print -u2 -- "!! batch $batch holds $_g_have frame(s), expected $best_n — stopping"
          return 1
        fi
        mv -f "$best" "$final" || return 1
        rm -f "$try"
        rm -rf "$bdir/.seq"
        local st=ok
        (( best_bytes < min_b )) && st=under
        (( best_bytes > max_b )) && st=over
        _gb log "$dirkey" "$batch" "$iw" "$ih" "$_g_ext" "$fps" "$colors" \
                "$dither" "$lossy" "$best_n" "$best_bytes" "$attempt" "$st"
        _gb say ":: batch $batch done: $best_n frames -> ${final:t}  $(_gb mb $best_bytes) MB  [$st, $attempt encode(s)]"
        sum_lines+=( "  ${base}_${batch}  $(printf '%5d' $best_n) frames  $(printf '%6s' $(_gb mb $best_bytes)) MB" )
        comment(){
          :
          # Re-estimate off the median of EVERY observation this run — attempts
          # included — rather than the single last batch. One odd batch (a hard
          # cut, a flash frame) shouldn't yank the next prediction around, and
          # the median of a dozen in-run observations beats the history median
          # because it is this exact material at this exact size.
        }
        if (( ${#_g_obs} )); then
          k=$(_gb med "${_g_obs[@]}")
          n_pred=$(_gb nframes "$target" "$k" "$mpx")
          (( n_pred < 1 )) && n_pred=1
          _gb say "   k -> $k bytes/frame/MP from ${#_g_obs} observation(s); next batch starts at $n_pred"
        fi
        (( made++ ))
        (( used += best_n ))
        local -a still
        still=( $d/frame_<->.$_g_ext(N) )
        _gb say "   $d has ${#still} loose frame(s) left"
        _gb say ""
      done
      _gb say ":: done — $made gif(s), $used frame(s) consumed"
      local l
      for l in "${sum_lines[@]}"; do _gb say "$l"; done
      local -a leftover
      leftover=( $d/frame_<->.*(N) )
      (( ${#leftover} )) && _gb say ":: $d still holds ${#leftover} frame(s) with a different extension than .$_g_ext"
      _gb say ":: k is now $k bytes/frame/MP for ${iw}x${ih} at these settings"
      _gb say ":: history: $GB_HISTORY"
      return 0
    }
    main_exec "$@"
  }
  ungiffle(){
    comment(){
      :
      # ungiffle [-c] [dir] — put a giffled dir back the way it was.
      #   Moves frame_<num>.* out of every <base>_<N>/ back into <dir>, drops the
      #   .seq symlink dirs, removes the batch dirs once empty, and offers to
      #   delete the gifs (GB_UNDO_GIFS=delete|keep answers without asking — a
      #   sweep over thirty dirs should not stop to ask thirty times).
      #   Never overwrites: a frame whose name is already loose in the parent is
      #   left in the batch dir and reported. That makes the undo safe to run
      #   twice, and safe on a half-finished batch.
      #   A batch dir holding anything OTHER than frames is kept, not rmdir'd —
      #   whatever else you put in there is not ours to delete.
      #   History rows are left alone on purpose: they are real measurements, and
      #   discarding them would make the next run guess from scratch.
        #   -c / --collect files <dir>/*.gif into <dir>/Gifs/ instead. That is
      #   filing, not undoing: the batch dirs and their frames are untouched.
      #   Run it BEFORE ungiffle and the undo won't find the gifs to offer
      #   deleting them.
      #   rc 3 = nothing to do.
    }
    emulate -L zsh
    setopt local_options null_glob
    local mode=undo
    [[ $1 == (-c|--collect|collect) ]] && { mode=collect; shift }
    local d
    d=$(_gb ask "$1") || return 1
    local base=$(_gb base "$d")
    local outdir=${GB_OUT_DIR:-$d}
    local f dst
    if [[ $mode == collect ]]; then
      local gifdir=${2:-${GB_GIF_DIR:-$d/Gifs}}
      local -a gifs
      gifs=( $d/*.gif(N) )
      if (( ${#gifs} == 0 )); then
        print -u2 -- ":: no gifs in $d — nothing to collect"
        return 3
      fi
      mkdir -p "$gifdir" || return 1
      local -i n=0 skipped=0
      for f in $gifs; do
        if [[ -e $gifdir/${f:t} ]]; then
          print -u2 -- "!! ${f:t} already in ${gifdir:t}/ — skipped"
          (( skipped++ ))
          continue
        fi
        mv "$f" "$gifdir/" || return 1
        (( n++ ))
      done
      print -r -- ":: moved $n gif(s) -> $gifdir"
      (( skipped )) && print -r -- ":: $skipped skipped"
      return 0
    fi
    local -a bdirs
    bdirs=( $d/${base}_<->(N/) )
    if (( ${#bdirs} == 0 )); then
      print -u2 -- ":: no ${base}_<N>/ batch dirs in $d — nothing to undo"
      return 3
    fi
    local -i moved=0 clash=0 gone=0 kept=0
    local bd
    for bd in $bdirs; do
      rm -rf "$bd/.seq"
      local -a fr
      fr=( $bd/frame_<->.*(N) )
      for f in $fr; do
        dst="$d/${f:t}"
        if [[ -e $dst ]]; then
          print -u2 -- "!! ${f:t} already in ${d:t}/ — left in ${bd:t}/"
          (( clash++ ))
          continue
        fi
        mv "$f" "$dst" || return 1
        (( moved++ ))
      done
      local -a rest
      rest=( $bd/*(ND) )
      if (( ${#rest} == 0 )); then
        rmdir "$bd" && (( gone++ ))
      else
        print -u2 -- "!! ${bd:t}/ still holds ${#rest} item(s) — kept"
        (( kept++ ))
      fi
    done
    print -r -- ":: $moved frame(s) restored to $d"
    (( clash )) && print -r -- ":: $clash name clash(es) left in place"
    (( gone ))  && print -r -- ":: $gone batch dir(s) removed"
    (( kept ))  && print -r -- ":: $kept batch dir(s) kept (not empty)"
    local -a gifs
    gifs=( $outdir/${base}_<->.gif(N) )
    if (( ${#gifs} )); then
      local ans=""
      case ${(L)${GB_UNDO_GIFS:-}} in
        delete|rm|y|yes) ans=y ;;
        keep|n|no)       ans=n ;;
        *) [[ -t 0 ]] && read "ans?ungiffle: also delete ${#gifs} gif(s) in ${outdir:t}/? [y/N]: " ;;
      esac
      if [[ $ans == [Yy]* ]]; then
        rm -f $gifs
        print -r -- ":: removed ${#gifs} gif(s)"
      else
        print -r -- ":: kept ${#gifs} gif(s)  (GB_UNDO_GIFS=delete to stop asking)"
      fi
    fi
    return 0
  }
  giffle_menu(){
    comment(){
      :
      # The front door: verb parsing, the action picker, and the multi-dir sweep.
      #   giffle_menu [verb] [dir ...]
    }
    emulate -L zsh
    setopt local_options null_glob
    typeset -ga _m_act=( batch predict stats undo collect )
    typeset -ga _m_name=( giffle "predict" "stats" ungiffle "collect gifs" )
    typeset -ga _m_desc=(
      "batch the frames dir into gifs"
      "predict only — move nothing, encode nothing"
      "what the history log has learned"
      "undo — move every batch dir's frames back"
      "file finished gifs into Gifs/"
    )
    _m_run(){
      local a=$1 d=$2
      case $a in
        batch)   giffle "$d" ;;
        predict) GB_DRYRUN=1 giffle "$d" ;;
        stats)   _gb stats "$d" ;;
        undo)    ungiffle "$d" ;;
        collect) ungiffle -c "$d" ;;
        *)       print -u2 -- "giffle_menu: unknown action: $a"; return 2 ;;
      esac
    }
    _m_pick(){
      comment(){
        :
        # Echoes the chosen action token on stdout; the menu itself goes to
        # stderr, because the caller reads stdout through $( ) and a prompt
        # written there would come back as part of the answer.
        # One array drives both the printed list and the dispatch, so adding an
        # action is one word appended, not a menu line plus a case arm that can
        # drift apart. keys[(Ie)C] is the reverse subscript: index of a value, 0
        # when absent, which is the error check for free. (e) matters — without
        # it someone typing a glob character silently selects another entry.
      }
      local -a keys=( {A..Z} )
      local what=$1 choice
      local -i i n
      print -u2 -r -- ""
      print -u2 -r -- "What would you like to do${what:+ with $what}?"
      for (( i = 1; i <= $#_m_act; i++ )); do
        printf "  %s. %-14s %s\n" "${keys[i]}" "${_m_name[i]}" "${_m_desc[i]}" >&2
      done
      print -u2 -n -- "Selection: "
      read -r choice || return 1
      n=${keys[(Ie)${choice[1]:u}]}
      if (( n == 0 || n > $#_m_act )); then
        print -u2 -- "giffle: no such option: $choice"
        return 1
      fi
      print -r -- "${_m_act[n]}"
      return 0
    }
    _m_sweep(){
      comment(){
        :
        # One action over many dirs. rc 3 from a leaf means "nothing to do" and
        # counts as a skip; anything else nonzero is REPORTED AND STEPPED OVER,
        # never fatal — losing dir 4 of 30 should not cost you the other 26.
      }
      local a=$1; shift
      local -a dirs=()
      local x d
      for x in "$@"; do
        d=$(_gb dir "$x") || continue
        dirs+=( "$d" )
      done
      (( ${#dirs} )) || { print -u2 -- "!! no usable directory given"; return 1 }
      local -i ok=0 fail=0 skip=0 i=0 rc=0
      for d in $dirs; do
        (( i++ ))
        if (( ${#dirs} > 1 )); then
          print -r -- ""
          print -r -- "━━━ [$i/${#dirs}] ${d} ━━━"
        fi
        _m_run "$a" "$d"
        rc=$?
        case $rc in
          0) (( ok++ )) ;;
          3) (( skip++ )) ;;
          *) (( fail++ )); print -u2 -- "!! ${a} failed on ${d} (rc $rc) — continuing" ;;
        esac
      done
      if (( ${#dirs} > 1 )); then
        print -r -- ""
        print -r -- ":: ${a}: ${ok} ok, ${skip} skipped, ${fail} failed across ${#dirs} dir(s)"
      fi
      (( fail == 0 ))
    }
    _m_help(){
      print -r -- "usage: giffle [verb] [dir ...]"
      print -r -- ""
      print -r -- "  giffle | batch     batch the frames dir(s) into gifs"
      print -r -- "  ungiffle | undo    move every batch dir's frames back"
      print -r -- "  predict | dry      print the plan, move nothing, encode nothing"
      print -r -- "  stats              what the history log has learned"
      print -r -- "  collect | gifs     file finished gifs into <dir>/Gifs/"
      print -r -- "  menu               pick an action interactively"
      print -r -- ""
      print -r -- "  no verb, no dirs -> menu"
      print -r -- "  no verb, dirs    -> asks once which action, applies it to all"
      print -r -- "  verb, many dirs  -> runs on each:  giffle giffle *(/)"
      print -r -- ""
      print -r -- "  size knobs: GB_TARGET_MB=$GB_TARGET_MB  GB_MIN_MB=$GB_MIN_MB  GB_MAX_MB=$GB_MAX_MB"
      print -r -- "  rate      : GB_FPS=$GB_FPS"
      return 0
    }
    _m_interactive(){
      comment(){
        :
        # No verb and no dirs: ask for the dir, show what is in it, then pick.
      }
      local d a
      d=$(_gb ask "$1") || return 1
      local base=$(_gb base "$d")
      local -a loose bdirs gifs
      loose=( $d/frame_<->.*(N) )
      bdirs=( $d/${base}_<->(N/) )
      gifs=( $d/${base}_<->.gif(N) )
      print -r -- ""
      print -r -- "  ${d}"
      print -r -- "  ${#loose} loose frame(s), ${#bdirs} batch dir(s), ${#gifs} gif(s)"
      a=$(_m_pick) || return 1
      print -r -- ":: running ${a} on ${d}"
      _m_run "$a" "$d"
    }
    main_exec(){
      comment(){
        :
        # Verb first if there is one, otherwise the args are all dirs. A bare
        # list of dirs asks ONCE which action and applies it to every one —
        # `giffle *(/)` shouldn't mean thirty menus, and it shouldn't silently
        # pick the destructive action either.
      }
      local a=""
      case ${(L)1} in
        giffle|batch|b|run)     a=batch   ; shift ;;
        ungiffle|undo|u)        a=undo    ; shift ;;
        predict|dry|dryrun|p)   a=predict ; shift ;;
        stats|log|s)            a=stats   ; shift ;;
        collect|gifs|c)         a=collect ; shift ;;
        menu|m)                 a=menu    ; shift ;;
        help|-h|--help)         _m_help   ; return 0 ;;
      esac
      if (( $# == 0 )); then
        [[ -z $a || $a == menu ]] && { _m_interactive; return $? }
        _m_run "$a" ""
        return $?
      fi
      [[ $a == menu ]] && { _m_interactive "$1"; return $? }
      if [[ -z $a ]]; then
        local pretty="these $# dir(s)"
        (( $# == 1 )) && pretty="${1:t}"
        a=$(_m_pick "$pretty") || return 1
      fi
      _m_sweep "$a" "$@"
    }
    main_exec "$@"
  }
  giffle_menu "$@"
}
_giffle2(){
  _mk_frames(){
    for f in *_*.mp4(N); do echo "$f" && framify "$f" && mv "$f" "$mp4dir"; done
    for f in *.mp4(N); do mv "$f" "$mp4dir"; done
  }
  p2(){
    for d in ${_home}/*_*(N/); do 
      _mk_avifs(){
        f1="${d}/frame_000001.jpg"
        if [[ ! -f $f1 ]]; then 
          for f2 in ${_home}/*_<->.mp4(N); do 
            if [[ -f $f2 ]]; then framify "$f2" && mv "$f2" "$mp4dir"; fi
          done
        fi
        if [[ -f $f1 ]]; then echo "no need to framify"; fi

        for dir in $d/*(N/); do 
          if [[ ! -d $dir ]]; then echo "no \$dir exists within \$d (\$d: $d)"; fi
          if [[ -d $dir ]]; then for f in $dir/*.jpg(N); do mv "$f" "$d" 2>/dev/null; done; fi
        done

        a="${d}.avif"; if [[ ! -f $a ]]; then avif "$d"; fi
        a="${d}.avif"; if [[ -f $a ]]; then echo "${c12}avif already exists. ${c22}skipping avif creation for ${d:t}${c0}"; fi
      }
      _resort_frame_dirs(){
        base="${PWD:t}"; frames=(frame_*.jpg(N)); n=1
        while (( ${#frames} > 0 )); do
          newdir="${base}_${n}"
          mkdir -p "$newdir"
          mv -- "${frames[@]:0:86}" "$newdir/"
          frames=("${frames[@]:86}")
          ((n++))
        done
        echo "${c12}done resorting... (\$d: ${c22}$d${c12})${c0}"
      }
      _mk_gifs(){
        cd "$d"
        for dir in *(N/); do 
          gf="${dir}.gif"
          if [[ ! -f $gf ]]; then
            echo "No gifs exist for \$d... Creating gifs.\n  ${c12}\$d:  ${c22}$d${c0}" && printf "\n  ${c12}\$gf: ${c22}$gf\n${c0}"
            if gif "$dir"; then
              rm -rf "$dir"
            else
              echo "!! gif failed for $dir — keeping frames"
            fi
          fi
          if [[ -f $gf ]]; then
            echo "${c12}gif already exists. ${c22}skipping gif creation for $dir"
            rm -rf "$dir"
          fi
          for f in *.(gif|avif)(N); do mv "$f" "$_home"; done
        done
        cd "${_home}"
      }
      p2_exec(){
        _mk_avifs && CH && sleep 1 && echo "${c22}1. Done framifying.\n${c12}2. Done making avifs.${c0}"
        cd "$d"
        _resort_frame_dirs && CH && sleep 1 && echo "${c22}1. Done framifying.\n2. Done making avifs.\n${c12}3. Done resorting frame_dirs${c0}"
        _mk_gifs && CH && sleep 1 && echo "${c22}1. Done framifying.\n2. Done making avifs.\n3. Done resorting frame_dirs\n${c12}4. Done making gifs${c0}"
        cd "${_home}"
      }
      p2_exec
    done
  }
  main_exec(){
    read "_home?Enter the path where all the mp4s/frame_dirs are held: "
    _home="${_home%/}"
    echo "${_home}" && cd "${_home}"
    mp4dir="${_home}/mp4"; mkdir -p "${mp4dir}"
    
    _mk_frames && CH && sleep 1 && echo "${c12}1. Done framifying.${c0}"
    p2
    
    rm -rf "${mp4dir}"
  }
  main_exec && open -a Terminal
}
group_frame_search(){ (( $# )) && frame_search -d "$@" || frame_search -d '*' ; }
_giffle2(){
  _mk_frames(){
    for f in *_*.mp4(N); do echo "$f" && framify "$f" && mv "$f" "$mp4dir"; done
    for f in *.mp4(N); do mv "$f" "$mp4dir"; done
  }
  p2(){
    for d in ${_home}/*_*(N/); do 
      _mk_avifs(){
        f1="${d}/frame_000001.jpg"
        if [[ ! -f $f1 ]]; then 
          for f2 in ${_home}/*_<->.mp4(N); do 
            if [[ -f $f2 ]]; then framify "$f2" && mv "$f2" "$mp4dir"; fi
          done
        fi
        if [[ -f $f1 ]]; then echo "no need to framify"; fi

        for dir in $d/*(N/); do 
          if [[ ! -d $dir ]]; then echo "no \$dir exists within \$d (\$d: $d)"; fi
          if [[ -d $dir ]]; then for f in $dir/*.jpg(N); do mv "$f" "$d" 2>/dev/null; done; fi
        done

        a="${d}.avif"; if [[ ! -f $a ]]; then avif "$d"; fi
        a="${d}.avif"; if [[ -f $a ]]; then echo "${c12}avif already exists. ${c22}skipping avif creation for ${d:t}${c0}"; fi
      }
      _resort_frame_dirs(){
        base="${PWD:t}"; frames=(frame_*.jpg(N)); n=1
        while (( ${#frames} > 0 )); do
          newdir="${base}_${n}"
          mkdir -p "$newdir"
          mv -- "${frames[@]:0:86}" "$newdir/"
          frames=("${frames[@]:86}")
          ((n++))
        done
        echo "${c12}done resorting... (\$d: ${c22}$d${c12})${c0}"
      }
      _mk_gifs(){
        cd "$d"
        for dir in *(N/); do 
          gf="${dir}.gif"
          if [[ ! -f $gf ]]; then
            echo "No gifs exist for \$d... Creating gifs.\n  ${c12}\$d:  ${c22}$d${c0}" && printf "\n  ${c12}\$gf: ${c22}$gf\n${c0}"
            if gif "$dir"; then
              rm -rf "$dir"
            else
              echo "!! gif failed for $dir — keeping frames"
            fi
          fi
          if [[ -f $gf ]]; then
            echo "${c12}gif already exists. ${c22}skipping gif creation for $dir"
            rm -rf "$dir"
          fi
          for f in *.(gif|avif)(N); do mv "$f" "$_home"; done
        done
        cd "${_home}"
      }
      p2_exec(){
        _mk_avifs && CH && sleep 1 && echo "${c22}1. Done framifying.\n${c12}2. Done making avifs.${c0}"
        cd "$d"
        _resort_frame_dirs && CH && sleep 1 && echo "${c22}1. Done framifying.\n2. Done making avifs.\n${c12}3. Done resorting frame_dirs${c0}"
        _mk_gifs && CH && sleep 1 && echo "${c22}1. Done framifying.\n2. Done making avifs.\n3. Done resorting frame_dirs\n${c12}4. Done making gifs${c0}"
        cd "${_home}"
      }
      p2_exec
    done
  }
  main_exec(){
    read "_home?Enter the path where all the mp4s/frame_dirs are held: "
    _home="${_home%/}"
    echo "${_home}" && cd "${_home}"
    mp4dir="${_home}/mp4"; mkdir -p "${mp4dir}"
    
    _mk_frames && CH && sleep 1 && echo "${c12}1. Done framifying.${c0}"
    p2
    
    rm -rf "${mp4dir}"
  }
  main_exec && open -a Terminal
}
gifs_open_ten(){
  for d in *(/); do
    for f in $d/${d:t}_<->.gif(N.n); do
      new="$d/${${f:t}#${d:t}_}"
      [[ -e $new ]] && { print -u2 "!! exists, skipping: $new"; continue }
      mv -- "$f" "$new"
    done
  done
  comment(){
    :
    # ---------------------------------------------------------------------------
    # open_gifs [dir ...]
    #   Walks $basedir, and for every dir holding <N>.gif files, opens them in
    #   gci in batches of $OG_BATCH, pausing between batches. After each dir it
    #   waits while you sort the gifs by hand into <dir>/gg and <dir>/ngg.
    #
    #   The gifs are the output of `_giffle giffle` renamed down to bare numbers
    #   (940e7c-..._12.gif -> 12.gif), so the glob is <->.gif and the sort is
    #   numeric — 1,2,...,10 rather than 1,10,2.
    #
    #   OG_BASEDIR=path    default $seven/epic/Has_Gifs
    #   OG_BATCH=10        gifs opened per batch
    #   OG_SORT=0          skip the "sort into gg/ngg" pause
    #   rc 3 = nothing to do
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local basedir=${OG_BASEDIR:-$seven/epic/Has_Gifs}
  local -i batch=${OG_BATCH:-10}
  local c0="${c0}" c1="${c12}" c2="${c21}" c3="${c10}"
  _og_open(){
    comment(){
      :
      # Chrome directly, ONE invocation, tabs in argument order. Not gci: its
      # -f flag takes a single path, so a batch meant ten disowned launches
      # racing each other (tabs came up 3,5,9,8,2,1,10,6,4,7).
      # Profile flags mirror gci's so this shares the same persistent profile
      # and lands in the same window rather than starting a second instance.
    }
    local chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    local profile="${GCI_PROFILE:-$HOME/.cache/gci_chrome_profile}"
    local -a urls
    local f
    (( $# )) || { print -u2 -- "!! _og_open: no files given"; return 1 }
    for f in "$@"; do urls+=( "file://${f:A}" ); done
    print -r -- "  ${c1}opening ${#urls} file(s)${c0}"
    "$chrome" --user-data-dir="$profile" --no-first-run \
              --no-default-browser-check "${urls[@]}" >/dev/null 2>&1 &!
  }                                             # Opens one batch, one Chrome invocation
  _og_batches(){
    comment(){
      :
      # "${(@)files[i,j]}" — the (@) is load-bearing. A quoted array SLICE
      # without it joins to ONE word, so gci got all ten paths glued together
      # as a single filename and $# inside _og_open reported 1.
    }
    local d=$1
    local -a files
    local -i total start end
    files=( $d/<->.gif(N.n) )
    total=$#files
    (( total )) || { print -u2 -- ":: no <N>.gif in $d"; return 3 }
    print -r -- "${c1}$d${c0}: ${c2}${total}${c0} gif(s), ${c2}$(( (total + batch - 1) / batch ))${c0} batch(es)"
    for (( start = 1; start <= total; start += batch )); do
      end=$(( start + batch - 1 ))
      (( end > total )) && end=$total
      _og_open "${(@)files[start,end]}"
      (( end < total )) && read "?  ${c2}Enter for next batch (${end}/${total}): ${c0}"
    done
    return 0
  }                                          # Walks one dir's gifs in slices of $batch

  _og_sort(){
    local d=$1
    (( ${OG_SORT:-1} )) || return 0
    mkdir -p -- "$d/gg" "$d/ngg" || return 1
    print -r -- "  ${c1}sort them into:${c0}"
    print -r -- "    ${c2}$d/gg${c0}"
    print -r -- "    ${c2}$d/ngg${c0}"
    read "?  ${c2}Enter once finished: ${c0}"
    return 0
  }                                             # Makes gg/ngg and waits on you

  _og_dirs(){
    comment(){
      :
      # No args = every dir under $basedir. gg/ngg are our own output and hold
      # the same <N>.gif names, so a second run would re-open what you already
      # sorted — skip them.
    }
    local x d
    typeset -ga _og_targets=()
    if (( $# )); then
      for x in "$@"; do
        d=${x%/}
        [[ -d $d ]] || { print -u2 -- "!! not a directory: $x"; continue }
        _og_targets+=( "$d" )
      done
    else
      for d in $basedir/*(/N); do
        [[ ${d:t} == (gg|ngg) ]] && continue
        _og_targets+=( "$d" )
      done
    fi
    (( ${#_og_targets} ))
  }                                             # Fills _og_targets[]

  main_exec(){
    local d
    local -i ok=0 skip=0 i=0
    [[ -d $basedir ]] || { print -u2 -- "!! no such directory: $basedir"; return 1 }
    _og_dirs "$@" || { print -u2 -- "!! nothing to open under $basedir"; return 3 }
    for d in "${_og_targets[@]}"; do
      (( i++ ))
      print -r -- ""
      print -r -- "━━━ [$i/${#_og_targets}] ${d:t} ━━━"
      if _og_batches "$d"; then
        _og_sort "$d" && (( ok++ ))
      else
        (( skip++ ))
      fi
    done
    print -r -- ""
    print -r -- "${c3}done — ${ok} dir(s) processed, ${skip} skipped${c0}"
    return 0
  }                                             # Executes
  main_exec "$@"

}
mp4_to_gif(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # mp4_to_gif [target_w] [target_h]        default 1080 1920
    #
    #   Every *.mp4 in $PWD, in three passes:
    #     1. framify        -> <name>/frame_%06d.jpg, then the source mp4 MOVES
    #                          into ./og_mp4s/  (_<name>.mp4 on a name clash)
    #     2. ch_dims        -> frames scaled to FIT INSIDE the target box
    #     3. _giffle giffle -> <name>/<name>_1.gif, <name>_2.gif, ...
    #
    #   Three passes, not one loop: a bad probe halfway through shouldn't leave
    #   the front of the set already gifs and the back still mp4s.
    #
    #   CHDIM_NOBUILD=1 is forced. giffle wants a FRAMES DIR, not a rebuilt mp4,
    #   and rebuilding one would only be decoded again and thrown away.
    #
    #   The native rate is read BEFORE the mp4 moves and handed to giffle as
    #   GB_FPS — giffle probes for a sibling video ($d.mp4) that by then is in
    #   og_mp4s/, so it would silently fall back to its default instead.
    #
    #   M2G_STASH=og_mp4s   where the source mp4s go
    #   M2G_FPS=15          pin the rate for every gif
    #   undo:  ungiffle <dir>   puts the frames back out of the batch dirs
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local tw=${1:-1080} th=${2:-1920}
  local cpdir=${M2G_STASH:-og_mp4s}
  local c0="${c0}" c2="${c21}"
  local -a mp4s dirs
  local -A fps_of
  mp4s=( *.mp4(N.) )
  (( ${#mp4s} )) || { print -u2 -- "!! no .mp4 files in $PWD"; return 1 }
  (( $+commands[ffmpeg] )) || { print -u2 -- "!! ffmpeg not in PATH"; return 1 }

  _m2g_stash(){
    # <file> -> $cpdir/<file>, prefixing _ until the name is free
    local f=$1 dst="$cpdir/${f:t}"
    while [[ -e $dst ]]; do dst="${dst:h}/_${dst:t}"; done
    mv -- "$f" "$dst" || return 1
    print -r -- "$dst"
  }

  _m2g_scale(){
    # first frame of <dir> -> the fit-inside-the-box scale factor
    local d=$1 iw ih first
    _frame_scan "$d" || return 1
    first=$(printf "%s/frame_%0${_fs_pad}d.%s" "$d" $_fs_first "$_fs_ext")
    IFS=, read -r iw ih <<< "$(ffprobe -v error -select_streams v:0 \
          -show_entries stream=width,height -of csv=p=0 "$first")"
    [[ $iw == <-> && $ih == <-> ]] || {
      print -u2 -- "!! couldn't read dimensions from $first"; return 1 }
    typeset -g _m2g_iw=$iw _m2g_ih=$ih
    awk -v w=$iw -v h=$ih -v tw=$tw -v th=$th 'BEGIN{
          s = tw/w; if (th/h < s) s = th/h; printf "%.6f", s }'
  }

  _m2g_part_one(){
    local f d fps stashed
    mkdir -p "$cpdir" || return 1
    for f in "${mp4s[@]}"; do
      d=${f:r}
    echo "
  \$f:     ${c21}$f${c0}
  \$indir: ${c21}$ind${c0}
  \$cpdir: ${c21}$cpdir${c0}
  \$outf:  ${c21}$outf${c0}"
      print -r -- ""
      print -r -- "${c0}PART ONE${c0}"
      print -r -- "  ${c0}\$f    : ${c2}${f}${c0}"
      print -r -- "  ${c0}\$indir: ${c2}${d}${c0}"
      print -r -- "  ${c0}\$cpdir: ${c2}${cpdir}${c0}"
      # rate first: after the stash there is no sibling video left to probe
      fps=$(_vfps "$f") || fps=""
      local -a have
      have=( $d/frame_<->.*(N) )
      if (( ${#have} )); then
        print -r -- "  ${c2}$d already holds ${#have} frame(s) — skipping framify${c0}"
      elif ! framify "$f"; then
        print -u2 -- "!! framify failed: $f — leaving it in place"
        continue
      fi
      stashed=$(_m2g_stash "$f") || { print -u2 -- "!! couldn't stash $f"; continue }
      print -r -- "  ${c0}\$f -> ${c2}${stashed}${c0}"
      dirs+=( "$d" )
      [[ -n $fps ]] && fps_of[$d]=$fps
    done
    (( ${#dirs} )) || { print -u2 -- "!! nothing framified"; return 1 }
    return 0
  }

  _m2g_part_two(){
    local d s
    for d in "${dirs[@]}"; do
      print -r -- ""
      print -r -- "${c0}PART TWO ${c2}${d}${c0}  (target ${tw}x${th})"
      s=$(_m2g_scale "$d") || continue
      print -r -- "  ${c0}current: ${c2}${_m2g_iw}x${_m2g_ih}${c0}   scale: ${c2}${s}${c0}"
      if awk -v s=$s 'BEGIN{ exit !(s > 0.999 && s < 1.001) }'; then
        print -r -- "  ${c2}already fits — no resize${c0}"
        continue
      fi
      if awk -v s=$s 'BEGIN{ exit !(s < 1) }'; then
        print -r -- "  ${c2}too large — scaling down${c0}"
      else
        print -r -- "  ${c2}too small — scaling up${c0}"
      fi
      CHDIM_NOBUILD=1 CHDIM_REUSE=1 ch_dims "$d" "$s" || {
        print -u2 -- "!! ch_dims failed on $d — frames left as they are"; continue }
      print -r -- "  ${c0}done fixing ${c2}${d}${c0}'s frame dims"
    done
  }

  _m2g_part_three(){
    local d fps
    for d in "${dirs[@]}"; do
      fps=${M2G_FPS:-${fps_of[$d]:-15}}
      print -r -- ""
      print -r -- "${c0}PART THREE ${c2}${d}${c0}  @ ${fps}fps"
      GB_FPS=$fps _giffle giffle "$d" || print -u2 -- "!! giffle failed on $d — continuing"
    done
  }

  main_exec(){
    _m2g_part_one || return 1
    _m2g_part_two
    _m2g_part_three
    print -r -- ""
    print -r -- "${c10}done — ${#dirs} dir(s) processed, sources in ${cpdir}/${c0}"
  }
  main_exec "$@"
}
newfunc(){ echo "okay its updating" ; }
open_ten_gifs(){
  gifs_open_ten
}
segment(){
  _segment_comments(){
    
  }
  emulate -L zsh
  setopt local_options extended_glob
  local copy=1 filename="" start="" end="" start_s="" end_s="" out="" i=1 
  local -F 6 dur=0 
  _segment_seconds(){
    emulate -L zsh
    local t=${${(L)1}//[[:space:]]/} 
    t=${t//,/.} 
    [[ -n $t ]] || return 1
    local -F 6 total=0 
    if [[ $t == *:* ]]
    then
      local -a p=(${(s.:.)t}) 
      local f
      for f in $p
      do
        [[ $f =~ '^[0-9]*\.?[0-9]+$' ]] || return 1
      done
      case $#p in
        (2) (( total = $p[1] * 60 + $p[2] )) ;;
        (3) (( total = $p[1] * 3600 + $p[2] * 60 + $p[3] )) ;;
        (4) (( total = $p[1] * 3600 + $p[2] * 60 + $p[3] + $p[4] / 1000.0 )) ;;
        (*) return 1 ;;
      esac
    else
      local rest=$t num unit 
      while [[ -n $rest ]]
      do
        [[ $rest =~ '^([0-9]*\.?[0-9]+)(milliseconds|millisecond|msecs|msec|ms|hours|hour|hrs|hr|h|minutes|minute|mins|min|m|seconds|second|secs|sec|s)?' ]] || return 1
        num=$match[1] 
        unit=$match[2] 
        rest=${rest#$MATCH} 
        case $unit in
          (h|hr|hrs|hour|hours) (( total += num * 3600 )) ;;
          (m|min|mins|minute|minutes) (( total += num * 60 )) ;;
          (ms|msec|msecs|millisecond|milliseconds) (( total += num / 1000.0 )) ;;
          (s|sec|secs|second|seconds|'') (( total += num )) ;;
        esac
      done
    fi
    printf '%.3f\n' $total
  }
  _segment_args(){
    local a n=0 
    for a in "$@"
    do
      case $a in
        (-c|--copy) copy=0  ;;
        (-h|--help) print -r -- 'usage: segment [-c|--copy] [file] [start] [end]'
          return 1 ;;
        (-*) print -u2 -r -- "${green}segment: unknown option:${grey} $a"
          return 1 ;;
        (*) (( n++ ))
          case $n in
            (1) filename=$a  ;;
            (2) start=$a  ;;
            (3) end=$a  ;;
          esac ;;
      esac
    done
    (( $+commands[ffmpeg] )) || {
      print -u2 -r -- 'segment: ffmpeg not in PATH'
      return 1
    }
    return 0
  }
  _segment_input(){
    [[ -n $filename ]] || read -r "filename?Enter file name: " || return 1
    [[ -n $start ]] || read -r "start?Enter video start time: " || return 1
    [[ -n $end ]] || read -r "end?Enter video end time: " || return 1
    local q=$'\x27\x22' 
    filename=${${filename#[$q]}%[$q]} 
    filename=${~filename} 
    [[ -n $filename ]] || {
      print -u2 -r -- 'segment: no file given'
      return 1
    }
    [[ -r $filename ]] || {
      print -u2 -r -- "segment: cannot read: $filename"
      return 1
    }
    return 0
  }
  _segment_times(){
    local rel=0 e=${end//[[:space:]]/} 
    start_s=$(_segment_seconds "${start:-0}")  || {
      print -u2 -r -- "segment: cannot parse start time: $start"
      return 1
    }
    [[ -n $e ]] || return 0
    [[ $e == \+* ]] && {
      rel=1 
      e=${e#\+} 
    }
    end_s=$(_segment_seconds "$e")  || {
      print -u2 -r -- "segment: cannot parse end time: $end"
      return 1
    }
    if (( rel ))
    then
      (( dur = end_s ))
    else
      (( dur = end_s - start_s ))
    fi
    (( dur > 0 )) || {
      print -u2 -r -- "segment: end must come after start (start=${start_s}s end=${end_s}s)"
      return 1
    }
    return 0
  }
  _segment_output(){
    local base=${filename:r} pat f n 
    pat="${(b)base}_<->.mp4" 
    for f in ${~pat}(N)
    do
      n=${${f:t}##*_} 
      n=${n%.mp4} 
      (( n >= i )) && (( i = n + 1 ))
    done
    out="${base}_${i}.mp4" 
    [[ -e $out ]] && {
      print -u2 -r -- "segment: refusing to overwrite $out"
      return 1
    }
    return 0
  }
  _segment_cut(){
    local -a cmd=(ffmpeg -hide_banner -loglevel warning -stats -ss $start_s -i $filename) 
    (( dur > 0 )) && cmd+=(-t $(printf '%.3f' $dur)) 
    if (( copy ))
    then
      cmd+=(-c copy -avoid_negative_ts make_zero) 
    else
      cmd+=(-map 0:v:0 -map '0:a:0?' -c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k) 
    fi
    cmd+=(-movflags +faststart $out) 
    local span
    (( dur > 0 )) && span="$(printf '%.3fs long' $dur)"  || span="to end of file" 
    printf '%sclipping%s %s  from %ss, %s  =>  %s%s%s\n' "$green" "$blue" "${filename:t}" "$start_s" "$span" "$green" "${out:t}" "${grey}"
    "${cmd[@]}" || {
      print -u2 -r -- "${green}segment: ffmpeg failed${grey}"
      return 1
    }
    print -r -- "${green0}wrote${grey} $out"
  }
  main_exec(){
    _segment_args "$@" && _segment_input && _segment_times && _segment_output && _segment_cut
  }
  main_exec "$@"
}
old_segment(){
  _segment_comments(){
    # Cuts one clip out of a video; prompts for anything not passed as an argument.
    #   segment                            # prompts for file, start, end
    #   segment [-c] [file] [start] [end]
    #   -c / --copy   stream copy instead of re-encoding (fast, keyframe-snapped)
    # Times accept: 95 · 95.3s · 0h1m35.3s · 1m35s300ms · 1:35 · 0:1:35.3 · 0:1:35:300
    #   (4th colon field = ms). End may be a duration (+30, +1m30s); blank = to EOF.
    # Output: ${file:r}_${i}.mp4 — i is the next free counter in that directory.
  }
  emulate -L zsh
  setopt local_options extended_glob
  local copy=1 filename="" start="" end="" start_s="" end_s="" out="" i=1
  local -F 6 dur=0
  local c1="${c15}" c2="${c21}" c0="${c0}"
  _segment_seconds(){
    # Human timestamp -> float seconds on stdout; rc 1 if unparseable.
    emulate -L zsh
    local t=${${(L)1}//[[:space:]]/}
    t=${t//,/.}
    [[ -n $t ]] || return 1
    local -F 6 total=0
    if [[ $t == *:* ]]; then                                   # M:S / H:M:S / H:M:S:ms
      local -a p=( ${(s.:.)t} )
      local f
      for f in $p; do [[ $f =~ '^[0-9]*\.?[0-9]+$' ]] || return 1; done
      case $#p in
        (2) (( total = $p[1] * 60 + $p[2] )) ;;
        (3) (( total = $p[1] * 3600 + $p[2] * 60 + $p[3] )) ;;
        (4) (( total = $p[1] * 3600 + $p[2] * 60 + $p[3] + $p[4] / 1000.0 )) ;;
        (*) return 1 ;;
      esac
    else                                                       # 1h2m3s400ms / 95.3s / 95
      local rest=$t num unit
      while [[ -n $rest ]]; do
        [[ $rest =~ '^([0-9]*\.?[0-9]+)(milliseconds|millisecond|msecs|msec|ms|hours|hour|hrs|hr|h|minutes|minute|mins|min|m|seconds|second|secs|sec|s)?' ]] || return 1
        num=$match[1]; unit=$match[2]; rest=${rest#$MATCH}
        case $unit in
          (h|hr|hrs|hour|hours)                    (( total += num * 3600 )) ;;
          (m|min|mins|minute|minutes)              (( total += num * 60 )) ;;
          (ms|msec|msecs|millisecond|milliseconds) (( total += num / 1000.0 )) ;;
          (s|sec|secs|second|seconds|'')           (( total += num )) ;;
        esac
      done
    fi
    printf '%.3f\n' $total
  }
  _segment_args(){
    # Flags anywhere; positionals in order: file, start, end.
    local a n=0
    for a in "$@"; do
      case $a in
        (-c|--copy) copy=0 ;;
        (-h|--help) print -r -- 'usage: segment [-c|--copy] [file] [start] [end]'; return 1 ;;
        (-*) print -u2 -r -- "${c1}segment: unknown option:${c0} $a"; return 1 ;;
        (*) (( n++ )); case $n in (1) filename=$a ;; (2) start=$a ;; (3) end=$a ;; esac ;;
      esac
    done
    (( $+commands[ffmpeg] )) || { print -u2 -r -- 'segment: ffmpeg not in PATH'; return 1 }
    return 0
  }
  _segment_input(){
    # Prompt for whatever argv didn't supply, then normalize and validate the path.
    [[ -n $filename ]] || read -r "filename?Enter file name: " || return 1
    [[ -n $start ]]    || read -r "start?Enter video start time: " || return 1
    [[ -n $end ]]      || read -r "end?Enter video end time: " || return 1
    # filename=${${filename#[\'\"]}%[\'\"]}                       # drag-and-drop quoting
    local q=$'\x27\x22'                    # ' and " as hex, so no
    filename=${${filename#[$q]}%[$q]}      # bare quote breaks folding
    filename=${~filename}                                       # ~ expansion
    [[ -n $filename ]] || { print -u2 -r -- 'segment: no file given'; return 1 }
    [[ -r $filename ]] || { print -u2 -r -- "segment: cannot read: $filename"; return 1 }
    return 0
  }
  _segment_times(){
    # start/end -> $start_s and $dur; dur 0 means run to end of file.
    local rel=0 e=${end//[[:space:]]/}
    start_s=$(_segment_seconds "${start:-0}") || {
      print -u2 -r -- "segment: cannot parse start time: $start"; return 1 }
    [[ -n $e ]] || return 0
    [[ $e == \+* ]] && { rel=1; e=${e#\+} }                     # +N = duration, not timestamp
    end_s=$(_segment_seconds "$e") || {
      print -u2 -r -- "segment: cannot parse end time: $end"; return 1 }
    if (( rel )); then (( dur = end_s )); else (( dur = end_s - start_s )); fi
    (( dur > 0 )) || {
      print -u2 -r -- "segment: end must come after start (start=${start_s}s end=${end_s}s)"
      return 1 }
    return 0
  }
  _segment_output(){
    # Highest existing ${base}_<N>.mp4 + 1. (b) quotes glob-special chars in base.
    local base=${filename:r} pat f n
    pat="${(b)base}_<->.mp4"
    for f in ${~pat}(N); do
      n=${${f:t}##*_}; n=${n%.mp4}
      (( n >= i )) && (( i = n + 1 ))
    done
    out="${base}_${i}.mp4"
    [[ -e $out ]] && { print -u2 -r -- "segment: refusing to overwrite $out"; return 1 }
    return 0
  }
  _segment_cut(){
    # -ss before -i = fast+accurate seek; -t (not -to) so duration is unambiguous.
    local -a cmd=( ffmpeg -hide_banner -loglevel warning -stats -ss $start_s -i $filename )
    (( dur > 0 )) && cmd+=( -t $(printf '%.3f' $dur) )
    if (( copy )); then
      cmd+=( -c copy -avoid_negative_ts make_zero )             # cuts snap to keyframes
    else
      cmd+=( -map 0:v:0 -map '0:a:0?' -c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k )
      # cmd+=( -map 0:v:0 -map '0:a:0?' -c:v h264_videotoolbox -b:v 8M -pix_fmt yuv420p -c:a aac -b:a 192k )
    fi
    cmd+=( -movflags +faststart $out )
    local span
    (( dur > 0 )) && span="$(printf '%.3fs long' $dur)" || span="to end of file"
    printf '%sclipping%s %s  from %ss, %s  =>  %s%s%s\n' \
      "$c1" "$c2" "${filename:t}" "$start_s" "$span" "$c1" "${out:t}" "${c0}"
    "${cmd[@]}" || { print -u2 -r -- "${c1}segment: ffmpeg failed${c0}"; return 1 }
    print -r -- "${c10}wrote${c0} $out"
  }
  main_exec(){
    _segment_args "$@" && _segment_input && _segment_times && _segment_output && _segment_cut
  }
  main_exec "$@"
}
segfunc(){ segment $f "$1" "$2" ; }
alias cut_mp4="segment" cut_vid="segment" clip_mp4="segment" clip_vid="segment" cutter="segment" vid_cutter="segment"
split_mp4(){
  local input="$1"
  local segment_seconds="${2:-600}"
  [[ -f "$input" ]] || {
    echo "Usage: split_mp4 input.mp4 [seconds_per_part]"
    return 1
  }
  command -v ffmpeg >/dev/null || {
    echo "ffmpeg is required. Install with: brew install ffmpeg"
    return 1
  }
  local base="${input:r}"
  mkdir -p "${base}_parts"
  ffmpeg \
    -hide_banner \
    -i "$input" \
    -map 0 \
    -c copy \
    -f segment \
    -segment_time "$segment_seconds" \
    -reset_timestamps 1 \
    "${base}_parts/${base:t}_part_%03d.mp4"
}
to_mp4() {
  local input="$1"
  local outputfile="${input:r}.mp4"
  printf "${blue}%s${_b}${white} ⮕ ${blink}%s\n" "${input}" "$outputfile${blink_of}"
  ffmpeg -i "$input" -c:v libx264 -preset ultrafast -v quiet -c:a aac -movflags +faststart "$outputfile"
}
_sfx(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # _sfx <basename> <op> [arg]   — merge an op into a trailing _[s|ss][b][d] tag
    #   ops:  speed <factor> | boom | dims
    #   speed accumulates multiplicatively, so 0.5 twice == 0.25 == ss:
    #     clip           speed .5  -> clip_s
    #     clip_s         speed .5  -> clip_ss
    #     clip_ss        boom      -> clip_ssb
    #     clip_ssb       dims      -> clip_ssbd
    #     clip_d         speed .5  -> clip_sd     (order fixed at s,b,d)
    #   Speeds that are not powers of 1/2 keep the old _<factor>x form, since
    #   there is no s-count that means 0.75.
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  local base=$1 op=$2 arg=$3
  local tag="" stem=$base
  local -i n=0 b=0 d=0
  local tail=${base##*_}
  if [[ $tail != $base && -n $tail && -z ${tail//[sbd]/} ]]; then
    stem=${base%_*}
    n=${#tail//[^s]/}
    [[ $tail == *b* ]] && b=1
    [[ $tail == *d* ]] && d=1
  fi
  case $op in
    (speed)
      local -F f=$arg
      # only 1/2, 1/4, 1/8... map onto s-counts
      local -i k=0; local -F t=$f
      while (( t < 0.999 && k < 8 )); do t=$(( t * 2 )); (( k++ )) ; done
      if (( t > 0.999 && t < 1.001 )); then (( n += k ))
      else print -r -- "${base}_${arg}x"; return 0; fi ;;
    (boom) b=1 ;;
    (dims) d=1 ;;
  esac
  local i
  for (( i = 0; i < n; i++ )); do tag+=s; done
  (( b )) && tag+=b
  (( d )) && tag+=d
  [[ -n $tag ]] && print -r -- "${stem}_${tag}" || print -r -- "$stem"
}
speedster(){
  ch_speed "$@"
}
alias fps_scan='get_fps' _fps_scan='get_fps' fps_scanner='get_fps' _fps_scanner='get_fps' fps_screen='get_fps' _fps_screen='get_fps' fps_screener='get_fps' _fps_screener='get_fps'
unframify(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # unframify [dir|video]
    #   dir   -> rebuild straight from the frames it contains
    #   video -> extract frames first (if the dir is empty), then rebuild
    #   result: <name>_rebuilt.mp4
    #
    #   Contiguous numbering takes the fast path (one ffmpeg, %0Nd sequence).
    #   Gapped numbering is renumbered through a temp dir of symlinks — ffmpeg's
    #   image2 reader stops dead at the first missing index, and the concat
    #   demuxer drifts a frame or two, so neither can be used directly.
    #
    #   UNFRAMIFY_HOLD=1   hold the previous frame across each gap (preserves
    #                      original timing; a dropped frame becomes a longer beat)
    #                      default 0 = close the gaps (output runs shorter)
    #   UNFRAMIFY_FPS=30   fallback rate when rebuilding a bare frames dir
    #   UNFRAMIFY_CRF=18   x264 quality
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  local target=$1
  [[ -z $target ]] && read "target?video file or frames dir: "
  [[ -z $target ]] && { print -u2 "!! nothing given"; return 1 }
  [[ $target == -* ]] && target="./$target"
  target=${target%/}
  local outd fps=${UNFRAMIFY_FPS:-30}
  if [[ -d $target ]]; then
    outd=$target
  elif [[ -f $target ]]; then
    outd=${target:r}
    mkdir -p "$outd"
    if [[ -z $(print -r -- $outd/*(N)) ]]; then
      print ":: $outd empty — extracting frames from $target"
      framify "$target" || return 1
    fi
    local probed
    probed=$(_vfps "$target") && fps=$probed
  else
    print -u2 "!! no such file or directory: $target"
    return 1
  fi
  _frame_scan "$outd" || return 1
  local out="${outd}_rebuilt.mp4"
  print ":: $outd: $_fs_count frames, indices $_fs_first-$_fs_last, ${fps}fps"
  if (( _fs_contig )); then
    ffmpeg -v warning -stats -y \
      -framerate "$fps" -start_number $_fs_first \
      -i "$outd/frame_%0${_fs_pad}d.$_fs_ext" \
      -c:v libx264 -crf ${UNFRAMIFY_CRF:-18} -preset veryfast -pix_fmt yuv420p \
      -movflags +faststart "$out" || return 1
    print ":: done: $out"
    return 0
  fi
  local -a frames
  frames=( $outd/frame_<->.$_fs_ext(N.n) )
  local missing=$(( _fs_last - _fs_first + 1 - _fs_count ))
  local hold=${UNFRAMIFY_HOLD:-0}
  local seq="$outd/.unframify_$$"
  mkdir -p "$seq" || return 1
  local i idx nxt reps n=0 pad=6
  for (( i = 1; i <= ${#frames}; i++ )); do
    idx=$(( 10#${${frames[i]:t:r}#frame_} ))
    reps=1
    if (( hold && i < ${#frames} )); then
      nxt=$(( 10#${${frames[i+1]:t:r}#frame_} ))
      reps=$(( nxt - idx ))
    fi
    while (( reps-- > 0 )); do
      n=$(( n + 1 ))
      ln -s "${frames[i]:A}" "$(printf "%s/frame_%0${pad}d.%s" "$seq" $n "$_fs_ext")" || {
        rm -rf "$seq"; return 1 }
    done
  done
  if (( hold )); then
    print ":: $missing missing index(es) — holding the previous frame across each gap ($n frames out)"
  else
    print ":: $missing missing index(es) — closing the gaps ($n frames out, $missing shorter)"
  fi
  ffmpeg -v warning -stats -y \
    -framerate "$fps" -start_number 1 -i "$seq/frame_%0${pad}d.$_fs_ext" \
    -c:v libx264 -crf ${UNFRAMIFY_CRF:-18} -preset veryfast -pix_fmt yuv420p \
    -movflags +faststart "$out"
  local rc=$?
  rm -rf "$seq"
  (( rc == 0 )) || return $rc
  print ":: done: $out"
}
_vid_helper(){
  emulate -L zsh
  local -a fns=( framify unframify boomerframe boomerang get_dims ch_dims
                 segment speedster avif gif webp de_black _frame_scan )
  local -a keys=( {A..Z} )
  local i choice n fn
  print -r -- "Choose from the following:"
  for (( i = 1; i <= $#fns; i++ )); do
    print -r -- "  ${c0}${keys[i]}. ${c21}${fns[i]}${c0}"
  done
  read "choice?Selection: " || return 1
  n=${keys[(Ie)${choice[1]:u}]}
  (( n && n <= $#fns )) || { print -u2 -r -- "_vid_helper: no such option: $choice"; return 1 }
  fn=${fns[n]}
  print -r -- "${c0}Okay. ${c21}Running ${c15}${fn}${c0}"
  "$fn"
}
vid_helper(){
 _vid_helper
}
_vfps(){
  comment(){
    :
    # _vfps <file> -> frame rate as a fraction ("30000/1001"); rc 1 if unknown.
    #   Reads the sequence stream when there is one, and falls back to
    #   avg_frame_rate when r_frame_rate is missing or absurd (some mov/mkv
    #   report a huge tbr for variable-rate content).
  }
  emulate -L zsh
  local f=$1 spec=v:0 pick fps avg num den
  pick=$(_vstream "$f") && spec=$pick
  fps=$(ffprobe -v error -select_streams "$spec" \
          -show_entries stream=r_frame_rate -of csv=p=0 "$f" 2>/dev/null)
  avg=$(ffprobe -v error -select_streams "$spec" \
          -show_entries stream=avg_frame_rate -of csv=p=0 "$f" 2>/dev/null)
  [[ -z $fps || $fps == 0/0 ]] && fps=$avg
  [[ -z $fps || $fps == 0/0 ]] && return 1
  num=${fps%%/*}; den=${fps#*/}; [[ $den == $fps ]] && den=1
  (( num / den > 240 )) && [[ -n $avg && $avg != 0/0 ]] && fps=$avg
  print -r -- "$fps"
}
_vstream(){
  comment(){
    :
    # _vstream <file> -> absolute index of the video stream holding the animation.
    #   AVIF/HEIF are ISOBMFF: a still "primary item" plus, when animated, a
    #   separate sequence track. ffmpeg's default stream selection picks the
    #   still — 1 frame, exit 0, no error — so anything that needs the animation
    #   has to name the stream.
    #   rc 1 for every other container so callers keep their normal defaults:
    #   nb_frames is a bad discriminator in mp4, where attached cover art reports
    #   1 frame and the real video often reports N/A.
  }
  emulate -L zsh
  local f=$1
  case ${(L)${f:e}} in
    (avif|avifs|heic|heif|hif) ;;
    (*) return 1 ;;
  esac
  local idx nb best_idx="" best_n=-1
  while IFS=, read -r idx nb; do
    [[ $nb == <-> ]] || nb=0
    (( nb > best_n )) && { best_n=$nb; best_idx=$idx }
  done < <(ffprobe -v error -select_streams v \
             -show_entries stream=index,nb_frames -of csv=p=0 "$f" 2>/dev/null)
  [[ -n $best_idx ]] || return 1
  print -r -- "$best_idx"
}
webp(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # webp [dir|media] [fps]  -> <name>.webp
    #   Animated WebP at native resolution.  Two things are done for playback
    #   smoothness rather than size:
    #     * the rate is snapped so every frame delay is a whole ms (no 33/34 jitter)
    #     * cr_threshold lets libwebp skip near-static blocks, which cut decode
    #       time 3.3x in testing (67ms -> 20ms for 90 frames, same 34.8KB) —
    #       that is the Chrome lag, not the file size
    #   WEBP_QUALITY=90  WEBP_PRESET=picture  WEBP_CR=20 (0 = off)
    #   WEBP_LOSSLESS=1  WEBP_LOOP=0  WEBP_SNAP=1  WEBP_KEEP_FRAMES=1
    # ---------------------------------------------------------------------------
  }
  emulate -L zsh
  setopt local_options null_glob
  _anim_resolve "$1" || return 1
  _anim_src "${_ar_src:-$_ar_dir}" "$2" || return 1
  local dir=$_as_dir fps=$_as_fps clean=$_as_clean src=$_as_src
  (( ${WEBP_SNAP:-1} )) && fps=$(_anim_snap "$fps" 1)
  _frame_scan "$dir" || { (( clean )) && rm -rf "$dir"; return 1 }
  (( _fs_contig )) || {
    print -u2 "!! frame numbering has gaps — ffmpeg stops at the first hole"
    (( clean )) && rm -rf "$dir"; return 1 }
  local iw ih
  IFS=, read -r iw ih <<< "$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
        -of csv=p=0 "$(printf "%s/frame_%0${_fs_pad}d.%s" "$dir" $_fs_first "$_fs_ext")")"
  (( iw > 16383 || ih > 16383 )) && {
    print -u2 "!! ${iw}x${ih} exceeds WebP's 16383px limit — ch_dims it down first"
    (( clean )) && rm -rf "$dir"; return 1 }
  local enc=libwebp
  ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libwebp_anim && enc=libwebp_anim
  local pixfmt=yuv420p
  [[ $_fs_ext == (png|PNG) ]] && pixfmt=yuva420p
  local -a qargs
  if (( ${WEBP_LOSSLESS:-0} )); then
    qargs=(-lossless 1 -quality 100); pixfmt=bgra
  else
    qargs=(-lossless 0 -quality ${WEBP_QUALITY:-90} -preset ${WEBP_PRESET:-picture})
    (( ${WEBP_CR:-0} )) && qargs+=(-cr_threshold ${WEBP_CR:-20} -cr_size ${WEBP_CR_SIZE:-16})
  fi
  local out="${dir}.webp"
  [[ $dir == "." ]] && out="${PWD:t}.webp"
  [[ -n $src && $out -ef $src ]] && out="${dir}_new.webp"
  print ":: $dir: $_fs_count frames ${iw}x${ih} @ ${fps}fps -> $out"
  ffmpeg -v warning -stats -y -framerate "$fps" -start_number $_fs_first \
    -i "$dir/frame_%0${_fs_pad}d.$_fs_ext" \
    -vf "format=$pixfmt" -c:v $enc $qargs -loop ${WEBP_LOOP:-0} -an "$out"
  local rc=$?
  (( clean && ! ${WEBP_KEEP_FRAMES:-0} )) && rm -rf "$dir"
  (( rc == 0 )) || return $rc
  print ":: done: $out ($(du -h -- "$out" | cut -f1))"
}
