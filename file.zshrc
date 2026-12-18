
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
giffle(){
  comment(){
    :
    # giffle "$@"
    # ---------------------------------------------------------------------------
    # giffle — drain a frames dir into size-targeted GIF batches, and undo it
    #   giffle [verb] [dir ...]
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
    #   verb, many dirs   -> runs on each in turn:   giffle giffle *(/)
    #   Skipping the menu is just giving it a verb:
    #     giffle giffle shot1
    #     giffle giffle *(/)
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
  # Edit these, or override per run:  GB_TARGET_MB=12 giffle giffle <dir>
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
            whence -w vfps_ >/dev/null 2>&1 && fps=$(vfps_ "$sib")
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
f_dwnld_async(){
  local login_mode=0 
  local -a _args=() 
  local _a
  for _a in "$@"
  do
    if [[ "${(L)_a}" == login=* ]]
    then
      case "${(L)${_a#*=}}" in
        (t | true | 1 | y | yes | on) login_mode=1  ;;
      esac && continue
    fi
    _args+=("$_a") 
  done
  set -- "${_args[@]}"
  local input_file="$1" 
  completed_file="$2" 
  output_dir="$3" 
  semaphore_limit="${4:-10}" 
  connector_limit="${5:-20}" 
  local retries=3 
  local scraper="/tmp/f_dwnld_$$.py" 
  [[ -f "$input_file" ]] || {
    echo "_f_dwnld: input file not found: $input_file" && return 1
  }
  mkdir -p "$output_dir" && touch "$completed_file"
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
  python3 "$scraper" "$input_file" "$completed_file" "$output_dir" "$semaphore_limit" "$retries"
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
          read "tu_tag?Tag to crawl (e.g. firstname lastname): "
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
          gci "https://www.tumblr.com/tagged/first%20last"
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
          read "tu_slug?Give a term to add to the search URL for each author's blog (i.e. 'name'): "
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
    #   The gifs are the output of `giffle giffle` renamed down to bare numbers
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
group_frame_search(){ (( $# )) && frame_search -d "$@" || frame_search -d '*' ; }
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
aviffle(){
  aviffle_ "$@"
}
aviffle_(){
  comment(){
    :
    # usage: aviffle_ "$@"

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
            whence -w vfps_ >/dev/null 2>&1 && fps=$(vfps_ "$sib")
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
    #     3. giffle giffle -> <name>/<name>_1.gif, <name>_2.gif, ...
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
    frame_scan_ "$d" || return 1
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
      fps=$(vfps_ "$f") || fps=""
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
      GB_FPS=$fps giffle giffle "$d" || print -u2 -- "!! giffle failed on $d — continuing"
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
frame_scan_(){
  comment(){
    :
    # ---------------------------------------------------------------------------
    # frame_scan_ <dir>  — populate _fs_ext/_fs_pad/_fs_first/_fs_last/_fscount_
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
  typeset -g _fscount_=${#f}
  # contiguous == safe to hand ffmpeg a %0Nd sequence in one pass
  typeset -g _fs_contig=$(( _fscount_ == _fs_last - _fs_first + 1 ))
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

change_dates_new(){
  if [[ "${1}" == "h" || "${1}" == "help" || "${1}" == "-h" || "${1}" == "-help" || "${1}" == "--help" ]]
  then
    echo "change_dates
Interactively assigns randomised macOS timestamps to every file in a directory.
Asks only for the 'Date Created' range; everything else is derived:
  • Date Added       → same as Date Created
  • Date Modified    → 50% chance same as Created, else a random later time
                       (up to 90 days after the latest Created date)
  • Date Last Opened → same as Date Modified
The range accepts almost any date format, e.g.:
  2021-01-01 to 2024-12-31
  Nov 03, 2025
  11/3/25
  Nov-3,25
  3 Jan 2022 .. 2024/12/31
Usage:
  change_dates                 # current directory
  change_dates \${HOME}/docs     # a given directory"
    return 0
  fi
  local target_dir="${1:-.}" 
  target_dir="${target_dir%/}" 
  if [[ ! -d "$target_dir" ]]
  then
    echo "❌  Not a directory: $target_dir" >&2
    return 1
  fi
  target_dir="$(cd "$target_dir" && pwd)" 
  _parse_one_epoch(){
    python3 -c "
import sys, datetime
s = sys.argv[1].strip()
which = sys.argv[2]
hh, mm, ss = (0,0,0) if which == 'min' else (23,59,59)

def finish(dt):
    # if the parsed string had no explicit time, apply the default
    if dt.hour == 0 and dt.minute == 0 and dt.second == 0:
        dt = dt.replace(hour=hh, minute=mm, second=ss)
    print(int(dt.timestamp()))
    sys.exit(0)

# 1) dateutil handles nearly everything, incl. 2-digit years and odd separators
try:
    from dateutil import parser as du
    try:
        finish(du.parse(s, fuzzy=True))
    except Exception:
        pass
except ImportError:
    pass

# 2) fallback: try a broad list of explicit formats
fmts = [
    '%Y-%m-%d %H:%M:%S', '%Y-%m-%d %H:%M', '%Y-%m-%d',
    '%Y/%m/%d', '%m/%d/%Y', '%m/%d/%y', '%d/%m/%Y', '%d/%m/%y',
    '%m-%d-%Y', '%m-%d-%y', '%d-%m-%Y', '%d-%m-%y',
    '%b %d, %Y', '%b %d %Y', '%b %d, %y', '%b %d %y',
    '%B %d, %Y', '%B %d %Y', '%B %d, %y', '%B %d %y',
    '%d %b %Y', '%d %b %y', '%d %B %Y', '%d %B %y',
    '%b-%d-%Y', '%b-%d-%y', '%b-%d,%Y', '%b-%d,%y',
    '%Y%m%d',
]
cleaned = s.replace(',', ', ').replace('  ', ' ').strip()
for cand in (s, cleaned):
    for f in fmts:
        try:
            finish(datetime.datetime.strptime(cand, f))
        except ValueError:
            continue
sys.exit(1)
" "$1" "$2"
  }
  _parse_range_epochs(){
    local raw="$1" lo hi lo_ep hi_ep 
    local sep_raw="${raw//../ to }" 
    sep_raw="${sep_raw//–/ to }" 
    sep_raw="${sep_raw//—/ to }" 
    sep_raw="${sep_raw//→/ to }" 
    if [[ "$sep_raw" == *" to "* ]]
    then
      lo="${sep_raw%% to *}" 
      hi="${sep_raw##* to }" 
    else
      lo="$raw" 
      hi="$raw" 
    fi
    lo_ep=$(_parse_one_epoch "$lo" "min")  || return 1
    hi_ep=$(_parse_one_epoch "$hi" "max")  || return 1
    echo "$lo_ep $hi_ep"
  }
  echo "Enter the Date Created range (Enter for default)."
  echo "Accepts almost any format, e.g. '2021-01-01 to 2024-12-31', 'Nov 03, 2025', '11/3/25'."
  echo ""
  local epoch_created_min epoch_created_max
  local default_range="2021-01-01 to 2024-12-31" answer range_out 
  while true
  do
    printf "  Date Created range [%s]: " "$default_range" >&2
    read -r answer
    [[ -z "$answer" ]] && answer="$default_range" 
    if range_out=$(_parse_range_epochs "$answer") 
    then
      epoch_created_min="${range_out%% *}" 
      epoch_created_max="${range_out##* }" 
      if (( epoch_created_max < epoch_created_min ))
      then
        echo "  ⚠️  End is before start — try again." >&2
        continue
      fi
      break
    fi
    echo "  ⚠️  Couldn't understand that. Try e.g. 'Nov 3, 2024' or '2021-01-01 to 2024-12-31'." >&2
  done
  local epoch_modified_max=$(( epoch_created_max + 90 * 24 * 60 * 60 )) 
  echo ""
  echo "Created  : $(date -r "$epoch_created_min" '+%Y-%m-%d %H:%M:%S') → $(date -r "$epoch_created_max" '+%Y-%m-%d %H:%M:%S')"
  echo "Modified : up to $(date -r "$epoch_modified_max" '+%Y-%m-%d %H:%M:%S') (50% of files)"
  printf "Proceed on %s ? [y/N]: " "$target_dir"
  local confirm
  read -r confirm
  [[ "$confirm" == [yY] || "$confirm" == [yY][eE][sS] ]] || {
    echo "Aborted."
    return 0
  }
  echo ""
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
  local has_setfile=0 
  command -v SetFile &> /dev/null && has_setfile=1 
  (( has_setfile )) || echo "⚠️  SetFile not found — install Xcode CLI tools for best birth-time support: xcode-select --install"
  local file count=0 skipped=0 
  while IFS= read -rd '' file
  do
    [[ -f "$file" && ! -L "$file" ]] || {
      (( skipped++ ))
      continue
    }
    local ep_created
    ep_created=$(_rand_epoch "$epoch_created_min" "$epoch_created_max") 
    local ep_modified
    if (( RANDOM % 2 == 0 ))
    then
      ep_modified=$ep_created 
    else
      ep_modified=$(_rand_epoch "$(( ep_created + 1 ))" "$epoch_modified_max") 
    fi
    local ts_created ts_modified
    ts_created=$(_epoch_to_touch "$ep_created") 
    ts_modified=$(_epoch_to_touch "$ep_modified") 
    if (( has_setfile ))
    then
      SetFile -d "$(_epoch_to_setfile "$ep_created")" "$file" 2> /dev/null || true
    fi
    touch -t "$ts_created" "$file" 2> /dev/null || true
    touch -mt "$ts_modified" "$file" 2> /dev/null || true
    touch -at "$ts_modified" "$file" 2> /dev/null || true
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemDateAdded" "$ep_created"
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemLastUsedDate" "$ep_modified"
    _write_cf_xattr "$file" "com.apple.metadata:kMDItemContentChangeDate" "$ep_modified"
    _write_lastuseddate "$file" "$ep_modified"
    (( count++ ))
    echo "  ✅  $(basename "$file")"
    echo "       created / added:      $ts_created"
    echo "       modified / last opened: $ts_modified"
  done < <(command find "$target_dir" -maxdepth 1 -print0)
  echo ""
  echo "Done — $count file(s) updated, $skipped skipped (dirs/symlinks)."
}

