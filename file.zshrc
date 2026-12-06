#!/usr/bin/env zsh
# file.zshrc — loader. Fetches every part in parallel, sources them in order.
typeset -ga ZSH_PARTS=(
     _fiv.zsh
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
gh_src_all "${ZSH_PARTS[@]}"
#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                               MEGA-SCRIPTS                               ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
compact(){
  z="${c0}"; y="${c12}"; x="${CLR[21]}"; w="${c20}"; v="${c1}"; u="${c10}"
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
        printf "${c12} \$d: ${CLR[21]}$d\n"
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
make_postable() {
  shopt -s extglob
  for f in *.(mp4|mov|m4v); do
    [[ -e "$f" ]] || continue
    local ext="${f:e}"
    if [[ "$ext" == "m4v" || "$ext" == "mov" ]]; then echo "Skipping .$ext file: $f" && continue
    elif [[ "${f: -5}" == ".part" ]]; then echo "Skipping partial file: $f" && continue
    else
      local size_bytes
      size_bytes=$(stat -c%s -- "$f" 2>/dev/null || stat -f %z -- "$f" 2>/dev/null)
      [[ -z "$size_bytes" ]] && continue

      local size_mb=$(( size_bytes / 1000000 ))

      if (( size_mb >= 1000 )); then
        local duration
        duration=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 -- "$f")
        
        local half_dur
        half_dur=$(awk "BEGIN {print int(($duration / 2.0) + 0.5)}")
        duration=$(awk "BEGIN {print int($duration + 0.5)}")

        local start_1="0s"
        local start_2="${half_dur}s"
        local end_1="${half_dur}s"
        local end_2="${duration}s"

        printf "${blue}%-10s${grey} %s${reset}\n" "\$f:" "$f"
        printf "${blue}%-10s${grey} %s${reset}\n" "start_1:" "$start_1"
        printf "${blue}%-10s${grey} %s${reset}\n" "start_2:" "$start_2"
        printf "${blue}%-10s${grey} %s${reset}\n" "end_1:" "$end_1"
        printf "${blue}%-10s${grey} %s${reset}\n" "end_2:" "$end_2"
        
        _echo white "segmenting ${f}"
        segment "$f" "$start_1" "$end_1" 2> /dev/null
        segment "$f" "$start_2" "$end_2" 2> /dev/null
        rm -- "$f"
      fi
    fi
  done
}
open_ten_gifs(){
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
  local c0="${c0}" c1="${c12}" c2="${CLR[21]}" c3="${c10}"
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

to_mp4_for_dir(){
  setopt localoptions extended_glob
  m4v=(*.m4v(N)); m4vcount="${#m4v}" ; mov=(*.mov(N)); movcount="${#mov}" ;  mp4=(*.mp4(N)); mp4count="${#mp4}" ; tcount=$(( ${#movcount} + ${#m4vcount} + ${#mp4count} ))
  countsum(){ blue_grey mp4count && blue_grey movcount && blue_grey m4vcount && blue_grey tcount ; }
  countsum
  for f in *.(mp4|mov|m4v); do
    # Since your glob handles all three, adjust your check if needed:
    if [[ ${f:e} == "mp4" ]]; then
      (( n++ ))
    else
      echo "$f"
      to_mp4 "$f"
      [[ -f "${f:r}.mp4" ]] && rm -- "$f"
    fi
  done
  countsum
  echo "Skipped $n mp4 files"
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
#   open "$input_file"  # Open the input file so you can paste the copied cURLs into it.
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
v3(){
  source <(gh api -H "Accept: application/vnd.github.raw+json" "/repos/beardedbaby1010/zsh/contents/file.zshrc?ref=main")
  BASEDIR="$HOME/Downloads/.1" 
  read "base?Please enter the folder initials (ie da, po, ds): "
  basedir="${BASEDIR}/${base}" 
  mkdir -p "$basedir" && cd $basedir
  main_menu(){
    commented_overview(){
      :
    }
    debug_vars(){
      whence -w list > /dev/null 2>&1 && list
      echo "${CLR[0]}┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫${CLR[21]}"
      echo "${CLR[12]}debug_vars has been called..${CLR[21]}"
      local _fn="${funcstack[2]}" 
      echo "${CLR[12]}Listing vars within @ ${_fn} ${CLR[21]}"
      local _var
      for _var in "$@"
      do
        printf "    ${CLR[15]}'%s'${CLR[21]} → \"%s\"\n" "$_var" "${(P)_var}"
      done
      echo "${CLR[0]}"
    }
    graduating(){
      local move_patterns="$1" 
      local rm_patterns="$2" 
      if [[ -n "$move_patterns" ]]
      then
        mkdir -p "./_done"
        local -a move_targets
        for pat in ${(z)move_patterns}
        do
          local -a expanded
          eval "expanded=( ${pat}(N) )" 2> /dev/null
          move_targets+=("${expanded[@]}") 
        done
        if (( ${#move_targets} > 0 ))
        then
          for f in "${move_targets[@]}"
          do
            echo "${CLR[7]}graduating → ./_done:${CLR[21]} $f${CLR[0]}"
            mv "$f" "./_done/"
          done
        else
          echo "${CLR[21]}graduating: no files matched move patterns${CLR[0]}"
        fi
      fi
      if [[ -n "$rm_patterns" ]]
      then
        local -a rm_targets
        for pat in ${(z)rm_patterns}
        do
          local -a expanded
          eval "expanded=( ${pat}(N) )" 2> /dev/null
          rm_targets+=("${expanded[@]}") 
        done
        if (( ${#rm_targets} > 0 ))
        then
          for f in "${rm_targets[@]}"
          do
            echo "${CLR[1]}graduating rm -f:${CLR[21]} $f${CLR[0]}"
            rm -f "$f"
          done
        else
          echo "${CLR[21]}graduating: no files matched rm patterns${CLR[0]}"
        fi
      fi
    }
    ready_up(){
      local verb="$1" next_fn="$2" 
      ready="Y" 
      if [[ $ready == [Yy]* ]]
      then
        echo "Okay, ${verb}, then." && $next_fn
      else
        echo "Okay, we will hold off then." && return 1
      fi
    }
    run_step(){
      local verb="$1" fn="$2" mv_pat="${3:-}" rm_pat="${4:-}" 
      debug_vars pf one_of two_of three_of four_of five_of entire_page_bodies media v vc p pc g gc vd pd gd jd va pa ga
      ready_up "$verb" "$fn" || return 0
      if [[ -n "$mv_pat" || -n "$rm_pat" ]]
      then
        graduating "$mv_pat" "$rm_pat"
      fi
    }
    repeated_statement(){
      echo "unhandled mode: $init"
      return 1
    }
    _phase_1_build_pages(){
      _other_bp(){
        _f_bp(){
          :
        }
        _i_bp(){
          :
        }
        _tu_bp(){
          qte && CH
          mkdir -p "$jd"
          export GETEL_SCROLL=1 
          read "tu_tag?Tag to crawl (e.g. dmitry averyanov): "
          [[ -z "$tu_tag" ]] && {
            echo "No tag given."
            return 1
          }
          tu_tag_enc="${tu_tag// /%20}" 
          gci "https://www.tumblr.com/tagged/${tu_tag_enc}"
          open -a Terminal
        }
        case $init in
          (f) _f_bp ;;
          (i) _i_bp ;;
          (tu) _tu_bp ;;
          (*) repeated_statement ;;
        esac
      }
      _bp(){
        echo "building pages file" && build_pages && mv "pages.txt" $pf
      }
      _bp_main_sequence(){
        case $init in
          (c | l | tt) _bp ;;
          (i | f | tu) _other_bp ;;
          (*) repeated_statement ;;
        esac
      }
      _bp_main_sequence
    }
    _phase_2_scraper(){
      _c_scraper(){
        echo "Which would you like?\n  1. Scrape links in \$pf\n  2. Scrape links in \$one_of"
        read "c_scraper?Selection: "
        case $c_scraper in
          (1) get_elements_parallel "$pf" "$one_of" "href" "body > main > section > div.posts-list > div.post > a" ;;
          (2) cp ${one_of} ${one_tmp}
            sed -i '' '/^http/!d' "${one_tmp}"
            get_elements_parallel "$one_tmp" "$two_of" "src" "body > main div.player-wrap div.player video source" "body > main div.post-wrap img" "login=F"
            rm *_tmp ;;
        esac
      }
      _l_scraper(){
        GETEL_SCROLL=1 
        get_elements_parallel $pf $one_of url login=T headless=T 'img.bbImage[data-src*="/attachments/"]' 'a.file-preview[href*="/attachments/"]' '.video-easter-egg-poster img[src*="/data/attachments/posters/"]' 'video[data-poster*="/data/attachments/posters/"]' 'video source[src*="/data/video/"]'
        get_elements_parallel $pf $entire_page_bodies innerHTML 'div.p-body-pageContent' login=T headless=T
      }
      _i_scraper(){
        :
      }
      _tt_scraper(){
        :
      }
      _tu_scraper(){
        _tu_json_one(){
          export GETEL_SCROLL=1 
          gci "https://www.tumblr.com/tagged/dmitry%20averyanov"
          open -a Terminal && echo "Copying JS script to your clipboard"
          init="tu" 
          five_tmp="5_${init}_tmp" 
          touch $five_tmp && cat <<'SCANNER' > $five_tmp
INSTRUCTIONS:
╔════════════════════════════════════════════════════════════════════════════════════╗
║ 1. Paste this into the chrome console for each tab.                                ║
║ 2. Download the jsons from each tab                                                ║
║ 3. Return to the main terminal window                                              ║
║ 4. Press 'Enter once you have completed these steps.                               ║
╚════════════════════════════════════════════════════════════════════════════════════╝ 
/*UPDATED JAVASCRIPT HERE.*/
async function scanner(options = {}) {
  const CFG = Object.assign({
    scrollFraction: 0.82,
    /* General scroll timing */scrollWait: 180,
    /* Expanding */expandWait: 60,
    /* Likes are now done as a fast batch */
    likeBatchDelay: 40,
    afterLikeBatchWait: 120,
    /* Bottom/top stabilization */
    bottomStableRounds: 4,
    topStableRounds: 3,
    bottomSettleWait: 350,
    /* Continuous monitoring */
    monitorEvery: 800,
    /* Much less frequent full localStorage serialization */
    checkpointEvery: 8000,
    autoDownloadInitial: true,
    autoDownloadEveryCycle: false
  }, options);
  const sleep = ms =>
    new Promise(resolve => setTimeout(resolve, ms));
  /* RUN TOKEN; Starting a new copy automatically invalidates an old copy. */
  const RUN_ID = Symbol("tumblrCrawlerRun");
  window.__tumblrCrawlerRun = RUN_ID;
  const active = () =>
    window.__tumblrCrawlerRun === RUN_ID;
  /* SCROLLER */
  const scroller =
    document.querySelector('[data-testid="scroll-container"]') ||
    document.scrollingElement ||
    document.documentElement;
  /* PERSISTENT STATE; Keep v8 so this remains compatible with your existing run. */
  const PAGE_KEY =
    location.pathname + location.search;
  const STATE_KEY =
    "tumblrCrawler:v8:" + PAGE_KEY;
  const makeFreshState = () => ({
    version: 8,
    page: PAGE_KEY,
    phase: "new",
    resumeTop: 0,
    frontier: {
      top: 0,
      height: 0,
      updatedAt: null
    },
    authors: [],
    posts: {},
    stats: {
      likes: 0,
      expands: 0,
      cycles: 0
    },
    createdAt:
      new Date().toISOString(),
    updatedAt:
      new Date().toISOString()
  });
  let state;
  try {
    const saved =
      JSON.parse(
        localStorage.getItem(STATE_KEY)
      );
    state =
      saved &&
      saved.version === 8 &&
      saved.page === PAGE_KEY
        ? saved
        : makeFreshState();
  } catch (err) {
    console.warn(
      "⚠️ Existing checkpoint could not be parsed. Starting fresh.",
      err
    );
    state = makeFreshState();
  }
  state.posts ||= {};
  state.authors ||= [];
  state.stats ||= {
    likes: 0,
    expands: 0,
    cycles: 0
  };
  state.frontier ||= {
    top: 0,
    height: 0,
    updatedAt: null
  };
  const authors =
    new Set(state.authors);
  /* IDs already known from previous runs. */
  const knownPostIds =
    new Set(
      Object.keys(state.posts)
    );
  /* IDs encountered during this live run. */
  const seenLiveIds =
    new Set(
      Object.keys(state.posts)
    );
  /* Only suppress repeated clicks on the exact same DOM button.
     If Tumblr virtualizes and remounts a post later, the new
     button can still be clicked if necessary. */
  const clickedExpandNodes =
    new WeakSet();
  /* Prevent accidental rapid duplicate Like clicks if React
     hasn't updated the aria-label yet. */
  const recentLikeClicks =
    new Map();
  let frontierDirty = false;
  let checkpointTimer = null;
  let quotaWarned = false;
  /* PERSISTENCE */
  function writeCheckpoint() {
    state.authors =
      [...authors];
    state.resumeTop =
      scroller.scrollTop;
    state.updatedAt =
      new Date().toISOString();
    try {
      localStorage.setItem(
        STATE_KEY,
        JSON.stringify(state)
      );
    } catch (err) {
      if (!quotaWarned) {
        quotaWarned = true;
        console.warn(
          "⚠️ Could not save Tumblr checkpoint. localStorage may be full.",
          err
        );
      }
    }
  }
  function checkpoint(force = false) {
    if (force) {
      if (checkpointTimer) {
        clearTimeout(
          checkpointTimer
        );
        checkpointTimer = null;
      }
      writeCheckpoint();
      return;
    }
    if (checkpointTimer) {
      return;
    }
    checkpointTimer =
      setTimeout(() => {
        checkpointTimer = null;
        writeCheckpoint();
      }, CFG.checkpointEvery);
  }
  /* URL / POST HELPERS */
  function absoluteURL(url) {
    if (!url) return null;
    try {
      return new URL(
        url,
        location.href
      ).href;
    } catch {
      return url;
    }
  }
  function getPostElement(el) {
    if (!el) return null;
    return (
      el.closest?.('[data-id]') ||
      el.closest?.(
        '[data-cell-id*="-post-"]'
      ) ||
      null
    );
  }
  function getPostId(el) {
    const post =
      getPostElement(el);
    if (!post) return null;
    const id =
      post.getAttribute(
        "data-id"
      );
    if (id) {
      return id;
    }
    const raw =
      post.getAttribute(
        "data-cell-id"
      ) || "";
    const match =
      raw.match(
        /-post-(\d+)$/
      );
    return match
      ? match[1]
      : raw || null;
  }
  function visibleArticles() {
    const margin = window.innerHeight * 0.75;
    return [
      ...new Set(
        document.querySelectorAll(
          '[data-id] article, [data-cell-id*="-post-"] article'
        )
      )
    ].filter(article => {
      const r = article.getBoundingClientRect();
      return (
        r.bottom >= -margin &&
        r.top <= window.innerHeight + margin
      );
    });
  }
  function touchVisibleIds() {
    for (
      const article
      of visibleArticles()
    ) {
      const id =
        getPostId(article);
      if (!id) {
        continue;
      }
      seenLiveIds.add(id);
    }
  }
  function collectAuthors() {
    document
      .querySelectorAll(
        'article a[rel="author"]'
      )
      .forEach(a => {
        const name =
          a.textContent.trim();
        if (name) {
          authors.add(name);
        }
      });
  }
  /* SRCSET; Select the candidate with the highest actual width descriptor. */
  function bestSrcsetURL(srcset) {
    if (!srcset) {
      return null;
    }
    const candidates =
      srcset
        .split(",")
        .map(entry => {
          const parts =
            entry
              .trim()
              .split(/\s+/);
          if (!parts[0]) {
            return null;
          }
          const url =
            absoluteURL(
              parts[0]
            );
          const descriptor =
            parts[1] || "";
          let score = 1;
          let match =
            descriptor.match(
              /^([\d.]+)w$/
            );
          if (match) {
            score =
              parseFloat(
                match[1]
              );
          } else {
            match =
              descriptor.match(
                /^([\d.]+)x$/
              );
            if (match) {
              score =
                parseFloat(
                  match[1]
                ) * 100000;
            }
          }
          return {
            url,
            score
          };
        })
        .filter(Boolean);
    if (!candidates.length) {
      return null;
    }
    candidates.sort(
      (a, b) =>
        b.score - a.score
    );
    return candidates[0].url;
  }
  function bestImageURL(img) {
    const srcset =
      img.getAttribute(
        "srcset"
      );
    const best =
      bestSrcsetURL(
        srcset
      );
    if (best) {
      return best;
    }
    return absoluteURL(
      img.currentSrc ||
      img.getAttribute("src")
    );
  }
  function isGifURL(url) {
    if (!url) {
      return false;
    }
    try {
      const path =
        new URL(
          url,
          location.href
        )
          .pathname
          .toLowerCase();
      return (
        path.endsWith(".gif") ||
        path.endsWith(".gifv")
      );
    } catch {
      return /\.(gif|gifv)(?:\?|$)/i.test(
        url
      );
    }
  }
  /* MEDIA */
  function snapshotMedia(article) {
    const gifs =
      new Set();
    const pictures =
      new Set();
    const videos =
      new Set();
    /*
     * Tumblr's actual post body/media area.
     * Avoids avatar/badge/header imagery.
     */
    const root =
      article.querySelector(
        ".LaNUG"
      ) || article;
    /* IMG */
    root
      .querySelectorAll(
        "img"
      )
      .forEach(img => {
        const url =
          bestImageURL(img);
        if (!url) {
          return;
        }
        if (isGifURL(url)) {
          gifs.add(url);
        } else {
          pictures.add(url);
        }
      });
    /* PICTURE SOURCE */
    root
      .querySelectorAll(
        "picture source[srcset]"
      )
      .forEach(source => {
        const url =
          bestSrcsetURL(
            source.getAttribute(
              "srcset"
            )
          );
        if (!url) {
          return;
        }
        if (isGifURL(url)) {
          gifs.add(url);
        } else {
          pictures.add(url);
        }
      });
    /* VIDEO */
    root
      .querySelectorAll(
        "video"
      )
      .forEach(video => {
        const direct =
          video.getAttribute(
            "src"
          );
        if (direct) {
          videos.add(
            absoluteURL(
              direct
            )
          );
        }
        if (video.currentSrc) {
          videos.add(
            absoluteURL(
              video.currentSrc
            )
          );
        }
        video
          .querySelectorAll(
            "source[src]"
          )
          .forEach(source => {
            const src =
              source.getAttribute(
                "src"
              );
            if (src) {
              videos.add(
                absoluteURL(src)
              );
            }
          });
      });
    return {
      gifs: [...gifs],
      videos: [...videos],
      pictures: [...pictures]
    };
  }
  function mergeUnique(
    existing,
    incoming
  ) {
    const set =
      new Set(
        existing || []
      );
    for (
      const value
      of incoming || []
    ) {
      if (value) {
        set.add(value);
      }
    }
    return [...set];
  }
  function mergeMedia(
    record,
    media
  ) {
    record.gifs =
      mergeUnique(
        record.gifs,
        media.gifs
      );
    record.videos =
      mergeUnique(
        record.videos,
        media.videos
      );
    record.pictures =
      mergeUnique(
        record.pictures,
        media.pictures
      );
  }
  /* POST RECORD */
  function ensureRecord(article) {
    const postId =
      getPostId(article);
    const authorEl =
      article.querySelector(
        'a[rel="author"]'
      );
    const permalinkEl =
      article.querySelector(
        'a[rel="bookmark"]'
      );
    const author =
      authorEl
        ?.textContent
        .trim() ||
      null;
    const authorURL =
      absoluteURL(
        authorEl
          ?.getAttribute(
            "href"
          )
      );
    const permalink =
      absoluteURL(
        permalinkEl
          ?.getAttribute(
            "href"
          )
      );
    const key =
      postId ||
      permalink;
    if (!key) {
      return null;
    }
    if (!state.posts[key]) {
      state.posts[key] = {
        postId,
        author,
        authorURL,
        permalink,
        gifs: [],
        videos: [],
        pictures: [],
        likedByScriptCount: 0,
        firstSeenAt:
          new Date()
            .toISOString(),
        lastSeenAt:
          new Date()
            .toISOString()
      };
      knownPostIds.add(key);
    }
    const record =
      state.posts[key];
    if (
      !record.author &&
      author
    ) {
      record.author =
        author;
    }
    if (
      !record.authorURL &&
      authorURL
    ) {
      record.authorURL =
        authorURL;
    }
    if (
      !record.permalink &&
      permalink
    ) {
      record.permalink =
        permalink;
    }
    record.lastSeenAt =
      new Date()
        .toISOString();
    if (author) {
      authors.add(author);
    }
    return record;
  }
  /* EXPAND
     This gets called routinely:
     - on downward scans
     - before upward processing
     - after manual frontier extension
     - in monitor mode
     - at exact top/bottom */
  async function expandVisiblePosts() {
    let total = 0;
    /*
     * Multiple rounds because clicking one Expand can change
     * layout and expose another button.
     */
    for (
      let round = 0;
      round < 4 && active();
      round++
    ) {
      const buttons = [
        ...document.querySelectorAll(
          "article .EOh1c button"
        )
      ].filter(button =>
        button.isConnected &&
        !button.disabled &&
        button.textContent
          .trim() === "Expand" &&
        !clickedExpandNodes.has(
          button
        )
      );
      if (!buttons.length) {
        break;
      }
      for (
        const button
        of buttons
      ) {
        if (!active()) {
          return total;
        }
        if (
          !button.isConnected ||
          button.disabled ||
          button.textContent
            .trim() !== "Expand"
        ) {
          continue;
        }
        clickedExpandNodes.add(
          button
        );
        const postId =
          getPostId(button);
        button.click();
        total++;
        state.stats.expands++;
        console.log(
          `📖 Expand${postId ? ` — ${postId}` : ""}`
        );
        await sleep(
          CFG.expandWait
        );
      }
    }
    if (total) {
      collectAuthors();
      touchVisibleIds();
      checkpoint();
    }
    return total;
  }
     /*FAST UPWARD PROCESSOR
    
     IMPORTANT SPEED CHANGE:
    
     1. Expand visible posts.
     2. Build list of visible unliked buttons.
     3. Click all Likes quickly.
     4. One short settle.
     5. Scan each visible post's media ONCE.
    
     We no longer do:
     media -> like -> wait -> rerender -> media
     for every individual post. */
  async function processVisiblePostsUp() {
    if (!active()) {
      return;
    }

    /* A) ROUTINELY EXPAND WHATEVER IS AVAILABLE */

    await expandVisiblePosts();

    if (!active()) {
      return;
    }

    /* B) MASS-LIKE EVERY CURRENTLY MOUNTED UNLIKED POST
       This intentionally does NOT use visibleArticles().
       If Tumblr currently has 50/100/etc. Like buttons mounted,
       fire all of them in one synchronous pass.*/

    const likeButtons = [
      ...document.querySelectorAll(
        'article button[aria-label="Like"]:not([aria-disabled="true"])'
      )
    ];

    let batchLiked = 0;

    for (const like of likeButtons) {
      if (!active()) {
        return;
      }

      if (
        !like.isConnected ||
        like.getAttribute("aria-label") !== "Like"
      ) {
        continue;
      }

      const article =
        like.closest("article");

      const postId =
        getPostId(like);

      let record = null;

      if (article) {
        record =
          ensureRecord(article);
      }

      const key =
        postId ||
        record?.permalink ||
        null;

      /*
       * Avoid double-clicking the same post while Tumblr
       * is still changing Like -> Unlike.
       */
      if (key) {
        const last =
          recentLikeClicks.get(key) || 0;

        if (
          Date.now() - last <
          2500
        ) {
          continue;
        }

        recentLikeClicks.set(
          key,
          Date.now()
        );
      }

      like.click();

      state.stats.likes++;
      batchLiked++;

      if (record) {
        record.likedByScriptCount =
          (
            record.likedByScriptCount ||
            0
          ) + 1;
      }
    }

    if (batchLiked) {
      console.log(
        `❤️ Mass-liked ${batchLiked} currently mounted posts`
      );

      /*
       * One short wait for the ENTIRE batch,
       * not one wait per Like.
       */
      await sleep(
        CFG.afterLikeBatchWait
      );
    }

    if (!active()) {
      return;
    }

    /* C) MEDIA; Only inspect posts around the viewport.
       This is intentionally separate from mass-liking. */

    const articles =
      visibleArticles();

    for (const oldArticle of articles) {
      if (!active()) {
        return;
      }

      if (!oldArticle.isConnected) {
        continue;
      }

      const postId =
        getPostId(oldArticle);

      const record =
        ensureRecord(oldArticle);

      if (!record) {
        continue;
      }

      let article =
        oldArticle;

      /*
       * Tumblr may have rerendered after the Like batch.
       */
      if (postId) {
        const refreshed =
          document.querySelector(
            `[data-id="${CSS.escape(String(postId))}"] article`
          );

        if (refreshed) {
          article =
            refreshed;
        }
      }

      if (
        !article ||
        !article.isConnected
      ) {
        continue;
      }

      mergeMedia(
        record,
        snapshotMedia(article)
      );
    }

    collectAuthors();
    touchVisibleIds();

    checkpoint();
  }
  /* FRONTIER DETECTION */
  function frontierExtended() {
//     const oldTop =
//       state.frontier.top || 0;
//     const oldHeight =
//       state.frontier.height || 0;
//     if (!oldHeight) {
//       return false;
//     }
//     /*
//      * If you manually scroll below where the script believed
//      * the old bottom was.
//      */
//     if (
//       scroller.scrollTop >
//       oldTop + 120
//     ) {
//       return true;
//     }
//     /*
//      * Or Tumblr's logical scrollable height grew substantially.
//      */
//     const heightMargin =
//       Math.max(
//         500,
//         scroller.clientHeight *
//           0.5
//       );
//     if (
//       scroller.scrollHeight >
//       oldHeight +
//         heightMargin
//     ) {
//       return true;
//     }
    /* Do NOT use scrollHeight here.
     *
     * Clicking Expand changes scrollHeight even when Tumblr
     * hasn't loaded a single new post.
     *
     * frontierDirty is set by:
     * - genuinely new mounted post IDs near the known bottom
     * - manually moving beyond the known frontier
     * - forceTumblrFrontierScan()
     */
    return frontierDirty;
  }
  /* MUTATION OBSERVER */
  /* Helps notice newly-mounted / newly-loaded Tumblr posts. */
  const observer =
    new MutationObserver(
      mutations => {
        if (!active()) {
          return;
        }
        const oldFrontier =
          state.frontier.top || 0;
        const nearKnownBottom =
          oldFrontier > 0 &&
          scroller.scrollTop >=
            oldFrontier -
            scroller.clientHeight *
              2;
        for (
          const mutation
          of mutations
        ) {
          for (
            const node
            of mutation.addedNodes
          ) {
            if (
              !(node instanceof Element)
            ) {
              continue;
            }
            const candidates = [];
            if (
              node.matches?.(
                "article"
              )
            ) {
              candidates.push(
                node
              );
            }
            node
              .querySelectorAll?.(
                "article"
              )
              .forEach(article => {
                candidates.push(
                  article
                );
              });
            for (
              const article
              of candidates
            ) {
              const id =
                getPostId(article);
              if (!id) {
                continue;
              }
              if (
                !seenLiveIds.has(id)
              ) {
                seenLiveIds.add(id);
                if (
                  nearKnownBottom
                ) {
                  frontierDirty = true;
                  console.log(
                    `🆕 New Tumblr post mounted near/beyond frontier: ${id}`
                  );
                }
              }
            }
          }
        }
      }
    );
  observer.observe(
    document.body,
    {
      childList: true,
      subtree: true
    }
  );
  /* MANUAL SCROLL DETECTOR */
  function onScroll() {
    if (!active()) {
      return;
    }
    const oldFrontier =
      state.frontier.top || 0;
    if (
      oldFrontier &&
      scroller.scrollTop >
        oldFrontier + 120
    ) {
      frontierDirty = true;
    }
  }
  scroller.addEventListener(
    "scroll",
    onScroll,
    {
      passive: true
    }
  );
  /* DOWNWARD PASS 
    
     AUTHORS + ROUTINE EXPAND */
  async function scanDown(
    fromCurrent = false
  ) {
    state.phase =
      "down";
    if (!fromCurrent) {
      scroller.scrollTo({
        top: 0,
        behavior: "auto"
      });
      await sleep(300);
    }
    console.log(
      "⬇️ Scanning toward the current Tumblr bottom..."
    );
    let stable = 0;
    let lastTop = -1;
    let lastHeight = -1;
    let lastSeenCount = -1;
    while (
      active() &&
      stable <
        CFG.bottomStableRounds
    ) {
      collectAuthors();
      touchVisibleIds();
      /*
       * Routinely expand before moving.
       */
      await expandVisiblePosts();
      if (!active()) {
        return;
      }
      const step =
        Math.max(
          400,
          Math.floor(
            scroller.clientHeight *
              CFG.scrollFraction
          )
        );
      scroller.scrollBy({
        top: step,
        behavior: "auto"
      });
      await sleep(
        CFG.scrollWait
      );
      collectAuthors();
      touchVisibleIds();
      /*
       * And expand again after new posts mount.
       */
      await expandVisiblePosts();
      if (!active()) {
        return;
      }
      const top =
        scroller.scrollTop;
      const height =
        scroller.scrollHeight;
      const atBottom =
        top +
          scroller.clientHeight >=
        height - 15;
      if (atBottom) {
        /*
         * Give Tumblr a chance to append another batch.
         */
        await sleep(
          CFG.bottomSettleWait
        );
        await expandVisiblePosts();
        if (!active()) {
          return;
        }
        scroller.scrollTo({
          top:
            scroller.scrollHeight,
          behavior: "auto"
        });
        await sleep(
          CFG.scrollWait
        );
        collectAuthors();
        touchVisibleIds();
        await expandVisiblePosts();
        const newTop =
          scroller.scrollTop;
        const newHeight =
          scroller.scrollHeight;
        const seenCount =
          seenLiveIds.size;
        if (
          newTop === lastTop &&
          newHeight ===
            lastHeight &&
          seenCount ===
            lastSeenCount
        ) {
          stable++;
        } else {
          stable = 0;
        }
        lastTop =
          newTop;
        lastHeight =
          newHeight;
        lastSeenCount =
          seenCount;
      } else {
        stable = 0;
        lastTop =
          top;
        lastHeight =
          height;
        lastSeenCount =
          seenLiveIds.size;
      }
      state.resumeTop =
        scroller.scrollTop;
      checkpoint();
    }
    if (!active()) {
      return;
    }
    /*
     * Exact-bottom final pass.
     */
    scroller.scrollTo({
      top:
        scroller.scrollHeight,
      behavior: "auto"
    });
    await sleep(250);
    await expandVisiblePosts();
    collectAuthors();
    touchVisibleIds();
    /*
     * Expanding can make the page taller again.
     */
    scroller.scrollTo({
      top:
        scroller.scrollHeight,
      behavior: "auto"
    });
    await sleep(200);
    await expandVisiblePosts();
    state.frontier = {
      top:
        scroller.scrollTop,
      height:
        scroller.scrollHeight,
      updatedAt:
        new Date()
          .toISOString()
    };
    frontierDirty = false;
    state.phase = "up";
    checkpoint(true);
    console.log(
      `🏁 Frontier: ${Math.round(state.frontier.top)} / ${Math.round(state.frontier.height)}`
    );
  }
  /* UPWARD PASS
     FAST:
     process current viewport ONCE,
     then move.
     The next loop processes the newly-mounted viewport. */
  async function scanUp() {
    state.phase =
      "up";
    let stableTop = 0;
    console.log(
      "⬆️ Upward pass: EXPAND → FAST LIKE BATCH → MEDIA"
    );
    while (
      active() &&
      stableTop <
        CFG.topStableRounds
    ) {
      /*
       * processVisiblePostsUp() itself expands first.
       */
      await processVisiblePostsUp();
      if (!active()) {
        return;
      }
      /*
       * If Tumblr / you extended the feed while this upward
       * pass was occurring, return downward and incorporate it.
       */
      if (
        frontierExtended()
      ) {
        console.log(
          "🆕 Feed extended beyond the previous frontier."
        );
        console.log(
          "↩️ Moving down to incorporate newly-loaded posts..."
        );
        frontierDirty = false;
        await scanDown(true);
        if (!active()) {
          return;
        }
        /*
         * scanDown finishes at the new bottom.
         */
        stableTop = 0;
        continue;
      }
      const oldTop =
        scroller.scrollTop;
      const step =
        Math.max(
          400,
          Math.floor(
            scroller.clientHeight *
              CFG.scrollFraction
          )
        );
      scroller.scrollBy({
        top: -step,
        behavior: "auto"
      });
      await sleep(
        CFG.scrollWait
      );
      const newTop =
        scroller.scrollTop;
      console.log(
        `⬆️ ${Math.round(newTop)}px | ❤️ ${state.stats.likes} | 💾 ${Object.keys(state.posts).length}`
      );
      if (
        newTop <= 1 ||
        newTop === oldTop
      ) {
        stableTop++;
      } else {
        stableTop = 0;
      }
      state.resumeTop =
        newTop;
      checkpoint();
    }
    if (!active()) {
      return;
    }
    /* Exact top and final processing. */
    scroller.scrollTo({
      top: 0,
      behavior: "auto"
    });
    await sleep(250);
    await processVisiblePostsUp();
    if (!active()) {
      return;
    }
    state.stats.cycles++;
    state.phase =
      "monitor";
    state.resumeTop = 0;
    checkpoint(true);
    console.log(
      `✅ Full crawl cycle ${state.stats.cycles} complete.`
    );
    console.log(
      `👤 Authors: ${authors.size}`
    );
    console.log(
      `📖 Expand clicks: ${state.stats.expands}`
    );
    console.log(
      `❤️ Like clicks: ${state.stats.likes}`
    );
    console.log(
      `💾 Posts recorded: ${Object.keys(state.posts).length}`
    );
    if (
      CFG.autoDownloadEveryCycle ||
      (
        CFG.autoDownloadInitial &&
        state.stats.cycles === 1
      )
    ) {
      window.downloadTumblrResults();
    }
  }
  /* SERIALIZATION */
  function serializeResults() {
    return Object
      .values(
        state.posts
      )
      .map(record => ({
        postId:
          record.postId,
        author:
          record.author,
        authorURL:
          record.authorURL,
        permalink:
          record.permalink,
        likedByScriptCount:
          record.likedByScriptCount ||
          0,
        gifs:
          record.gifs || [],
        videos:
          record.videos || [],
        pictures:
          record.pictures || [],
        firstSeenAt:
          record.firstSeenAt,
        lastSeenAt:
          record.lastSeenAt
      }));
  }
  function downloadBlob(
    text,
    filename,
    type
  ) {
    const blob =
      new Blob(
        [text],
        {
          type
        }
      );
    const url =
      URL.createObjectURL(
        blob
      );
    const a =
      document.createElement(
        "a"
      );
    a.href = url;
    a.download =
      filename;
    document.body
      .appendChild(a);
    a.click();
    a.remove();
    setTimeout(
      () => {
        URL.revokeObjectURL(
          url
        );
      },
      2000
    );
  }
  /* PUBLIC CONTROL TOOLS */
  window.stopTumblrCrawler =
  window.stopTumblrScan =
    () => {
      if (!active()) {
        console.log(
          "ℹ️ This crawler is already stopped."
        );
        return;
      }
      /*
       * Invalidate run first so loops stop.
       */
      window.__tumblrCrawlerRun =
        null;
      state.phase =
        "stopped";
      /*
       * Save immediately, not debounced.
       */
      checkpoint(true);
      observer.disconnect();
      scroller.removeEventListener(
        "scroll",
        onScroll
      );
      console.log(
        "🛑 Tumblr crawler stopped and checkpoint saved."
      );
      console.log(
        `♻️ Resume later with: scanner()`
      );
    };
  window.saveTumblrCheckpoint =
    () => {
      checkpoint(true);
      console.log(
        "💾 Tumblr crawler checkpoint saved."
      );
    };
  window.getTumblrMediaResults =
    () =>
      serializeResults();
  window.downloadTumblrResults =
    () => {
      checkpoint(true);
      const results =
        serializeResults();
      window.tumblrMediaResults =
        results;
      const stamp =
        new Date()
          .toISOString()
          .replace(
            /[:.]/g,
            "-"
          );
      downloadBlob(
        JSON.stringify(
          results,
          null,
          2
        ),
        `tumblr-media-${stamp}.json`,
        "application/json;charset=utf-8"
      );
      console.log(
        `💾 Exported ${results.length} Tumblr post records.`
      );
      return results;
    };
  window.copyTumblrMediaURLs =
    async () => {
      const urls =
        new Set();
      for (
        const post
        of serializeResults()
      ) {
        post.gifs
          .forEach(url =>
            urls.add(url)
          );
        post.videos
          .forEach(url =>
            urls.add(url)
          );
        post.pictures
          .forEach(url =>
            urls.add(url)
          );
      }
      const values =
        [...urls];
      await navigator
        .clipboard
        .writeText(
          values.join("\n")
        );
      console.log(
        `📋 Copied ${values.length} unique media URLs.`
      );
      return values;
    };
  window.downloadTumblrMediaURLs =
    () => {
      const urls =
        new Set();
      for (
        const post
        of serializeResults()
      ) {
        [
          ...post.gifs,
          ...post.videos,
          ...post.pictures
        ].forEach(url => {
          urls.add(url);
        });
      }
      downloadBlob(
        [...urls]
          .join("\n"),
        "tumblr-media-urls.txt",
        "text/plain;charset=utf-8"
      );
      console.log(
        `💾 Exported ${urls.size} unique media URLs.`
      );
    };
  window.copyTumblrAuthors =
    async () => {
      const values =
        [...authors]
          .sort();
      await navigator
        .clipboard
        .writeText(
          values.join("\n")
        );
      console.log(
        `📋 Copied ${values.length} authors.`
      );
      return values;
    };
  window.downloadTumblrAuthors =
    () => {
      const values =
        [...authors]
          .sort();
      downloadBlob(
        values.join("\n"),
        "tumblr-authors.txt",
        "text/plain;charset=utf-8"
      );
      console.log(
        `💾 Exported ${values.length} authors.`
      );
    };
  window.tumblrCrawlerStatus =
    () => {
      const results =
        serializeResults();
      const gifCount =
        results.reduce(
          (sum, post) =>
            sum +
            post.gifs.length,
          0
        );
      const videoCount =
        results.reduce(
          (sum, post) =>
            sum +
            post.videos.length,
          0
        );
      const pictureCount =
        results.reduce(
          (sum, post) =>
            sum +
            post.pictures.length,
          0
        );
      const status = {
        running:
          active(),
        phase:
          state.phase,
        authors:
          authors.size,
        posts:
          results.length,
        gifs:
          gifCount,
        videos:
          videoCount,
        pictures:
          pictureCount,
        likeClicks:
          state.stats.likes,
        expandClicks:
          state.stats.expands,
        cycles:
          state.stats.cycles,
        currentScrollTop:
          Math.round(
            scroller.scrollTop
          ),
        currentScrollHeight:
          Math.round(
            scroller.scrollHeight
          ),
        knownFrontierTop:
          Math.round(
            state.frontier.top ||
            0
          ),
        knownFrontierHeight:
          Math.round(
            state.frontier.height ||
            0
          ),
        frontierDirty,
        checkpointKey:
          STATE_KEY
      };
      console.table(
        status
      );
      return status;
    };
  /*
   * Manually tell it:
   * "Something changed below; go inspect the frontier again."
   */
  window.forceTumblrFrontierScan =
    () => {
      frontierDirty =
        true;
      console.log(
        "🔄 Frontier refresh requested."
      );
    };
  /*
   * Deletes persistent crawler data for THIS Tumblr URL.
   */
  window.resetTumblrCrawler =
    () => {
      if (active()) {
        window.__tumblrCrawlerRun =
          null;
      }
      if (checkpointTimer) {
        clearTimeout(
          checkpointTimer
        );
        checkpointTimer =
          null;
      }
      observer.disconnect();
      scroller.removeEventListener(
        "scroll",
        onScroll
      );
      localStorage.removeItem(
        STATE_KEY
      );
      console.log(
        "🗑️ Tumblr crawler checkpoint deleted for this page."
      );
    };
  window.tumblrCrawlerConfig =
    CFG;
  window.tumblrCrawlerStateKey =
    STATE_KEY;
  /* START / RESUME */
  console.log(
    `♻️ Checkpoint loaded: ${Object.keys(state.posts).length} posts, ${authors.size} authors`
  );
  console.log(
    "Controls:"
  );
  console.log(
    "🛑 stopTumblrCrawler()"
  );
  console.log(
    "📊 tumblrCrawlerStatus()"
  );
  console.log(
    "💾 saveTumblrCheckpoint()"
  );
  console.log(
    "💾 downloadTumblrResults()"
  );
  console.log(
    "📋 copyTumblrMediaURLs()"
  );
  console.log(
    "📋 copyTumblrAuthors()"
  );
  console.log(
    "🔄 forceTumblrFrontierScan()"
  );
  /*
   * If this is the same live document and the old scroll
   * position is still reachable, continue from there.
   */
  const resumablePosition =
    (
      state.phase === "down" ||
      state.phase === "up" ||
      state.phase === "stopped"
    ) &&
    state.resumeTop > 0 &&
    scroller.scrollHeight >=
      state.resumeTop -
      scroller.clientHeight;
  if (resumablePosition) {
    console.log(
      `♻️ Resuming around ${Math.round(state.resumeTop)}px`
    );
    scroller.scrollTo({
      top:
        Math.min(
          state.resumeTop,
          scroller.scrollHeight
        ),
      behavior: "auto"
    });
    await sleep(300);
    /*
     * If we know we had already been going upward,
     * continue upward.
     *
     * A generic "stopped" state goes downward first so it
     * can safely rediscover the current frontier.
     */
    if (
      state.phase === "up"
    ) {
      await scanUp();
    } else {
      await scanDown(true);
      if (active()) {
        await scanUp();
      }
    }
  } else {
    /*
     * Page reload usually destroys Tumblr's current virtualized
     * position. Rebuild the feed, but retain all persistent
     * records from localStorage.
     */
    scroller.scrollTo({
      top: 0,
      behavior: "auto"
    });
    await sleep(250);
    collectAuthors();
    await expandVisiblePosts();
    await scanDown(false);
    if (active()) {
      await scanUp();
    }
  }
  if (!active()) {
    return;
  }
  /* MONITOR MODE
    
     Script remains alive after reaching the top.
    
     If you manually scroll farther downward and force Tumblr
     to load new content, it notices and incorporates it.
    
     It ALSO keeps routinely clicking visible Expand buttons. */
  console.log(
    "👀 Monitor mode active."
  );
  console.log(
    "You can manually scroll farther down. Newly-loaded posts will be incorporated automatically."
  );
  while (active()) {
    collectAuthors();
    touchVisibleIds();
    /*
     * Routine expansion even while otherwise idle.
     */
    await expandVisiblePosts();
    if (!active()) {
      break;
    }
    if (
      frontierExtended()
    ) {
      console.log(
        "🆕 Manual/Tumblr feed extension detected."
      );
      console.log(
        "⬇️ Incorporating newly-loaded posts..."
      );
      frontierDirty =
        false;
      /*
       * Start from wherever you manually moved the page.
       */
      await scanDown(true);
      if (!active()) {
        break;
      }
      await scanUp();
      if (!active()) {
        break;
      }
      console.log(
        "👀 Back in monitor mode."
      );
    }
    checkpoint();
    await sleep(
      CFG.monitorEvery
    );
  }
}
scanner()
SCANNER
          open $five_tmp
          echo "${CLR[7]}Press Enter once all the per-author jsons are done.${CLR[0]}"
          echo "Paste it into the Tumblr console, then run:\n  scanner()"
          sleep 3 && open -a "Google Chrome"
          echo "Useful commands:\n  tumblrCrawlerStatus()\n  saveTumblrCheckpoint()\n  stopTumblrCrawler()\n  downloadTumblrResults()\n  downloadTumblrMediaURLs()\n  downloadTumblrAuthors()\n  copyTumblrMediaURLs()\n  copyTumblrAuthors()\n  forceTumblrFrontierScan()\n  resetTumblrCrawler()"
          read "ignore?..."
          rm $five_tmp
        }
        _tu_json_two(){
          qte
          mkdir -p "$jd"
          export GETEL_SCROLL=1 
          rm -f "$two_tmp"
          for jf in *.json(N)
          do
            cat $jf >> $two_tmp && cat $jf >> $three_tmp && mv $jf $jd
          done
          for jf in ${jd}/*.json(N)
          do
            cat $jf >> $two_tmp && cat $jf >> $three_tmp && mv $jf $jd
          done
          if [[ ! -s "$two_tmp" ]]
          then
            echo "No json found — run step 1 first."
            return 1
          fi
          perl -i -0pe 's|    "authorURL": "https|authorURL": "\nhttps|g' "$two_tmp"
          perl -i -0pe 's|"|\n"\n|g' "$two_tmp"
          sed -i '' '/permalink/d' "${two_tmp}"
          sed -i '' '/^http/!d' "${two_tmp}"
          for ext in png pnj jpeg jpg mov mp4 m4v gif gifv avif webp
          do
            sed -i '' "/${ext}\$/d" "$two_tmp"
          done
          awk -F'/' 'NF==4 || (NF==5 && $5=="")' "$two_tmp" > tmp && mv tmp "$two_tmp"
          rdl "$two_tmp" && srt "$two_tmp"
          authors="3_${init}_authors.txt" 
          mv "$two_tmp" "$authors"
          read "tu_slug?Give a term to add to the search URL for each author's blog (i.e. 'averyanov'): "
          [[ -z "$tu_slug" ]] && {
            echo "No slug given."
            return 1
          }
          perl -i -0pe "s|\n|/search/${tu_slug}\n|g" "${authors}"
          open $authors
          open -a Terminal
          sleep 1
          echo "Next I need you to run this script in the chrome console for each tab."
          touch $five_tmp
          cat <<'PER_BLOG_SCRAPER' > $five_tmp
INSTRUCTIONS:
╔════════════════════════════════════════════════════════════════════════════════════╗
║ 1. Paste this into the chrome console for each link                                ║
║ 2. Download all the jsons from each tab                                            ║
║ 3. Return to the main terminal window                                              ║
║ 4. Press 'Enter once you have completed these steps.                               ║
╚════════════════════════════════════════════════════════════════════════════════════╝ 

async function scanner_two(options = {}) {
  const CFG = Object.assign({
    scrollFraction: 0.82,
    scrollWait: 180,
    expandWait: 60,
    afterLikeBatchWait: 120,
    bottomStableRounds: 4,
    topStableRounds: 3,
    bottomSettleWait: 350,
    monitorEvery: 800,
    checkpointEvery: 8000,
    autoDownloadInitial: true,
    autoDownloadEveryCycle: false
  }, options);
  const sleep = ms =>
    new Promise(resolve => setTimeout(resolve, ms));
  /* =========================================================
     RUN TOKEN
     ========================================================= */
  const RUN_ID =
    Symbol("tumblrCrawlerRunTwo");
  window.__tumblrCrawlerRunTwo =
    RUN_ID;
  const active = () =>
    window.__tumblrCrawlerRunTwo === RUN_ID;
  /* =========================================================
     REAL SCROLL TARGET DETECTION
     IMPORTANT:
     [data-testid="scroll-container"] is the virtual timeline
     container, but it is not necessarily the element whose
     scrollTop moves.
     Find the nearest ancestor that is ACTUALLY scrollable.
     ========================================================= */
  const timeline =
    document.querySelector(
      '[data-testid="scroll-container"]'
    );
  function findRealScroller(start) {
    let node =
      start;
    while (
      node &&
      node !== document.body &&
      node !== document.documentElement
    ) {
      const style =
        getComputedStyle(
          node
        );
      const overflowY =
        style.overflowY;
      const allowsScroll =
        overflowY === "auto" ||
        overflowY === "scroll" ||
        overflowY === "overlay";
      if (
        allowsScroll &&
        node.scrollHeight >
          node.clientHeight + 2
      ) {
        return node;
      }
      node =
        node.parentElement;
    }
    return (
      document.scrollingElement ||
      document.documentElement
    );
  }
  const scroller =
    findRealScroller(
      timeline
    );
  const documentScroller =
    scroller === document.body ||
    scroller === document.documentElement ||
    scroller === document.scrollingElement;
  function getScrollTop() {
    if (documentScroller) {
      return (
        window.scrollY ||
        document.documentElement.scrollTop ||
        document.body.scrollTop ||
        0
      );
    }
    return scroller.scrollTop;
  }
  function getScrollHeight() {
    if (documentScroller) {
      return Math.max(
        document.body.scrollHeight,
        document.documentElement.scrollHeight
      );
    }
    return scroller.scrollHeight;
  }
  function getClientHeight() {
    if (documentScroller) {
      return window.innerHeight;
    }
    return scroller.clientHeight;
  }
  function scrollToY(
    top
  ) {
    if (documentScroller) {
      window.scrollTo({
        top,
        behavior: "auto"
      });
    } else {
      scroller.scrollTo({
        top,
        behavior: "auto"
      });
    }
  }
  function scrollByY(
    amount
  ) {
    if (documentScroller) {
      window.scrollBy({
        top: amount,
        behavior: "auto"
      });
    } else {
      scroller.scrollBy({
        top: amount,
        behavior: "auto"
      });
    }
  }
  console.log(
    "🧭 Timeline:",
    timeline
  );
  console.log(
    "🧭 Actual scrolling element:",
    scroller
  );
  console.log(
    `🧭 Initial position: ${Math.round(getScrollTop())} / ${Math.round(getScrollHeight())}`
  );
  /* =========================================================
     KEEP THE OLD CHECKPOINT
     ========================================================= */
  const PAGE_KEY =
    location.pathname +
    location.search;
  /*
   * IMPORTANT:
   * Go back to the SAME namespace that contained your
   * existing 128/136 records.
   */
  const STATE_KEY =
    "tumblrCrawler:v8:" +
    PAGE_KEY;
  const makeFreshState = () => ({
    version: 8,
    page:
      PAGE_KEY,
    phase:
      "new",
    resumeTop:
      0,
    frontier: {
      top: 0,
      height: 0,
      updatedAt: null
    },
    authors: [],
    posts: {},
    stats: {
      likes: 0,
      expands: 0,
      cycles: 0
    },
    createdAt:
      new Date().toISOString(),
    updatedAt:
      new Date().toISOString()
  });
  let state;
  try {
    const saved =
      JSON.parse(
        localStorage.getItem(
          STATE_KEY
        )
      );
    state =
      saved &&
      saved.version === 8 &&
      saved.page === PAGE_KEY
        ? saved
        : makeFreshState();
  } catch (err) {
    console.warn(
      "⚠️ Existing checkpoint could not be parsed.",
      err
    );
    state =
      makeFreshState();
  }
  state.posts ||= {};
  state.authors ||= [];
  state.stats ||= {
    likes: 0,
    expands: 0,
    cycles: 0
  };
  state.frontier ||= {
    top: 0,
    height: 0,
    updatedAt: null
  };
  const authors =
    new Set(
      state.authors
    );
  const seenLiveIds =
    new Set(
      Object
        .values(
          state.posts
        )
        .map(
          record =>
            record?.postId
        )
        .filter(Boolean)
    );
  const clickedExpandNodes =
    new WeakSet();
  const recentLikeClicks =
    new Map();
  let frontierDirty =
    false;
  let checkpointTimer =
    null;
  let quotaWarned =
    false;
  /* =========================================================
     PERSISTENCE
     ========================================================= */
  function writeCheckpoint() {
    state.authors =
      [...authors];
    state.resumeTop =
      scroller.scrollTop;
    state.updatedAt =
      new Date()
        .toISOString();
    try {
      localStorage.setItem(
        STATE_KEY,
        JSON.stringify(
          state
        )
      );
    } catch (err) {
      if (!quotaWarned) {
        quotaWarned =
          true;
        console.warn(
          "⚠️ Could not save Tumblr checkpoint. localStorage may be full.",
          err
        );
      }
    }
  }
  function checkpoint(
    force = false
  ) {
    if (force) {
      if (
        checkpointTimer
      ) {
        clearTimeout(
          checkpointTimer
        );
        checkpointTimer =
          null;
      }
      writeCheckpoint();
      return;
    }
    if (
      checkpointTimer
    ) {
      return;
    }
    checkpointTimer =
      setTimeout(() => {
        checkpointTimer =
          null;
        writeCheckpoint();
      }, CFG.checkpointEvery);
  }
  /* =========================================================
     URL / POST HELPERS
     ========================================================= */
  function absoluteURL(
    url
  ) {
    if (!url) {
      return null;
    }
    try {
      return new URL(
        url,
        location.href
      ).href;
    } catch {
      return url;
    }
  }
  function getPostElement(
    el
  ) {
    if (!el) {
      return null;
    }
    return (
      el.closest?.(
        '[data-id]'
      ) ||
      el.closest?.(
        '[data-cell-id*="-post-"]'
      ) ||
      null
    );
  }
  function getPostId(
    el
  ) {
    const post =
      getPostElement(
        el
      );
    if (!post) {
      return null;
    }
    const id =
      post.getAttribute(
        "data-id"
      );
    if (id) {
      return id;
    }
    const raw =
      post.getAttribute(
        "data-cell-id"
      ) || "";
    const match =
      raw.match(
        /-post-(\d+)$/
      );
    return match
      ? match[1]
      : raw || null;
  }
  function allMountedArticles() {
    return [
      ...new Set(
        document.querySelectorAll(
          `
          [data-id] article,
          [data-cell-id*="-post-"] article
          `
        )
      )
    ];
  }
  function visibleArticles() {
    const articles =
      allMountedArticles();
    const viewportHeight =
      scroller.clientHeight ||
      window.innerHeight;
    const margin =
      viewportHeight *
      0.75;
    const isDocumentScroller =
      scroller ===
        document.scrollingElement ||
      scroller ===
        document.documentElement ||
      scroller ===
        document.body;
    const sr =
      isDocumentScroller
        ? {
            top: 0,
            bottom:
              window.innerHeight
          }
        : scroller
            .getBoundingClientRect();
    return articles
      .filter(article => {
        const r =
          article
            .getBoundingClientRect();
        return (
          r.bottom >=
            sr.top -
              margin &&
          r.top <=
            sr.bottom +
              margin
        );
      });
  }
  function touchMountedIds() {
    for (
      const article
      of allMountedArticles()
    ) {
      const id =
        getPostId(
          article
        );
      if (id) {
        seenLiveIds.add(
          id
        );
      }
    }
  }
  function collectAuthors() {
    document
      .querySelectorAll(
        'article a[rel="author"]'
      )
      .forEach(a => {
        const name =
          a.textContent
            .trim();
        if (name) {
          authors.add(
            name
          );
        }
      });
  }
  /* =========================================================
     SRCSET
     ========================================================= */
  function bestSrcsetURL(
    srcset
  ) {
    if (!srcset) {
      return null;
    }
    const candidates =
      srcset
        .split(",")
        .map(entry => {
          const parts =
            entry
              .trim()
              .split(/\s+/);
          if (
            !parts[0]
          ) {
            return null;
          }
          const url =
            absoluteURL(
              parts[0]
            );
          const descriptor =
            parts[1] || "";
          let score =
            1;
          let match =
            descriptor.match(
              /^([\d.]+)w$/
            );
          if (match) {
            score =
              parseFloat(
                match[1]
              );
          } else {
            match =
              descriptor.match(
                /^([\d.]+)x$/
              );
            if (match) {
              score =
                parseFloat(
                  match[1]
                ) *
                100000;
            }
          }
          return {
            url,
            score
          };
        })
        .filter(Boolean);
    if (
      !candidates.length
    ) {
      return null;
    }
    candidates.sort(
      (a, b) =>
        b.score -
        a.score
    );
    return candidates[0]
      .url;
  }
  function bestImageURL(
    img
  ) {
    const best =
      bestSrcsetURL(
        img.getAttribute(
          "srcset"
        )
      );
    if (best) {
      return best;
    }
    return absoluteURL(
      img.currentSrc ||
      img.getAttribute(
        "src"
      ) ||
      img.getAttribute(
        "data-src"
      )
    );
  }
  function isGifURL(
    url
  ) {
    if (!url) {
      return false;
    }
    try {
      const path =
        new URL(
          url,
          location.href
        )
          .pathname
          .toLowerCase();
      return (
        path.endsWith(
          ".gif"
        ) ||
        path.endsWith(
          ".gifv"
        )
      );
    } catch {
      return /\.(gif|gifv)(?:\?|$)/i
        .test(
          url
        );
    }
  }
  /* =========================================================
     MEDIA
     ========================================================= */
  function snapshotMedia(
    article
  ) {
    const gifs =
      new Set();
    const pictures =
      new Set();
    const videos =
      new Set();
    const imageNodes =
      new Set();
    /*
     * Prefer Tumblr's semantic
     * post-image wrapper.
     */
    article
      .querySelectorAll(
        'button[aria-label="Image"] img'
      )
      .forEach(img => {
        imageNodes.add(
          img
        );
      });
    /*
     * Fallback for images not wrapped
     * in the Image button.
     */
    article
      .querySelectorAll(
        "img"
      )
      .forEach(img => {
        /*
         * Reject header/avatar imagery.
         */
        if (
          img.closest(
            "header"
          )
        ) {
          return;
        }
        if (
          img.closest(
            `
            [aria-label="Avatar"],
            [aria-label="avatar"]
            `
          )
        ) {
          return;
        }
        const r =
          img
            .getBoundingClientRect();
        const width =
          img.naturalWidth ||
          r.width ||
          0;
        const height =
          img.naturalHeight ||
          r.height ||
          0;
        /*
         * Reject obvious tiny
         * icon/avatar imagery.
         */
        if (
          width &&
          height &&
          width < 100 &&
          height < 100
        ) {
          return;
        }
        imageNodes.add(
          img
        );
      });
    for (
      const img
      of imageNodes
    ) {
      const url =
        bestImageURL(
          img
        );
      if (!url) {
        continue;
      }
      if (
        isGifURL(
          url
        )
      ) {
        gifs.add(
          url
        );
      } else {
        pictures.add(
          url
        );
      }
    }
    /*
     * PICTURE SOURCE
     */
    article
      .querySelectorAll(
        "picture source[srcset]"
      )
      .forEach(source => {
        if (
          source.closest(
            "header"
          )
        ) {
          return;
        }
        if (
          source.closest(
            `
            [aria-label="Avatar"],
            [aria-label="avatar"]
            `
          )
        ) {
          return;
        }
        const url =
          bestSrcsetURL(
            source.getAttribute(
              "srcset"
            )
          );
        if (!url) {
          return;
        }
        if (
          isGifURL(
            url
          )
        ) {
          gifs.add(
            url
          );
        } else {
          pictures.add(
            url
          );
        }
      });
    /*
     * VIDEO
     */
    article
      .querySelectorAll(
        "video"
      )
      .forEach(video => {
        const direct =
          video.getAttribute(
            "src"
          );
        if (direct) {
          videos.add(
            absoluteURL(
              direct
            )
          );
        }
        if (
          video.currentSrc
        ) {
          videos.add(
            absoluteURL(
              video.currentSrc
            )
          );
        }
        video
          .querySelectorAll(
            "source[src]"
          )
          .forEach(source => {
            const src =
              source.getAttribute(
                "src"
              );
            if (src) {
              videos.add(
                absoluteURL(
                  src
                )
              );
            }
          });
      });
    return {
      gifs:
        [...gifs],
      videos:
        [...videos],
      pictures:
        [...pictures]
    };
  }
  /* =========================================================
     MERGING
     ========================================================= */
  function mergeUnique(
    existing,
    incoming
  ) {
    const set =
      new Set(
        existing || []
      );
    for (
      const value
      of incoming || []
    ) {
      if (value) {
        set.add(
          value
        );
      }
    }
    return [
      ...set
    ];
  }
  function mergeMedia(
    record,
    media
  ) {
    record.gifs =
      mergeUnique(
        record.gifs,
        media.gifs
      );
    record.videos =
      mergeUnique(
        record.videos,
        media.videos
      );
    record.pictures =
      mergeUnique(
        record.pictures,
        media.pictures
      );
  }
  /* =========================================================
     POST RECORD
     ========================================================= */
  function ensureRecord(
    article
  ) {
    const postId =
      getPostId(
        article
      );
    const authorEl =
      article.querySelector(
        'a[rel="author"]'
      );
    const permalinkEl =
      article.querySelector(
        'a[rel="bookmark"]'
      );
    const author =
      authorEl
        ?.textContent
        .trim() ||
      null;
    const authorURL =
      absoluteURL(
        authorEl
          ?.getAttribute(
            "href"
          )
      );
    const permalink =
      absoluteURL(
        permalinkEl
          ?.getAttribute(
            "href"
          )
      );
    const key =
      postId ||
      permalink;
    if (!key) {
      return null;
    }
    if (
      !state.posts[key]
    ) {
      state.posts[key] = {
        postId,
        author,
        authorURL,
        permalink,
        gifs: [],
        videos: [],
        pictures: [],
        likedByScriptCount:
          0,
        firstSeenAt:
          new Date()
            .toISOString(),
        lastSeenAt:
          new Date()
            .toISOString()
      };
    }
    const record =
      state.posts[key];
    if (
      !record.postId &&
      postId
    ) {
      record.postId =
        postId;
    }
    if (
      !record.author &&
      author
    ) {
      record.author =
        author;
    }
    if (
      !record.authorURL &&
      authorURL
    ) {
      record.authorURL =
        authorURL;
    }
    if (
      !record.permalink &&
      permalink
    ) {
      record.permalink =
        permalink;
    }
    record.lastSeenAt =
      new Date()
        .toISOString();
    if (author) {
      authors.add(
        author
      );
    }
    if (postId) {
      seenLiveIds.add(
        postId
      );
    }
    return record;
  }
  /* =========================================================
     IMMEDIATE CAPTURE
     Core virtualization fix.
     Tumblr only keeps a limited number of posts mounted.
     Save each article while it still exists.
     ========================================================= */
  function captureArticleNow(
    article
  ) {
    if (
      !article ||
      !article.isConnected
    ) {
      return null;
    }
    const record =
      ensureRecord(
        article
      );
    if (!record) {
      return null;
    }
    mergeMedia(
      record,
      snapshotMedia(
        article
      )
    );
    return record;
  }
  /*
   * Capture EVERY mounted post,
   * not only viewport-visible posts.
   *
   * If Tumblr has N posts mounted,
   * save all N before scrolling again.
   */
  function captureMountedPosts() {
    let captured =
      0;
    for (
      const article
      of allMountedArticles()
    ) {
      if (
        captureArticleNow(
          article
        )
      ) {
        captured++;
      }
    }
    collectAuthors();
    touchMountedIds();
    checkpoint();
    return captured;
  }
  /* =========================================================
     EXPAND
     ========================================================= */
  function getExpandButtons() {
    return [
      ...document.querySelectorAll(
        "article button"
      )
    ]
      .filter(button => {
        if (
          !button.isConnected ||
          button.disabled ||
          clickedExpandNodes.has(
            button
          )
        ) {
          return false;
        }
        const text =
          button.textContent
            .trim()
            .replace(
              /\s+/g,
              " "
            );
        const aria =
          (
            button.getAttribute(
              "aria-label"
            ) || ""
          )
            .trim();
        return (
          text === "Expand" ||
          text === "Show more" ||
          text === "Read more" ||
          aria === "Expand" ||
          aria === "Show more" ||
          aria === "Read more"
        );
      });
  }
  async function expandMountedPosts() {
    let total =
      0;
    for (
      let round = 0;
      round < 4 &&
      active();
      round++
    ) {
      const buttons =
        getExpandButtons();
      if (
        !buttons.length
      ) {
        break;
      }
      for (
        const button
        of buttons
      ) {
        if (!active()) {
          return total;
        }
        if (
          !button.isConnected ||
          button.disabled
        ) {
          continue;
        }
        clickedExpandNodes.add(
          button
        );
        const postId =
          getPostId(
            button
          );
        button.click();
        total++;
        state.stats.expands++;
        console.log(
          `📖 Expand${
            postId
              ? ` — ${postId}`
              : ""
          }`
        );
        await sleep(
          CFG.expandWait
        );
      }
    }
    /*
     * Expansion may reveal new media.
     */
    if (total) {
      captureMountedPosts();
      checkpoint();
    }
    return total;
  }
  /* =========================================================
     PROCESS CURRENT DOM
     IMPORTANT:
     This runs WHILE SCROLLING DOWN.
     Order:
       1. capture mounted posts
       2. expand
       3. capture expanded content
       4. like mounted posts
       5. capture again after rerender
     ========================================================= */
  async function processCurrentPosts() {
    if (!active()) {
      return;
    }
    /*
     * Save everything before touching React.
     */
    captureMountedPosts();
    /*
     * Expand currently mounted posts.
     */
    await expandMountedPosts();
    if (!active()) {
      return;
    }
    /*
     * Capture anything expansion revealed.
     */
    captureMountedPosts();
    /*
     * Mass-like every currently
     * mounted unliked post.
     */
    const likeButtons = [
      ...document.querySelectorAll(
        `
        article
        button[aria-label="Like"]:not([aria-disabled="true"])
        `
      )
    ];
    let batchLiked =
      0;
    for (
      const like
      of likeButtons
    ) {
      if (!active()) {
        return;
      }
      if (
        !like.isConnected ||
        like.getAttribute(
          "aria-label"
        ) !== "Like"
      ) {
        continue;
      }
      const article =
        like.closest(
          "article"
        );
      /*
       * Save this exact post immediately
       * before clicking Like.
       */
      const record =
        article
          ? captureArticleNow(
              article
            )
          : null;
      const postId =
        getPostId(
          like
        );
      const key =
        postId ||
        record?.permalink ||
        null;
      /*
       * React may not change
       * Like -> Unlike instantly.
       */
      if (key) {
        const last =
          recentLikeClicks
            .get(
              key
            ) ||
          0;
        if (
          Date.now() -
            last <
          2500
        ) {
          continue;
        }
        recentLikeClicks.set(
          key,
          Date.now()
        );
      }
      like.click();
      state.stats.likes++;
      batchLiked++;
      if (record) {
        record.likedByScriptCount =
          (
            record.likedByScriptCount ||
            0
          ) +
          1;
      }
    }
    if (batchLiked) {
      console.log(
        `❤️ Mass-liked ${batchLiked} currently mounted posts`
      );
      await sleep(
        CFG.afterLikeBatchWait
      );
    }
    if (!active()) {
      return;
    }
    /*
     * React may have remounted posts,
     * or lazy media may now be available.
     */
    captureMountedPosts();
    console.log(
      `📥 Captured mounted DOM | 💾 ${Object.keys(state.posts).length} posts total`
    );
  }
  /* =========================================================
     FRONTIER
     ========================================================= */
  function frontierExtended() {
    return frontierDirty;
  }
  /* =========================================================
     MUTATION OBSERVER
     EXTRA virtualization safety net.
     If Tumblr mounts an article between normal
     scan iterations, capture it immediately.
     ========================================================= */
  const observer =
    new MutationObserver(
      mutations => {
        if (!active()) {
          return;
        }
        const oldFrontier =
          state.frontier.top ||
          0;
        const nearKnownBottom =
          oldFrontier >
            0 &&
          scroller.scrollTop >=
            oldFrontier -
              scroller.clientHeight *
                2;
        let capturedSomething =
          false;
        for (
          const mutation
          of mutations
        ) {
          for (
            const node
            of mutation.addedNodes
          ) {
            if (
              !(
                node instanceof
                Element
              )
            ) {
              continue;
            }
            const candidates =
              [];
            if (
              node.matches?.(
                "article"
              )
            ) {
              candidates.push(
                node
              );
            }
            node
              .querySelectorAll?.(
                "article"
              )
              .forEach(
                article => {
                  candidates.push(
                    article
                  );
                }
              );
            for (
              const article
              of candidates
            ) {
              const id =
                getPostId(
                  article
                );
              if (!id) {
                continue;
              }
              const isNew =
                !seenLiveIds.has(
                  id
                );
              /*
               * Capture immediately.
               */
              const record =
                captureArticleNow(
                  article
                );
              if (record) {
                capturedSomething =
                  true;
              }
              if (isNew) {
                seenLiveIds.add(
                  id
                );
                console.log(
                  `📥 Mounted + captured: ${id}`
                );
                if (
                  nearKnownBottom
                ) {
                  frontierDirty =
                    true;
                  console.log(
                    `🆕 New Tumblr post mounted near/beyond frontier: ${id}`
                  );
                }
              }
            }
          }
        }
        if (
          capturedSomething
        ) {
          checkpoint();
        }
      }
    );
  observer.observe(
    scroller ||
    document.body,
    {
      childList: true,
      subtree: true
    }
  );
  /* =========================================================
     MANUAL SCROLL DETECTOR
     ========================================================= */
  function onScroll() {
    if (!active()) {
      return;
    }
    const oldFrontier =
      state.frontier.top ||
      0;
    if (
      oldFrontier &&
      scroller.scrollTop >
        oldFrontier +
          120
    ) {
      frontierDirty =
        true;
    }
  }
  scroller.addEventListener(
    "scroll",
    onScroll,
    {
      passive: true
    }
  );
  /* =========================================================
     DOWNWARD PASS
     THIS IS THE MAIN CHANGE.
     Save current mounted DOM
       ↓
     scroll
       ↓
     save newly-mounted DOM
       ↓
     scroll
       ↓
     repeat
     Never depend on old posts still existing later.
     ========================================================= */
  async function scanDown(
    fromCurrent = false
  ) {
    state.phase =
      "down";
    if (!fromCurrent) {
      scroller.scrollTo({
        top: 0,
        behavior: "auto"
      });
      await sleep(
        300
      );
    }
    console.log(
      "⬇️ scanner_two scanning downward AND saving posts before Tumblr virtualizes them away..."
    );
    let stable =
      0;
    let lastTop =
      -1;
    let lastHeight =
      -1;
    let lastSeenCount =
      -1;
    let lastPostCount =
      -1;
    while (
      active() &&
      stable <
        CFG.bottomStableRounds
    ) {
      /*
       * =====================================================
       * SAVE CURRENT DOM BEFORE SCROLLING
       * =====================================================
       */
      await processCurrentPosts();
      if (!active()) {
        return;
      }
      const beforePostCount =
        Object.keys(
          state.posts
        ).length;
      /*
       * Move less than one viewport
       * so mounted ranges overlap.
       */
      const step =
        Math.max(
          400,
          Math.floor(
            scroller.clientHeight *
              CFG.scrollFraction
          )
        );
      scroller.scrollBy({
        top:
          step,
        behavior:
          "auto"
      });
      await sleep(
        CFG.scrollWait
      );
      /*
       * =====================================================
       * SAVE NEW DOM IMMEDIATELY AFTER SCROLLING
       * =====================================================
       */
      await processCurrentPosts();
      if (!active()) {
        return;
      }
      const top =
        scroller.scrollTop;
      const height =
        scroller.scrollHeight;
      const currentPostCount =
        Object.keys(
          state.posts
        ).length;
      const atBottom =
        top +
          scroller.clientHeight >=
        height -
          15;
      if (
        currentPostCount >
        beforePostCount
      ) {
        console.log(
          `📥 +${
            currentPostCount -
            beforePostCount
          } newly recorded posts`
        );
      }
      console.log(
        `⬇️ ${Math.round(top)}px | 💾 ${currentPostCount} posts | ❤️ ${state.stats.likes}`
      );
      if (atBottom) {
        /*
         * Give Tumblr time to append
         * another virtualized batch.
         */
        await sleep(
          CFG.bottomSettleWait
        );
        /*
         * Capture anything loaded
         * during the wait.
         */
        await processCurrentPosts();
        if (!active()) {
          return;
        }
        /*
         * Jump to the newest
         * exact bottom.
         */
        scroller.scrollTo({
          top:
            scroller.scrollHeight,
          behavior:
            "auto"
        });
        await sleep(
          CFG.scrollWait
        );
        /*
         * Capture exact-bottom DOM.
         */
        await processCurrentPosts();
        if (!active()) {
          return;
        }
        const newTop =
          scroller.scrollTop;
        const newHeight =
          scroller.scrollHeight;
        const seenCount =
          seenLiveIds.size;
        const newPostCount =
          Object.keys(
            state.posts
          ).length;
        /*
         * Bottom is stable only if:
         *
         * - scrollTop unchanged
         * - scrollHeight unchanged
         * - mounted-ID count unchanged
         * - persistent saved-post count unchanged
         */
        if (
          newTop ===
            lastTop &&
          newHeight ===
            lastHeight &&
          seenCount ===
            lastSeenCount &&
          newPostCount ===
            lastPostCount
        ) {
          stable++;
        } else {
          stable =
            0;
        }
        lastTop =
          newTop;
        lastHeight =
          newHeight;
        lastSeenCount =
          seenCount;
        lastPostCount =
          newPostCount;
      } else {
        stable =
          0;
        lastTop =
          top;
        lastHeight =
          height;
        lastSeenCount =
          seenLiveIds.size;
        lastPostCount =
          currentPostCount;
      }
      state.resumeTop =
        scroller.scrollTop;
      checkpoint();
    }
    if (!active()) {
      return;
    }
    /* =====================================================
       EXACT-BOTTOM FINAL CAPTURE
       ===================================================== */
    scroller.scrollTo({
      top:
        scroller.scrollHeight,
      behavior:
        "auto"
    });
    await sleep(
      250
    );
    await processCurrentPosts();
    if (!active()) {
      return;
    }
    /*
     * Expansion / lazy loading may
     * have changed scrollHeight.
     */
    scroller.scrollTo({
      top:
        scroller.scrollHeight,
      behavior:
        "auto"
    });
    await sleep(
      200
    );
    await processCurrentPosts();
    if (!active()) {
      return;
    }
    state.frontier = {
      top:
        scroller.scrollTop,
      height:
        scroller.scrollHeight,
      updatedAt:
        new Date()
          .toISOString()
    };
    frontierDirty =
      false;
    state.phase =
      "up";
    checkpoint(
      true
    );
    console.log(
      `🏁 Frontier: ${Math.round(state.frontier.top)} / ${Math.round(state.frontier.height)}`
    );
    console.log(
      `💾 ${Object.keys(state.posts).length} posts saved during/down through the feed`
    );
  }
  /* =========================================================
     UPWARD CLEANUP PASS
     Downward scan already owns the important capture work.
     Upward pass is now a second-chance cleanup for:
       - lazy media
       - expanded content
       - anything Tumblr remounts
     ========================================================= */
  async function scanUp() {
    state.phase =
      "up";
    let stableTop =
      0;
    console.log(
      "⬆️ Cleanup pass: CAPTURE → EXPAND → LIKE → MEDIA while moving upward"
    );
    while (
      active() &&
      stableTop <
        CFG.topStableRounds
    ) {
      await processCurrentPosts();
      if (!active()) {
        return;
      }
      if (
        frontierExtended()
      ) {
        console.log(
          "🆕 Feed extended beyond the previous frontier."
        );
        console.log(
          "↩️ Moving down to incorporate newly-loaded posts..."
        );
        frontierDirty =
          false;
        await scanDown(
          true
        );
        if (!active()) {
          return;
        }
        stableTop =
          0;
        continue;
      }
      const oldTop =
        scroller.scrollTop;
      const step =
        Math.max(
          400,
          Math.floor(
            scroller.clientHeight *
              CFG.scrollFraction
          )
        );
      scroller.scrollBy({
        top:
          -step,
        behavior:
          "auto"
      });
      await sleep(
        CFG.scrollWait
      );
      /*
       * Capture the upward-mounted
       * window immediately too.
       */
      captureMountedPosts();
      const newTop =
        scroller.scrollTop;
      console.log(
        `⬆️ ${Math.round(newTop)}px | ❤️ ${state.stats.likes} | 💾 ${Object.keys(state.posts).length}`
      );
      if (
        newTop <=
          1 ||
        newTop ===
          oldTop
      ) {
        stableTop++;
      } else {
        stableTop =
          0;
      }
      state.resumeTop =
        newTop;
      checkpoint();
    }
    if (!active()) {
      return;
    }
    /*
     * Exact top.
     */
    scroller.scrollTo({
      top: 0,
      behavior: "auto"
    });
    await sleep(
      250
    );
    await processCurrentPosts();
    if (!active()) {
      return;
    }
    state.stats.cycles++;
    state.phase =
      "monitor";
    state.resumeTop =
      0;
    checkpoint(
      true
    );
    console.log(
      `✅ Full crawl cycle ${state.stats.cycles} complete.`
    );
    console.log(
      `👤 Authors: ${authors.size}`
    );
    console.log(
      `📖 Expand clicks: ${state.stats.expands}`
    );
    console.log(
      `❤️ Like clicks: ${state.stats.likes}`
    );
    console.log(
      `💾 Posts recorded: ${Object.keys(state.posts).length}`
    );
    if (
      CFG.autoDownloadEveryCycle ||
      (
        CFG.autoDownloadInitial &&
        state.stats.cycles === 1
      )
    ) {
      window
        .downloadTumblrResults();
    }
  }
  /* =========================================================
     SERIALIZATION
     ========================================================= */
  function serializeResults() {
    return Object
      .values(
        state.posts
      )
      .map(record => ({
        postId:
          record.postId,
        author:
          record.author,
        authorURL:
          record.authorURL,
        permalink:
          record.permalink,
        likedByScriptCount:
          record.likedByScriptCount ||
          0,
        gifs:
          record.gifs ||
          [],
        videos:
          record.videos ||
          [],
        pictures:
          record.pictures ||
          [],
        firstSeenAt:
          record.firstSeenAt,
        lastSeenAt:
          record.lastSeenAt
      }));
  }
  function downloadBlob(
    text,
    filename,
    type
  ) {
    const blob =
      new Blob(
        [text],
        {
          type
        }
      );
    const url =
      URL.createObjectURL(
        blob
      );
    const a =
      document.createElement(
        "a"
      );
    a.href =
      url;
    a.download =
      filename;
    document.body
      .appendChild(
        a
      );
    a.click();
    a.remove();
    setTimeout(
      () => {
        URL.revokeObjectURL(
          url
        );
      },
      2000
    );
  }
  /* =========================================================
     PUBLIC CONTROL TOOLS
     ========================================================= */
  const stopCrawler =
    () => {
      if (!active()) {
        console.log(
          "ℹ️ scanner_two is already stopped."
        );
        return;
      }
      window.__tumblrCrawlerRunTwo =
        null;
      state.phase =
        "stopped";
      checkpoint(
        true
      );
      observer.disconnect();
      scroller.removeEventListener(
        "scroll",
        onScroll
      );
      console.log(
        "🛑 scanner_two stopped and checkpoint saved."
      );
      console.log(
        "♻️ Resume later with: scanner_two()"
      );
    };
  window.stopTumblrCrawlerTwo =
    stopCrawler;
  window.stopTumblrCrawler =
    stopCrawler;
  window.stopTumblrScan =
    stopCrawler;
  window.saveTumblrCheckpoint =
    () => {
      captureMountedPosts();
      checkpoint(
        true
      );
      console.log(
        "💾 scanner_two checkpoint saved."
      );
    };
  window.getTumblrMediaResults =
    () =>
      serializeResults();
  window.downloadTumblrResults =
    () => {
      captureMountedPosts();
      checkpoint(
        true
      );
      const results =
        serializeResults();
      window.tumblrMediaResults =
        results;
      const stamp =
        new Date()
          .toISOString()
          .replace(
            /[:.]/g,
            "-"
          );
      downloadBlob(
        JSON.stringify(
          results,
          null,
          2
        ),
        `tumblr-media-${stamp}.json`,
        "application/json;charset=utf-8"
      );
      console.log(
        `💾 Exported ${results.length} Tumblr post records.`
      );
      return results;
    };
  window.copyTumblrMediaURLs =
    async () => {
      captureMountedPosts();
      const urls =
        new Set();
      for (
        const post
        of serializeResults()
      ) {
        post.gifs
          .forEach(
            url =>
              urls.add(
                url
              )
          );
        post.videos
          .forEach(
            url =>
              urls.add(
                url
              )
          );
        post.pictures
          .forEach(
            url =>
              urls.add(
                url
              )
          );
      }
      const values =
        [...urls];
      await navigator
        .clipboard
        .writeText(
          values.join(
            "\n"
          )
        );
      console.log(
        `📋 Copied ${values.length} unique media URLs.`
      );
      return values;
    };
  window.downloadTumblrMediaURLs =
    () => {
      captureMountedPosts();
      const urls =
        new Set();
      for (
        const post
        of serializeResults()
      ) {
        [
          ...post.gifs,
          ...post.videos,
          ...post.pictures
        ]
          .forEach(
            url => {
              urls.add(
                url
              );
            }
          );
      }
      downloadBlob(
        [...urls]
          .join(
            "\n"
          ),
        "tumblr-media-urls.txt",
        "text/plain;charset=utf-8"
      );
      console.log(
        `💾 Exported ${urls.size} unique media URLs.`
      );
    };
  window.copyTumblrAuthors =
    async () => {
      collectAuthors();
      const values =
        [...authors]
          .sort();
      await navigator
        .clipboard
        .writeText(
          values.join(
            "\n"
          )
        );
      console.log(
        `📋 Copied ${values.length} authors.`
      );
      return values;
    };
  window.downloadTumblrAuthors =
    () => {
      collectAuthors();
      const values =
        [...authors]
          .sort();
      downloadBlob(
        values.join(
          "\n"
        ),
        "tumblr-authors.txt",
        "text/plain;charset=utf-8"
      );
      console.log(
        `💾 Exported ${values.length} authors.`
      );
    };
  window.tumblrCrawlerStatus =
    () => {
      /*
       * Save whatever happens to be mounted
       * at the exact moment status is requested.
       */
      captureMountedPosts();
      const results =
        serializeResults();
      const gifCount =
        results.reduce(
          (
            sum,
            post
          ) =>
            sum +
            post.gifs.length,
          0
        );
      const videoCount =
        results.reduce(
          (
            sum,
            post
          ) =>
            sum +
            post.videos.length,
          0
        );
      const pictureCount =
        results.reduce(
          (
            sum,
            post
          ) =>
            sum +
            post.pictures.length,
          0
        );
      const status = {
        scanner:
          "scanner_two",
        running:
          active(),
        phase:
          state.phase,
        authors:
          authors.size,
        posts:
          results.length,
        gifs:
          gifCount,
        videos:
          videoCount,
        pictures:
          pictureCount,
        likeClicks:
          state.stats.likes,
        expandClicks:
          state.stats.expands,
        cycles:
          state.stats.cycles,
        mountedArticles:
          allMountedArticles()
            .length,
        visibleArticles:
          visibleArticles()
            .length,
        currentScrollTop:
          Math.round(
            scroller.scrollTop
          ),
        currentScrollHeight:
          Math.round(
            scroller.scrollHeight
          ),
        knownFrontierTop:
          Math.round(
            state.frontier.top ||
            0
          ),
        knownFrontierHeight:
          Math.round(
            state.frontier.height ||
            0
          ),
        frontierDirty,
        checkpointKey:
          STATE_KEY
      };
      console.table(
        status
      );
      return status;
    };
  window.forceTumblrFrontierScan =
    () => {
      frontierDirty =
        true;
      console.log(
        "🔄 scanner_two frontier refresh requested."
      );
    };
  window.resetTumblrCrawler =
    () => {
      if (active()) {
        window.__tumblrCrawlerRunTwo =
          null;
      }
      if (
        checkpointTimer
      ) {
        clearTimeout(
          checkpointTimer
        );
        checkpointTimer =
          null;
      }
      observer.disconnect();
      scroller.removeEventListener(
        "scroll",
        onScroll
      );
      localStorage.removeItem(
        STATE_KEY
      );
      console.log(
        "🗑️ scanner_two checkpoint deleted for this page."
      );
    };
  /*
   * Optional manual emergency capture.
   *
   * Saves every post Tumblr currently
   * has mounted in the DOM.
   */
  window.captureTumblrMountedPosts =
    () => {
      const count =
        captureMountedPosts();
      checkpoint(
        true
      );
      console.log(
        `📥 Captured ${count} currently mounted articles.`
      );
      return serializeResults();
    };
  window.tumblrCrawlerConfig =
    CFG;
  window.tumblrCrawlerStateKey =
    STATE_KEY;
  /* =========================================================
     START / RESUME
     ========================================================= */
  console.log(
    `♻️ scanner_two checkpoint loaded: ${Object.keys(state.posts).length} posts, ${authors.size} authors`
  );
  console.log(
    "Controls:"
  );
  console.log(
    "🛑 stopTumblrCrawler() / stopTumblrCrawlerTwo()"
  );
  console.log(
    "📊 tumblrCrawlerStatus()"
  );
  console.log(
    "📥 captureTumblrMountedPosts()"
  );
  console.log(
    "💾 saveTumblrCheckpoint()"
  );
  console.log(
    "💾 downloadTumblrResults()"
  );
  console.log(
    "💾 downloadTumblrMediaURLs()"
  );
  console.log(
    "💾 downloadTumblrAuthors()"
  );
  console.log(
    "📋 copyTumblrMediaURLs()"
  );
  console.log(
    "📋 copyTumblrAuthors()"
  );
  console.log(
    "🔄 forceTumblrFrontierScan()"
  );
  console.log(
    "🗑️ resetTumblrCrawler()"
  );
  /*
   * IMPORTANT:
   *
   * Capture whatever Tumblr has mounted
   * immediately when scanner_two starts.
   */
  captureMountedPosts();
  const resumablePosition =
    (
      state.phase ===
        "down" ||
      state.phase ===
        "up" ||
      state.phase ===
        "stopped"
    ) &&
    state.resumeTop >
      0 &&
    scroller.scrollHeight >=
      state.resumeTop -
        scroller.clientHeight;
  if (
    resumablePosition
  ) {
    console.log(
      `♻️ Resuming scanner_two around ${Math.round(state.resumeTop)}px`
    );
    scroller.scrollTo({
      top:
        Math.min(
          state.resumeTop,
          scroller.scrollHeight
        ),
      behavior:
        "auto"
    });
    await sleep(
      300
    );
    /*
     * Immediately capture the resumed DOM.
     */
    await processCurrentPosts();
    if (
      state.phase ===
      "up"
    ) {
      await scanUp();
    } else {
      /*
       * Generic stopped/down state:
       * rediscover the current bottom while
       * capturing posts continuously.
       */
      await scanDown(
        true
      );
      if (active()) {
        await scanUp();
      }
    }
  } else {
    /*
     * Start/rebuild from top.
     */
    scroller.scrollTo({
      top: 0,
      behavior:
        "auto"
    });
    await sleep(
      250
    );
    /*
     * Capture top posts before
     * scrolling anywhere.
     */
    await processCurrentPosts();
    /*
     * Main downward capture pass.
     */
    await scanDown(
      false
    );
    /*
     * Cleanup pass.
     */
    if (active()) {
      await scanUp();
    }
  }
  if (!active()) {
    return;
  }
  /* =========================================================
     MONITOR MODE
     Keep capturing mounted DOM while idle.
     If manual scrolling/Tumblr extends the feed,
     scan downward again while capturing every batch.
     ========================================================= */
  console.log(
    "👀 scanner_two monitor mode active."
  );
  console.log(
    "Newly mounted posts are captured immediately; manual downward extension will be incorporated automatically."
  );
  while (
    active()
  ) {
    /*
     * Periodically save all currently
     * mounted posts even while idle.
     */
    captureMountedPosts();
    await expandMountedPosts();
    if (!active()) {
      break;
    }
    captureMountedPosts();
    if (
      frontierExtended()
    ) {
      console.log(
        "🆕 Manual/Tumblr feed extension detected."
      );
      console.log(
        "⬇️ Incorporating newly-loaded posts..."
      );
      frontierDirty =
        false;
      await scanDown(
        true
      );
      if (!active()) {
        break;
      }
      await scanUp();
      if (!active()) {
        break;
      }
      console.log(
        "👀 Back in scanner_two monitor mode."
      );
    }
    checkpoint();
    await sleep(
      CFG.monitorEvery
    );
  }
}
scanner_two()
PER_BLOG_SCRAPER
          open $five_tmp $authors
          echo "${CLR[7]}Press Enter once all the per-author jsons are done.${CLR[0]}" && read "ignore..."
          echo "Done scraping"
        }
        _tu_json_one && _tu_json_two
      }
      _scraper_main_sequence(){
        case $init in
          (c) _c_scraper ;;
          (i) _i_scraper ;;
          (l) _l_scraper ;;
          (tt) _tt_scraper ;;
          (tu) _tu_scraper ;;
          (*) repeated_statement ;;
        esac
      }
      _scraper_main_sequence
    }
    _phase_3_media_cleanser_and_dwnld(){
      _mcd_one(){
        _do_mcd_one(){
          _c_prep_media(){
            cp ${two_of} ${two_tmp} && cp $two_of $media
            alt_ext_loop(){
              cp $media ${three_tmp} && sed -i '' '/m4v/d' ${three_tmp}
              cp $media "${three_tmp:r}_2.txt" && sed -i '' '/m4v/d!' "${three_tmp:r}_2.txt"
              cat "${three_tmp:r}_2.txt" >> ${three_tmp} && mv ${three_tmp} ${media}
              cp $media ${three_tmp} && sed -i '' '/mov/d' ${three_tmp}
              cp $media "${three_tmp:r}_2.txt" && sed -i '' '/mov/d!' "${three_tmp:r}_2.txt"
              cat "${three_tmp:r}_2.txt" >> ${three_tmp} && mv ${three_tmp} ${media}
            }
            echo "moving m4vs and movs to the bottom" && alt_ext_loop
          }
          _l_prep_media(){
            cp $one_of $one_tmp
            sed -i '' '/^http/!d' "${one_tmp}"
            cp $one_tmp $two_tmp
            sed -i '' '/posters/!d' "${two_tmp}"
            perl -i -0pe 's|jpg|mp4|g ; s|attachments/posters|video|g' $two_tmp
            open $two_tmp
            cat $two_tmp >> $one_tmp && rm $two_tmp
            rdl $one_tmp && srt $one_tmp
            mv $one_tmp $media
            echo "now lets clean \$entire_page_bodies..."
            cp $entire_page_bodies $five_tmp
            perl -i -0pe 's|\n\n|\n|g' $five_tmp
            perl -0777 -pi -e 's/(?:\n\t+)+(\n\t+)/$1/g' $five_tmp
            cp $five_tmp $one_tmp
            sed -i '' '/lsvideo/!d' $one_tmp
            perl -i -0pe 's|src="h|src="\nh|g ; s|.jpg"|.jpg\n"|g ; s|poster="|poster="\n|g ; s|.mp4">|.mp4\n">|g' $one_tmp
            sed -i '' '/^http/!d' $one_tmp
            cat $one_tmp >> $media && rdl $media
            cp $five_tmp $one_tmp && cp $five_tmp $two_tmp
            sed -i '' '/-gif/!d' $one_tmp && sed -i '' '/.gif/!d' $two_tmp && cat $two_tmp >> $one_tmp && rm $two_tmp
            perl -i -0pe 's|src="h|src="\nh|g ; s|" data|\n" data|g ; s|">|\n">|g ; s|https|\nhttps|g ; s|\n\n|\n|' $one_tmp
            sed -i '' '/gif/!d' $one_tmp && sed -i '' '/&amp/d' $one_tmp && sed -i '' '/class="reaction/d' $one_tmp
            sed -i '' '/" data-/d' "$one_tmp"
            sed -i '' '/title="/d' "$one_tmp" && perl -i -0pe 's|.gif"|.gif\n"|g ; s|.gifv"|.gifv\n"|g' $one_tmp && sed -i '' '/^http/!d' "$one_tmp"
            rdl $one_tmp && cat $one_tmp >> $media && rm $one_tmp && rdl $media
          }
          _tt_prep_media(){
            :
          }
          _tu_prep_media(){
            : > $three_tmp
            for jf in *.json(N)
            do
              cat $jf >> $two_tmp && cat $jf >> $three_tmp && mv $jf $jd
            done
            for jf in ${jd}/*.json(N)
            do
              cat $jf >> $two_tmp && cat $jf >> $three_tmp
            done
            if [[ ! -s "$three_tmp" ]]
            then
              echo "Nothing in $three_tmp — run steps 1-2 first."
              return 1
            fi
            perl -i -0pe 's|https|\nhttps|g' $three_tmp
            perl -i -0pe 's|"|\n"\n|g' $three_tmp
            sed -i '' '/^http/!d' "${three_tmp}"
            perl -i -0pe 's|_f1/||g' $three_tmp
            rdl "$three_tmp"
            tu_posts="3_${init}_posts.txt" 
            cp $three_tmp $tu_posts
            sed -E -i '' '/\.(png|pnj|jpeg|jpg|mov|mp4|m4v|gif|gifv|avif|webp)$/d' $tu_posts
            awk -F'/' 'NF >= 6' $tu_posts > tmp && mv tmp $tu_posts && cut -d'/' -f1-5 "$tu_posts" > "$tu_posts.tmp" && mv "$tu_posts.tmp" "$tu_posts"
            mv $three_tmp $media
            sed -E -i '' '/\.(png|pnj|jpeg|jpg|mov|mp4|m4v|gif|gifv|avif|webp)$/!d' $media
          }
          case $init in
            (c) _c_prep_media ;;
            (l) _l_prep_media ;;
            (tt) _tt_prep_media ;;
            (tu) _tu_prep_media ;;
          esac
        }
        _skip_mcd_one(){
          :
        }
        case $init in
          (c | l | tt | tu) _do_mcd_one ;;
          (f | i) _skip_mcd_one ;;
          (*) repeated_statement ;;
        esac
      }
      _mcd_two(){
        _do_mcd_two(){
          if [[ ! -f "${media}" ]]
          then
            echo "Source file $media not found."
            return 1
          fi
          sed -i '' '/^http/!d' "${media}"
          vp="(${(j:|:)va})" 
          ppa="(${(j:|:)pa})" 
          gp="(${(j:|:)ga})" 
          grep -Ei "\.${vp}($|[^a-zA-Z0-9])" "${media}" >> "$v"
          grep -Ei "\.${ppa}($|[^a-zA-Z0-9])" "${media}" >> "$p"
          grep -Ei "\.${gp}($|[^a-zA-Z0-9])" "${media}" >> "$g"
          echo "Done cleaning media"
        }
        _skip_mcd_two(){
          :
        }
        case $init in
          (c | l | tt | tu) _do_mcd_two ;;
          (f | i) _skip_mcd_two ;;
          (*) repeated_statement ;;
        esac
      }
      _mcd_three(){
        _do_mcd_three(){
          _seed_files(){
            local f
            local -a files=("$media" "$v" "$vc" "$p" "$pc" "$g" "$gc") 
            for f in "${files[@]}"
            do
              [[ -f "$f" ]] || {
                touch "$f" && echo "creating $f"
              }
              rdl "$f" && echo "removing dupes from $f"
            done
          }
          _fetch_all(){
            perl -i -0pe 's|.jpg"|.jpg\n"|g' $g && sed -i '' '/^"/d' "$g"
            local login=F 
            [[ "$init" == (tu|l) ]] && login=T 
            dwnld_async "$p" "$pc" "$pd" 30 60 "login=$login" && dwnld_async "$g" "$gc" "$gd" 20 40 "login=$login" && dwnld_async "$v" "$vc" "$vd" 10 20 "login=$login"
          }
          _sort_animated_vs_still(){
            for f in ./g/*.(jpg|jpeg|png|pnj|avif|webp|gif|gifv)(N)
            do
              [ -f "$f" ] && [ "$(identify -format "%n\n" "$f" | head -n1)" -eq 1 ] && mv "$f" $pd
            done
            for f in ./p/*.(jpg|jpeg|png|pnj|avif|webp|gif|gifv)(N)
            do
              [ -f "$f" ] && [ "$(identify -format "%n\n" "$f" | head -n1)" -ge 2 ] && mv "$f" $gd
            done
          }
          echo "Starting dwnlds"
          _seed_files && _fetch_all && _sort_animated_vs_still
        }
        _alt_mcd_three(){
          _f_dwnld(){
            js_one(){
              cat <<'EOF' | pbcopy
/* to stop download type: window.stopDownload = true*/
(window.JPEG = async () => {
  const extFor = {
    'image/png': 'png', 'image/jpeg': 'jpg', 'image/gif': 'gif',
    'image/webp': 'webp', 'image/avif': 'avif', 'image/svg+xml': 'svg',
    'image/x-icon': 'ico', 'image/vnd.microsoft.icon': 'ico', 'image/bmp': 'bmp',
  };

  window.stopDownload = false; // reset on each run

  // Remember what's already been downloaded (per site, survives reloads)
  const KEY = 'downloadedImageUrls';
  const done = new Set(JSON.parse(localStorage.getItem(KEY) || '[]'));
  const save = () => localStorage.setItem(KEY, JSON.stringify([...done]));

  // Every URL the page has loaded, plus <img> sources and CSS backgrounds
  const urls = new Set(performance.getEntriesByType('resource').map(e => e.name));
  document.querySelectorAll('img').forEach(i => i.currentSrc && urls.add(i.currentSrc));
  document.querySelectorAll('*').forEach(el => {
    const bg = getComputedStyle(el).backgroundImage;
    for (const m of bg.matchAll(/url\(["']?(.*?)["']?\)/g)) urls.add(new URL(m[1], location.href).href);
  });

  const sleep = ms => new Promise(r => setTimeout(r, ms));
  let count = 0, skipped = 0;

  for (const url of urls) {
    if (window.stopDownload) { console.log('Stopped'); break; }
    if (url.startsWith('data:')) continue;
    if (done.has(url)) { skipped++; continue; }
    try {
      const res = await fetch(url, { cache: 'force-cache', credentials: 'include' });
      const type = (res.headers.get('content-type') || '').split(';')[0].trim();
      if (!type.startsWith('image/')) continue;

      const blob = await res.blob();
      const base = url.split('?')[0].split('/').pop() || `image_${count}`;
      const ext = extFor[type] || type.split('/')[1];
      const name = /\.\w{2,4}$/.test(base) ? base : `${base}.${ext}`;

      const a = document.createElement('a');
      a.href = URL.createObjectURL(blob);
      a.download = name;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(a.href);

      done.add(url);
      save();
      count++;
      await sleep(250); // keeps the browser from dropping downloads
    } catch (err) {
      console.warn('Skipped', url, err);
    }
  }
  console.log(`Downloaded ${count} new images, skipped ${skipped} already downloaded`);
})();
/* to stop download type: window.stopDownload = true*/
EOF
            }
            js_two(){
              cat <<'EOF' | pbcopy
/* 1st run: starts watcher. Scroll/play. Then: grabM3u8()   Stop: window.stopDownload = true */
(window.M3U8 = async () => {
  window.stopDownload = false;
  const q = s => `'${String(s).replace(/'/g, `'\\''`)}'`;

  // Pull m3u8 URLs out of any text (HTML, JSON with \/ and \u0026 escapes)
  window.__m3u8Scan = window.__m3u8Scan || (text => {
    if (!text || typeof text !== 'string' || !/m3u8/i.test(text)) return;
    for (const m of text.matchAll(/https?:(?:\\?\/){2}[^\s"'<>]+?\.m3u8[^\s"'<>\\]*/gi)) {
      const u = m[0].replace(/\\\//g, '/').replace(/\\u0026/gi, '&').replace(/&amp;/g, '&');
      if (!window.__m3u8Seen.has(u)) window.__m3u8Seen.set(u, 'media');
    }
  });

  // Watcher: installed once per page load
  if (!window.__m3u8Seen) {
    const before = performance.getEntriesByType('resource').length;
    window.__m3u8Seen = new Map();   // url -> initiatorType
    window.__m3u8Texts = new Map();  // url -> playlist text
    window.__m3u8Skip = new Set();   // checked, not playlists
    const add = e => { if (!window.__m3u8Seen.has(e.name)) window.__m3u8Seen.set(e.name, e.initiatorType); };
    performance.getEntriesByType('resource').forEach(add);
    try { performance.setResourceTimingBufferSize(1e6); } catch {}
    new PerformanceObserver(l => l.getEntries().forEach(add)).observe({ type: 'resource', buffered: true });

    // Read API responses for m3u8 links (finds playlists before playback)
    const origFetch = window.fetch;
    window.fetch = async function (...args) {
      const res = await origFetch.apply(this, args);
      try {
        const ct = res.headers.get('content-type') || '';
        if (/json|text|javascript|mpegurl/i.test(ct)) res.clone().text().then(window.__m3u8Scan).catch(() => {});
      } catch {}
      return res;
    };
    const origSend = XMLHttpRequest.prototype.send;
    XMLHttpRequest.prototype.send = function (...a) {
      this.addEventListener('load', () => {
        try {
          if (this.responseType === '' || this.responseType === 'text') window.__m3u8Scan(this.responseText);
          else if (this.responseType === 'json') window.__m3u8Scan(JSON.stringify(this.response));
        } catch {}
      });
      return origSend.apply(this, a);
    };

    if (before >= 250) console.warn(`Request log was already full (${before}); earlier playlists may be missing. Reload, run this immediately, then scroll.`);
    console.log('Watcher started. Scroll (or play) the videos you want, then type: grabM3u8()');
  }

  // Links already sitting in the page's HTML / inline scripts
  window.__m3u8Scan(document.documentElement.innerHTML);

  const seen = new Map(window.__m3u8Seen);
  document.querySelectorAll('video, audio, source').forEach(v => {
    const s = v.currentSrc || v.src;
    if (s && !s.startsWith('blob:')) seen.set(s, 'media');
  });

  for (const [url, init] of seen) {
    if (window.stopDownload) { console.log('Stopped'); break; }
    if (url.startsWith('data:') || url.startsWith('blob:')) continue;
    if (window.__m3u8Texts.has(url) || window.__m3u8Skip.has(url)) continue;
    const looksLikeM3u8 = /\.m3u8?($|[?#])/i.test(url);
    if (!looksLikeM3u8 && !['fetch', 'xmlhttprequest', 'other', 'media'].includes(init)) { window.__m3u8Skip.add(url); continue; }
    try {
      const res = await fetch(url, { cache: 'force-cache', credentials: 'include' });
      const type = (res.headers.get('content-type') || '').split(';')[0].trim();
      if (!looksLikeM3u8 && !/mpegurl/i.test(type)) { window.__m3u8Skip.add(url); continue; }
      const text = await res.text();
      if (text.trimStart().startsWith('#EXTM3U')) window.__m3u8Texts.set(url, text);
      else window.__m3u8Skip.add(url);
    } catch (err) {
      console.warn('Skipped', url, err);
    }
  }
  const found = window.__m3u8Texts;

  // Drop variants a master already points to
  const referenced = new Set();
  for (const [url, text] of found) {
    if (!/#EXT-X-STREAM-INF/.test(text)) continue;
    for (const line of text.split(/\r?\n/)) {
      const t = line.trim();
      if (!t) continue;
      if (t.startsWith('#')) {
        for (const m of t.matchAll(/URI="([^"]+)"/g)) referenced.add(new URL(m[1], url).href);
      } else {
        referenced.add(new URL(t, url).href);
      }
    }
  }
  const keep = [...found.keys()].filter(u => !referenced.has(u));
  const masters = keep.filter(u => /#EXT-X-STREAM-INF/.test(found.get(u))).length;

  const cookie = document.cookie.trim();
  const units = keep.map(u => {
    const lines = [
      `curl ${q(u)} \\`,
      `  -H 'accept: */*' \\`,
      `  -H ${q('referer: ' + location.href)} \\`,
    ];
    if (new URL(u).origin !== location.origin) lines.push(`  -H ${q('origin: ' + location.origin)} \\`);
    if (cookie) lines.push(`  -b ${q(cookie)} \\`);
    lines.push(`  -H ${q('user-agent: ' + navigator.userAgent)}`);
    return lines.join('\n');
  });

  if (!units.length) { console.log('No playlists yet. Scroll/play some videos, then: grabM3u8()'); return; }

  const out = units.join('\n\n') + '\n';
  window.m3u8Curls = out;

  const summary = `${units.length} cURL(s): ${masters} master, ${units.length - masters} standalone, ${found.size - keep.length} variants skipped${cookie ? '' : '. WARNING: no readable cookies'}`;
  try {
    await navigator.clipboard.writeText(out);
    console.log(`Copied ${summary}`);
  } catch {
    document.addEventListener('click', async () => {
      try { await navigator.clipboard.writeText(out); console.log(`Copied ${summary}`); }
      catch { console.log('Still blocked. Type copy(m3u8Curls) in the console.'); }
    }, { once: true, capture: true });
    console.log(`Found ${summary}. Click a blank spot on the page to copy, or type: copy(m3u8Curls)`);
  }
})();
EOF
            }
            cat "$vc" > "$three_tmp"
            open "$v" -a TextEdit
            open -a Terminal
            format(){
              printf "${bold}${blue}%-6s${reset}${grey}%s\n" "  ${n}. " "${1}" && (( n++ ))
            }
            n=1 
            _echo bold orange "Instructions:"
            format "Inspect"
            format "→ Select 'Network'"
            format "→ Search 'm3u8'"
            format "→ Copy all listed as cURL"
            format "→ Paste into \$v (${dgrey}$v)"
            _printf bold orange "\n... Press Enter once complete." && read "ignore?" && qte
            f_dwnld_async "$v" "$vc" "$vd" 10 20 login=F
            cat "$vc" >> "$three_tmp"
            mv "$three_tmp" "$vc"
            CH && touch "$p" "$pc"
            mkdir -p "$pd"
            _echo bold orange "Instructions:"
            format "Rt-Click + Inspect"
            format "→ Select 'Network'"
            format "→ Search for 'jpeg?ngsw' or just paste (coppied it to clipboard)" && printf "jpeg?ngsw" | pbcopy
            format "→ Copy all listed as cURL"
            format "→ Paste into \$p ${dgrey}($p)"
            _printf bold orange "\n... Press Enter once complete." && read "ignore?" && qte
            f_dwnld_async "$p" "$pc" "$pd" 30 60 login=F
            rdl "$pc"
          }
          _i_dwnld(){
            gci && sleep 0.25
            open -a Terminal
            cat << 'EOF' | pbcopy
source <(gh api -H "Accept: application/vnd.github.raw+json" "/repos/beardedbaby1010/zsh/contents/file.zshrc?ref=main")
links=("https://www.pixnoy.com/post/6747104142737067686958/" "https://www.pixnoy.com/post/6747362064265638511824/" "https://www.pixnoy.com/post/6766575549243638164249/" "https://www.pixnoy.com/post/6760693056263538572934/" "https://www.pixnoy.com/post/6728186825731368572150/" "https://www.pixnoy.com/post/6728522320557138145041/" "https://www.pixnoy.com/post/6728573749635957662133/" "https://www.pixnoy.com/post/6728412024522257315364/" "https://www.pixnoy.com/post/6727177142643038224021/" "https://www.pixnoy.com/post/6727601048122057504161/" "https://www.pixnoy.com/post/6727641817311368673367/" "https://www.pixnoy.com/post/6747104142737067686958/" "https://www.pixnoy.com/post/6747605347526768572255/" "https://www.pixnoy.com/post/6742267030305868213632/" "https://www.pixnoy.com/post/6742275552264468456112/" "https://www.pixnoy.com/post/6742422333564768643628/" "https://www.pixnoy.com/post/6742213327594338514030/" "https://www.pixnoy.com/post/6742141831513368371120/" "https://www.pixnoy.com/post/6742244225247168453772/" "https://www.pixnoy.com/post/6766183218731268417053/" "https://www.pixnoy.com/post/6766136013265038165133/" "https://www.pixnoy.com/post/6766421929162038141820/" "https://www.pixnoy.com/post/6766203140303468415745/" "https://www.pixnoy.com/post/6766453921476668684463/" "https://www.pixnoy.com/post/6766372251492338141253/" "https://www.pixnoy.com/post/6735706217261468672136/" "https://www.pixnoy.com/post/6735114166605968146260/" "https://www.pixnoy.com/post/6735282564551438525247/" "https://www.pixnoy.com/post/6735275040434038143655/" "https://www.pixnoy.com/post/6735421866413868572239/" "https://www.pixnoy.com/post/6735205942172368456872/" "https://www.pixnoy.com/post/6735412666225238521771/" "https://www.pixnoy.com/post/6758494319126938644525/" "https://www.pixnoy.com/post/6758542350695238516510/" "https://www.pixnoy.com/post/6758391561222338334244/" "https://www.pixnoy.com/post/6758581010666668225438/" "https://www.pixnoy.com/post/6758411513451568334558/" "https://www.pixnoy.com/post/6758675734372168331520/" "https://www.pixnoy.com/post/6758736638111538672758/" "https://www.pixnoy.com/post/6729234341142568644822/" "https://www.pixnoy.com/post/6729446330262968671828/" "https://www.pixnoy.com/post/6729595123456768685429/" "https://www.pixnoy.com/post/6729635426183038525245/" "https://www.pixnoy.com/post/6729175552306768685920/" "https://www.pixnoy.com/post/6729663225181668523444/" "https://www.pixnoy.com/post/6729521863125038242265/" "https://www.pixnoy.com/post/6729735852162138733347/" "https://www.pixnoy.com/post/6720191745267368511952/" "https://www.pixnoy.com/post/6720176322667068332931/" "https://www.pixnoy.com/post/6764132771376168413252/" "https://www.pixnoy.com/post/6764521425105938245770/" "https://www.pixnoy.com/post/6721181712706038226725/" "https://www.pixnoy.com/post/6721191648396068244055/" "https://www.pixnoy.com/post/6721322437392968166631/" "https://www.pixnoy.com/post/6721504022585768221571/" "https://www.pixnoy.com/post/6721353217482338142636/" "https://www.pixnoy.com/post/6721164533263638337173/" "https://www.pixnoy.com/post/6722654315251968213165/" "https://www.pixnoy.com/post/6722263366261666457338/" "https://www.pixnoy.com/post/6722553333161966244334/" "https://www.pixnoy.com/post/6722152518683448185925/" "https://www.pixnoy.com/post/6722215825226343182350/" "https://www.pixnoy.com/post/6752737160263110301826/" "https://www.pixnoy.com/post/6757131258434521312912/" "https://www.pixnoy.com/post/6757514235621622231069/" "https://www.pixnoy.com/post/6757163641397122181112/" "https://www.pixnoy.com/post/6751261545715821116042/" "https://www.pixnoy.com/post/6751551550181164535167/" "https://www.pixnoy.com/post/6751531234401210591635/" "https://www.pixnoy.com/post/6751432065477121657144/" "https://www.pixnoy.com/post/6751454819503310181272/" "https://www.pixnoy.com/post/6745154313146722701068/" "https://www.pixnoy.com/post/6745381165393621105940/" "https://www.pixnoy.com/post/6741701725717022506619/" "https://www.pixnoy.com/post/6741586340155522527219/" "https://www.pixnoy.com/post/6741332361736843291117/" "https://www.pixnoy.com/post/6741672923595722515053/" "https://www.pixnoy.com/post/6716704164442122216248/" "https://www.pixnoy.com/post/6716657317211422696429/" "https://www.pixnoy.com/post/6716122219716521135264/" "https://www.pixnoy.com/post/6716393873261722552656/" "https://www.pixnoy.com/post/6716644022701743152917/" "https://www.pixnoy.com/post/6716225043104721682248/" "https://www.pixnoy.com/post/6716146823546321715942/" "https://www.pixnoy.com/post/6716574153482122536253/" "https://www.pixnoy.com/post/6716672432504052586863/" "https://www.pixnoy.com/post/6716733960161822556612/" "https://www.pixnoy.com/post/6767307370646722151934/" "https://www.pixnoy.com/post/6767724314244422161364/" "https://www.pixnoy.com/post/6767224114242321111518/" "https://www.pixnoy.com/post/6768252356703122301823/" "https://www.pixnoy.com/post/6768445150462648111625/" "https://www.pixnoy.com/post/6768322632555122182958/" "https://www.pixnoy.com/post/6768641626431943534849/" "https://www.pixnoy.com/post/6768514727433822135217/" "https://www.pixnoy.com/post/6737716627106343635047/" "https://www.pixnoy.com/post/6737192865116621204453/" "https://www.pixnoy.com/post/6737431423566343102443/" "https://www.pixnoy.com/post/6737606357234322482663/" "https://www.pixnoy.com/post/6737472969385743163461/" "https://www.pixnoy.com/post/6737662013314210434340/" "https://www.pixnoy.com/post/6773185830186252713054/" "https://www.pixnoy.com/post/6773252135133343717333/" "https://www.pixnoy.com/post/6773404843432021341843/" "https://www.pixnoy.com/post/6773433246646810146259/" "https://www.pixnoy.com/post/6773323647524021496143/" "https://www.pixnoy.com/post/6773343150271510291365/" "https://www.pixnoy.com/post/6773504616256343613572/" "https://www.pixnoy.com/post/6773353236716943376927/" "https://www.pixnoy.com/post/6773371726333222644716/" "https://www.pixnoy.com/post/6818534672552443336064/" "https://www.pixnoy.com/post/6818462149161643201827/" "https://www.pixnoy.com/post/6818213551605610561531/" "https://www.pixnoy.com/post/6818143529525543463162/" "https://www.pixnoy.com/post/6818376043375021302017/" "https://www.pixnoy.com/post/6870321350151332412515/" "https://www.pixnoy.com/post/6870543712522943103145/" "https://www.pixnoy.com/post/6870726937584543696534/" "https://www.pixnoy.com/post/6870222926404943387326/" "https://www.pixnoy.com/post/6870414260213443361032/" "https://www.pixnoy.com/post/6861173669585622223957/" "https://www.pixnoy.com/post/6861454165105110552567/" "https://www.pixnoy.com/post/6811692953332922575451/" "https://www.pixnoy.com/post/6811394272616843665116/" "https://www.pixnoy.com/post/6811521236403022552843/" "https://www.pixnoy.com/post/6811681712477122236843/" "https://www.pixnoy.com/post/6869254451682443293628/" "https://www.pixnoy.com/post/6869445730735343576539/" "https://www.pixnoy.com/post/6869322640285210106560/" "https://www.pixnoy.com/post/6869563536121221556657/" "https://www.pixnoy.com/post/6869315471344021462755/" "https://www.pixnoy.com/post/6869291514725121225633/" "https://www.pixnoy.com/post/6869525465383410437235/" "https://www.pixnoy.com/post/6869161250576910255344/" "https://www.pixnoy.com/post/6825183618401710573135/" "https://www.pixnoy.com/post/6825252833493521251137/" "https://www.pixnoy.com/post/6825554831667021546654/" "https://www.pixnoy.com/post/6825635367731321262132/" "https://www.pixnoy.com/post/6825132764474121275425/" "https://www.pixnoy.com/post/6825311626481910695669/" "https://www.pixnoy.com/post/6865534929106310125216/" "https://www.pixnoy.com/post/6865461516245321633860/" "https://www.pixnoy.com/post/6865345418284610424723/" "https://www.pixnoy.com/post/6865133521511010264466/" "https://www.pixnoy.com/post/6865426538663921211760/" "https://www.pixnoy.com/post/6865356645373210726767/" "https://www.pixnoy.com/post/6865201225223821385572/" "https://www.pixnoy.com/post/6865216621353510494527/" "https://www.pixnoy.com/post/6865677034534010251541/" "https://www.pixnoy.com/post/6823121711581521415936/" "https://www.pixnoy.com/post/6823151971113610262536/" "https://www.pixnoy.com/post/6823307023685922266316/" "https://www.pixnoy.com/post/6823224441302821363529/" "https://www.pixnoy.com/post/6826401034565221253171/" "https://www.pixnoy.com/post/6826281525163721737368/" "https://www.pixnoy.com/post/6826423572205621564355/" "https://www.pixnoy.com/post/6826336130463521481653/" "https://www.pixnoy.com/post/6826414854216921521432/" "https://www.pixnoy.com/post/6840442339645810713318/" "https://www.pixnoy.com/post/6840486710646621353613/" "https://www.pixnoy.com/post/6840632154677121404514/" "https://www.pixnoy.com/post/6840301469315610213818/" "https://www.pixnoy.com/post/6840334946211710641047/" "https://www.pixnoy.com/post/6840576762472621266145/" "https://www.pixnoy.com/post/6871691456252310282615/" "https://www.pixnoy.com/post/6871711824615210325932/" "https://www.pixnoy.com/post/6871444847536510203114/" "https://www.pixnoy.com/post/6871565021203310257111/" "https://www.pixnoy.com/post/6871311172505621236510/" "https://www.pixnoy.com/post/6871721025265221204847/" "https://www.pixnoy.com/post/6871292557102721404445/" "https://www.pixnoy.com/post/6871215521131421144072/" "https://www.pixnoy.com/post/6871335226391921232271/" "https://www.pixnoy.com/post/6871413333662610164646/" "https://www.pixnoy.com/post/6812186930696721435113/" "https://www.pixnoy.com/post/6812232925281921501944/" "https://www.pixnoy.com/post/6812566455537314214449/" "https://www.pixnoy.com/post/6812546859404036577170/" "https://www.pixnoy.com/post/6812473416731936587160/" "https://www.pixnoy.com/post/6812291370454021172442/" "https://www.pixnoy.com/post/6844251470625936736413/" "https://www.pixnoy.com/post/6844123259632243381844/" "https://www.pixnoy.com/post/6844464464412036703532/" "https://www.pixnoy.com/post/6844345511291721153240/" "https://www.pixnoy.com/post/6844206246503921652123/" "https://www.pixnoy.com/post/6844526837641436543152/" "https://www.pixnoy.com/post/6844455545515022701327/" "https://www.pixnoy.com/post/6844375361623648601210/" "https://www.pixnoy.com/post/6855705919716043675119/" "https://www.pixnoy.com/post/6855255172103643397114/" "https://www.pixnoy.com/post/6855711631274343634912/" "https://www.pixnoy.com/post/6855533445346722186438/" "https://www.pixnoy.com/post/6855155516112922452535/" "https://www.pixnoy.com/post/6855501269684143182530/" "https://www.pixnoy.com/post/6855395364673822401961/" "https://www.pixnoy.com/post/6855355336386248315121/" "https://www.pixnoy.com/post/6859691971305622554216/" "https://www.pixnoy.com/post/6859533535542543166724/" "https://www.pixnoy.com/post/6859481024493843161830/" "https://www.pixnoy.com/post/6859463310652322494160/" "https://www.pixnoy.com/post/6853171919371922246533/" "https://www.pixnoy.com/post/6853131517364943366560/" "https://www.pixnoy.com/post/6853726023232722532971/" "https://www.pixnoy.com/post/6853422239296148632914/" "https://www.pixnoy.com/post/6853661327113422322042/" "https://www.pixnoy.com/post/6853351238141722315370/" "https://www.pixnoy.com/post/6853414958443443455648/" "https://www.pixnoy.com/post/6810697321156222122445/" "https://www.pixnoy.com/post/6810565024103743114149/" "https://www.pixnoy.com/post/6810172867681843343340/" "https://www.pixnoy.com/post/6810311032413243401621/" "https://www.pixnoy.com/post/6810605548492143111015/" "https://www.pixnoy.com/post/6810726366384043202248/" "https://www.pixnoy.com/post/6810395048442043363454/" "https://www.pixnoy.com/post/6810476128534321181312/" "https://www.pixnoy.com/post/6843592667367143211430/" "https://www.pixnoy.com/post/6862303561434043602463/" "https://www.pixnoy.com/post/6862523045606543357014/" "https://www.pixnoy.com/post/6832363066255622506224/" "https://www.pixnoy.com/post/6815523261383337545832/" "https://www.pixnoy.com/post/6856724554431222202526/" "https://www.pixnoy.com/post/6856296062626022571829/" "https://www.pixnoy.com/post/6856642948464543482162/" "https://www.pixnoy.com/post/6856522957574143283337/" "https://www.pixnoy.com/post/6856245321154443456163/" "https://www.pixnoy.com/post/6856512826381822526022/" "https://www.pixnoy.com/post/6834362255403522243873/" "https://www.pixnoy.com/post/6830112353311521365834/" "https://www.pixnoy.com/post/6830265866612922571310/" "https://www.pixnoy.com/post/6830126547464513373664/" "https://www.pixnoy.com/post/6830551773596121561460/" "https://www.pixnoy.com/post/6850304410161110693823/" "https://www.pixnoy.com/post/6860734220593213176232/" "https://www.pixnoy.com/post/6839144325385443635073/" "https://www.pixnoy.com/post/6839244111677343586246/" "https://www.pixnoy.com/post/6839671836271643425172/" "https://www.pixnoy.com/post/6839374224273443153364/" "https://www.pixnoy.com/post/6847702334317343535812/" "https://www.pixnoy.com/post/6847112746304243316859/" "https://www.pixnoy.com/post/6847652249652022114543/" "https://www.pixnoy.com/post/6847481034532443514125/" "https://www.pixnoy.com/post/6847465044662043213948/" "https://www.pixnoy.com/post/6847154327505943292472/" "https://www.pixnoy.com/post/6847304411212422305810/" "https://www.pixnoy.com/post/6847507362392043183544/" "https://www.pixnoy.com/post/6847457265196143646411/" "https://www.pixnoy.com/post/6842531759122343466558/" "https://www.pixnoy.com/post/6842485469292722697219/" "https://www.pixnoy.com/post/6842564036162222691020/" "https://www.pixnoy.com/post/6842146711651543382637/" "https://www.pixnoy.com/post/6842673456236922685968/" "https://www.pixnoy.com/post/6866702033161522122767/" "https://www.pixnoy.com/post/6866693823164343562229/" "https://www.pixnoy.com/post/6866653364642822331255/" "https://www.pixnoy.com/post/6866124213717013186462/" "https://www.pixnoy.com/post/6866103842731022521142/" "https://www.pixnoy.com/post/6866621567706043437045/" "https://www.pixnoy.com/post/6866224817136957467241/" "https://www.pixnoy.com/post/6866331232671932301061/" "https://www.pixnoy.com/post/6866681121573357441671/" "https://www.pixnoy.com/post/6866732440203757714421/" "https://www.pixnoy.com/post/6866736841724357562754/" "https://www.pixnoy.com/post/6835614446605832363970/" "https://www.pixnoy.com/post/6835252970255457254430/")
media="3_i_media.txt"; tmp_dir="tmp_dir"; mc="${media%.txt}_c.txt" mkdir -p $tmp_dir
link_runner(){
open $media
for l in "${links[@]}"; do
  echo "$l"
  print -rn -- "$l" | pbcopy
  open -a "Google Chrome" --args --incognito
  osascript <<EOD
tell application "System Events"
  tell process "Google Chrome"
    set frontmost to true
    keystroke "l" using {command down}
    delay 0.1
    keystroke "v" using {command down}
    key code 36
  end tell
end tell
EOD
  read "ignore?Press Enter to continue"
done
}
CH && sleep 0.25
echo "INSTRUCTIONS:
  ╔════════════════════════════════════════════════════════════════════════════════════╗
  ║ 1. Run link_runner                                                                 ║
  ║ 2. Periodically search for:                                                        ║
  ║    A: 'https://sp1.pixnoy' - Images -  network > img                               ║
  ║    B: network > media - Videos                                                     ║
  ║ 3. Periodically copy results to \$media: $media                             ║
  ╚════════════════════════════════════════════════════════════════════════════════════╝ "
touch $media && open $media
link_runner
EOF
            _key command t && sleep 0.25 && _key command v && osascript <<'tmp_scrpt'
tell application "System Events"
    key code 36
end tell
tmp_scrpt
            read "ignore?Press 'Enter' once you are done"
            echo "Done scraping"
            media="3_${init}_media.txt"; mc="${media%.txt}_c.txt"; td="tmp_dir";
            mkdir -p $tmp_dir
            dwnld_async "$media" "$mc" "$td" 30 60 login=F
            for f in ${td}/*.mp4(N); do echo "$f" && mv $f $vd; done
            read "ignore?ignore"
            for f in ${td}/a_*.(jpg)(N); do rm $f; done && for f in ${td}/*.png(N); do rm $f; done
            for f in ${td}/*.(jpg|jpeg|png)(N); do mv $f $pd; done
            rm -rf $td
          }
          case $init in
            (f) _f_dwnld ;;
            (i) _i_dwnld ;;
            (*) repeated_statement ;;
          esac
        }
        case $init in
          (c | l | tt | tu) _do_mcd_three ;;
          (f | i) _alt_mcd_three ;;
          (*) repeated_statement ;;
        esac
      }
      _mcd_main_sequence(){
        media="3_${init}_media.txt" 
        touch "$media"
        _mcd_one && _mcd_two && _mcd_three
      }
      _mcd_main_sequence
    }
    _phase_4_clean_dir(){
      graduating "$pf $one_of $two_of $three_of $entire_page_bodies $media $vc $pc $gc" "*_tmp tmp"
    }
    _step_A_choose_mode(){
      echo "Enter Code: [C-F-I-L-TT-TU]"
      read "mode?Selection: "
      case $mode in
        ([Cc]*) init="c"  ;;
        ([Ff]*) init="f"  ;;
        ([Ii]*) init="i"  ;;
        ([Ll]*) init="l"  ;;
        ([Tt][Tt]*) init="tt"  ;;
        ([Tt][Uu]*) init="tu"  ;;
        (*) echo "Invalid selection"
          return 1 ;;
      esac
    }
    _step_B_set_media_vars(){
      login=F 
      pf="0_${init}_pf.txt" 
      one_of="1_${init}_of.txt" 
      two_of="2_${init}_of.txt" 
      three_of="3_${init}_of.txt" 
      four_of="4_${init}_of.txt" 
      five_of="5_${init}_of.txt" 
      one_tmp="1_${init}_tmp" 
      two_tmp="2_${init}_tmp" 
      three_tmp="3_${init}_tmp" 
      four_tmp="4_${init}_tmp" 
      five_tmp="5_${init}_tmp" 
      vd="${basedir}/v" 
      pd="${basedir}/p" 
      gd="${basedir}/g" 
      jd="${init}_jsons" 
      v="3_${init}_v.txt" 
      vc="${v%.txt}c.txt" 
      p="3_${init}_p.txt" 
      pc="${p%.txt}c.txt" 
      g="3_${init}_g.txt" 
      gc="${g%.txt}c.txt" 
      va=("mp4" "mov" "m4v") 
      pa=("jpg" "jpeg" "png" "pnj" "webp") 
      ga=("gif" "gifv" "avif" "webp") 
      mkdir -p "$vd" "$pd" "$gd"
      if [[ "${init}" == "tu" ]]
      then
        mkdir -p "$gd"
      fi
      entire_page_bodies="${one_of%.txt}_bckup_all.txt" 
      media="3_${init}_media.txt" 
    }
    _step_C_choose_step(){
      _normal_prompt(){
        echo "Select from the following:\n  1. Build Pages\n  2. Scrape\n  3. Download\n  4. Clean"
        read "step?Choice: "
        case $step in
          (1*) run_step "Building pages" _phase_1_build_pages ;;
          (2*) run_step "Scraping" _phase_2_scraper "$pf" "" ;;
          (3*) run_step "Downloading" _phase_3_media_cleanser_and_dwnld "$one_of $two_of $entire_page_bodies" "*_tmp" ;;
          (4*) run_step "Cleaning up" _phase_4_clean_dir ;;
          ([!]*) echo "Exiting." && return 1 ;;
          (*) echo "Invalid selection: exiting." && return 1 ;;
        esac
      }
      _loop(){
        case $mode in
          ("f") run_step "Downloading" _phase_3_media_cleanser_and_dwnld "$one_of $two_of $entire_page_bodies" "*_tmp" ;;
          (c | i | l | tt | tu) _normal_prompt ;;
        esac
      }
    }
    blurry_dupes(){
      p1(){
        for d in p/*(/N)
        do
          f=${d}/${d}.png 
          mv $d/frame_000001.png ${f}
        done
        for d in p/*(/N)
        do
          for png in ${d}/*.png(N)
          do
            mv ${png} ${PWD}
          done
        done
        for d in p/*(/N)
        do
          local pngs=($d/*.png(N)) 
          if (( $#pngs == 0 ))
          then
            echo "Deleting $d" && rm -rf $d
          fi
        done
        cd -
      }
      p2(){
        python3 a.py
        python3 b.py
        for f in p/dupes/L/*.(png|jpeg|jpg)(N)
        do
          mv $f ${PWD}/p
        done
        rm -rf p/Blurry
        rm -rf p/dupes
      }
      af_links=("https://coomerfans.com/u/onlyfans/309290/alex.ferrarivip" "https://smfans.com/account/onlyfans/309290/alex.ferrarivip") 
      da_links=("https://coomerfans.com/u/fansly/329406/AveryanovDm" "https://smfans.com/account/fansly/329406/AveryanovDm" "https://fansly.com/AveryanovDm/media" "https://www.lpsg.com/threads/dmitry-averyanov.464208/page-193" "https://www.instagram.com/dm_averyanov" "https://www.pixnoy.com/profile/dm_averyanov/") 
      p1 && p2
    }
    main_exec(){
      qte
      _step_A_choose_mode || return 1
      _step_B_set_media_vars
      _step_C_choose_step
    }
    main_exec
  }
  main_menu
}
# js_snippets
