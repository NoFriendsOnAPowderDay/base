#!/usr/bin/env zsh
typeset -gA c
# --- Color Blocks ---
c=(
  bold $'\e[1m'
  thin $'\e[2m'
  0 $'\e[0m'     1 $'\e[38;5;231m'      2 $'\e[38;5;224m'       3 $'\e[38;5;224m'       4 $'\e[38;5;217m'       5 $'\e[38;5;217m'        6 $'\e[38;5;217m'      7 $'\e[38;5;217m'       8 $'\e[38;5;217m'        9 $'\e[38;5;210m'         10 $'\e[38;5;210m'      11 $'\e[38;5;210m'     12 $'\e[38;5;203m'      13 $'\e[38;5;203m'        14 $'\e[38;5;203m'     15 $'\e[38;5;196m'         16 $'\e[38;5;196m'       17 $'\e[38;5;196m'     18 $'\e[38;5;124m'       19 $'\e[38;5;124m'        20 $'\e[38;5;223m'           21 $'\e[38;5;223m'      22 $'\e[38;5;223m'          23 $'\e[38;5;223m'       24 $'\e[38;5;222m'      25 $'\e[38;5;222m'      26 $'\e[38;5;216m'           27 $'\e[38;5;215m'      28 $'\e[38;5;216m'       29 $'\e[38;5;215m'          30 $'\e[38;5;209m'         31 $'\e[38;5;208m'           32 $'\e[38;5;202m'           33 $'\e[38;5;173m'    34 $'\e[38;5;173m'    35 $'\e[38;5;230m'       36 $'\e[38;5;230m'       37 $'\e[38;5;229m'           38 $'\e[38;5;229m'       39 $'\e[38;5;229m'       40 $'\e[38;5;228m'       41 $'\e[38;5;227m'       42 $'\e[38;5;226m'      43 $'\e[38;5;221m'      44 $'\e[38;5;220m'     45 $'\e[38;5;158m'          46 $'\e[38;5;151m'     47 $'\e[38;5;150m'     48 $'\e[38;5;114m'     49 $'\e[38;5;120m'          50 $'\e[38;5;66m'      51 $'\e[38;5;72m'     52 $'\e[38;5;107m'     53 $'\e[38;5;71m'     54 $'\e[38;5;71m'     55 $'\e[38;5;65m'     56 $'\e[38;5;34m'       57 $'\e[38;5;66m'      58 $'\e[38;5;65m'         59 $'\e[38;5;65m'     60 $'\e[38;5;65m'     61 $'\e[38;5;65m'     62 $'\e[38;5;65m'     63 $'\e[38;5;64m'     64 $'\e[38;5;28m'         65 $'\e[38;5;22m'           66 $'\e[38;5;22m'     67 $'\e[38;5;154m'      68 $'\e[38;5;118m'      69 $'\e[38;5;40m'       70 $'\e[38;5;40m'       71 $'\e[38;5;82m'      72 $'\e[38;5;46m'       73 $'\e[38;5;46m'         74 $'\e[38;5;46m'       75 $'\e[38;5;23m'     76 $'\e[38;5;23m'     77 $'\e[38;5;23m'     78 $'\e[38;5;23m'     79 $'\e[38;5;23m'     80 $'\e[38;5;23m'     81 $'\e[38;5;195m'    82 $'\e[38;5;195m'     83 $'\e[38;5;153m'    84 $'\e[38;5;153m'         85 $'\e[38;5;153m'     86 $'\e[38;5;153m'    87 $'\e[38;5;153m'      88 $'\e[38;5;117m'     89 $'\e[38;5;117m'         90 $'\e[38;5;111m'      91 $'\e[38;5;110m'    92 $'\e[38;5;110m'      93 $'\e[38;5;74m'     94 $'\e[38;5;68m'      95 $'\e[38;5;69m'      96 $'\e[38;5;69m'      97 $'\e[38;5;32m'     98 $'\e[38;5;27m'      99 $'\e[38;5;27m'         100 $'\e[38;5;27m'     101 $'\e[38;5;27m'    102 $'\e[38;5;20m'       103 $'\e[38;5;18m'    104 $'\e[38;5;17m'    105 $'\e[38;5;231m'    106 $'\e[38;5;189m'      107 $'\e[38;5;189m'     108 $'\e[38;5;153m'    109 $'\e[38;5;183m'     110 $'\e[38;5;183m'     111 $'\e[38;5;183m'          112 $'\e[38;5;147m'      113 $'\e[38;5;147m'     114 $'\e[38;5;111m'    115 $'\e[38;5;105m'    116 $'\e[38;5;104m'      117 $'\e[38;5;62m'      118 $'\e[38;5;56m'      119 $'\e[38;5;93m'         120 $'\e[38;5;92m'         121 $'\e[38;5;128m'          122 $'\e[38;5;162m'       123 $'\e[38;5;205m'      124 $'\e[38;5;218m'        125 $'\e[38;5;217m'         126 $'\e[38;5;210m'      127 $'\e[38;5;190m'     128 $'\e[38;5;51m'       129 $'\e[38;5;161m'      130 $'\e[97m'   131 $'\e[38;5;231m'     132 $'\e[38;5;231m'    133 $'\e[38;5;255m'     134 $'\e[38;5;255m'     135 $'\e[38;5;254m'     136 $'\e[38;5;253m'     137 $'\e[38;5;253m'    138 $'\e[38;5;253m'     139 $'\e[38;5;253m'    140 $'\e[38;5;252m'   141 $'\e[38;5;252m'        142 $'\e[38;5;252m'     143 $'\e[38;5;251m'    144 $'\e[38;5;251m'   145 $'\e[38;5;250m'     146 $'\e[38;5;250m'     147 $'\e[38;5;249m'   148 $'\e[38;5;145m'    149 $'\e[38;5;248m'   150 $'\e[38;5;248m'    151 $'\e[38;5;248m'   152 $'\e[38;5;247m'     153 $'\e[38;5;247m'     154 $'\e[38;5;246m'     155 $'\e[38;5;246m'   156 $'\e[38;5;245m'      157 $'\e[38;5;244m'    158 $'\e[38;5;102m'   159 $'\e[38;5;244m'    160 $'\e[38;5;102m'     161 $'\e[38;5;244m'        162 $'\e[38;5;244m'     163 $'\e[38;5;243m'     164 $'\e[38;5;243m'   165 $'\e[38;5;243m'     166 $'\e[38;5;243m'     167 $'\e[38;5;241m'     168 $'\e[38;5;240m'    169 $'\e[38;5;241m'     170 $'\e[38;5;239m'    171 $'\e[38;5;59m'     172 $'\e[38;5;240m'    173 $'\e[38;5;239m'     174 $'\e[38;5;239m'   175 $'\e[38;5;239m'     176 $'\e[38;5;238m'         177 $'\e[38;5;237m'    178 $'\e[38;5;238m'       179 $'\e[38;5;238m'     180 $'\e[38;5;237m'    181 $'\e[38;5;235m'    182 $'\e[38;5;235m'   183 $'\e[30m'        184 $'\e[38;5;231m'     185 $'\e[38;5;231m'     186 $'\e[38;5;255m'     187 $'\e[38;5;230m'     188 $'\e[38;5;255m'   189 $'\e[38;5;255m'      190 $'\e[38;5;255m'  191 $'\e[38;5;254m'      192 $'\e[38;5;253m'      193 $'\e[38;5;187m'      194 $'\e[38;5;187m'  195 $'\e[38;5;187m'   196 $'\e[38;5;181m'      197 $'\e[38;5;180m'   198 $'\e[38;5;180m'   199 $'\e[38;5;180m'  200 $'\e[38;5;248m' 201 $'\e[38;5;231m'          202 $'\e[38;5;223m'      203 $'\e[38;5;144m'    204 $'\e[38;5;238m'    205 $'\e[38;5;240m'    206 $'\e[38;5;236m'    207 $'\e[38;5;255m'    208 $'\e[38;5;189m'   209 $'\e[38;5;188m'   210 $'\e[38;5;146m'     211 $'\e[38;5;67m'     212 $'\e[38;5;60m'     213 $'\e[38;5;237m'     214 $'\e[38;5;23m'     215 $'\e[38;5;195m'    216 $'\e[38;5;255m'
  reset $'\e[0m' wred_1 $'\e[38;5;231m' blush_1 $'\e[38;5;224m' cream_5 $'\e[38;5;224m' blush_2 $'\e[38;5;217m' red_pale $'\e[38;5;217m' wred_2 $'\e[38;5;217m' blush_3 $'\e[38;5;217m' sunset_4 $'\e[38;5;217m' red_light $'\e[38;5;210m' blush_4 $'\e[38;5;210m' wred_3 $'\e[38;5;210m' blush_5 $'\e[38;5;203m' red_coral $'\e[38;5;203m' wred_4 $'\e[38;5;203m' red_bright $'\e[38;5;196m' red_pure $'\e[38;5;196m' wred_5 $'\e[38;5;196m' red_dark $'\e[38;5;124m' red_blood $'\e[38;5;124m' pastel_peach $'\e[38;5;223m' honey_1 $'\e[38;5;223m' orange_pale $'\e[38;5;223m' sunset_3 $'\e[38;5;223m' honey_2 $'\e[38;5;222m' honey_3 $'\e[38;5;222m' orange_light $'\e[38;5;216m' honey_5 $'\e[38;5;215m' sunset_5 $'\e[38;5;216m' orange_soft $'\e[38;5;215m' orange_mid $'\e[38;5;209m' orange_burnt $'\e[38;5;208m' orange_vivid $'\e[38;5;202m' oak_4 $'\e[38;5;173m' oak_5 $'\e[38;5;173m' butter_1 $'\e[38;5;230m' butter_2 $'\e[38;5;230m' pastel_lemon $'\e[38;5;229m' butter_3 $'\e[38;5;229m' sunset_1 $'\e[38;5;229m' butter_4 $'\e[38;5;228m' butter_5 $'\e[38;5;227m' nlime_1 $'\e[38;5;226m' honey_4 $'\e[38;5;221m' yellow $'\e[38;5;220m' pastel_mint $'\e[38;5;158m' sage_1 $'\e[38;5;151m' leaf_5 $'\e[38;5;150m' leaf_4 $'\e[38;5;114m' green_light $'\e[38;5;120m' steel_2 $'\e[38;5;66m' jade_5 $'\e[38;5;72m' moss_1 $'\e[38;5;107m' leaf_3 $'\e[38;5;71m' jade_4 $'\e[38;5;71m' moss_2 $'\e[38;5;65m' ngreen_5 $'\e[38;5;34m' bgrey_3 $'\e[38;5;66m' green_army $'\e[38;5;65m' jade_3 $'\e[38;5;65m' fern_1 $'\e[38;5;65m' sage_4 $'\e[38;5;65m' moss_3 $'\e[38;5;65m' leaf_2 $'\e[38;5;64m' green_dark $'\e[38;5;28m' green_forest $'\e[38;5;22m' moss_5 $'\e[38;5;22m' nlime_3 $'\e[38;5;154m' nlime_4 $'\e[38;5;118m' ngreen_4 $'\e[38;5;40m' ngreen_3 $'\e[38;5;40m' nlime_5 $'\e[38;5;82m' ngreen_1 $'\e[38;5;46m' green_neon $'\e[38;5;46m' ngreen_2 $'\e[38;5;46m' teal_5 $'\e[38;5;23m' teal_4 $'\e[38;5;23m' jade_1 $'\e[38;5;23m' teal_3 $'\e[38;5;23m' teal_2 $'\e[38;5;23m' teal_1 $'\e[38;5;23m' ice_1 $'\e[38;5;195m' cyan_4 $'\e[38;5;195m' ice_5 $'\e[38;5;153m' pastel_sky $'\e[38;5;153m' cyan_3 $'\e[38;5;153m' ice_6 $'\e[38;5;153m' denim_4 $'\e[38;5;153m' cyan_2 $'\e[38;5;117m' blue_light $'\e[38;5;117m' azure_1 $'\e[38;5;111m' ice_4 $'\e[38;5;110m' denim_2 $'\e[38;5;110m' cyan_1 $'\e[38;5;74m' denim_1 $'\e[38;5;68m' azure_2 $'\e[38;5;69m' azure_3 $'\e[38;5;69m' elec_1 $'\e[38;5;32m' azure_4 $'\e[38;5;27m' blue_royal $'\e[38;5;27m' azure_5 $'\e[38;5;27m' elec_2 $'\e[38;5;27m' neon_blue $'\e[38;5;20m' elec_3 $'\e[38;5;18m' elec_4 $'\e[38;5;17m' peri_1 $'\e[38;5;231m' violet_5 $'\e[38;5;189m' lilac_2 $'\e[38;5;189m' peri_3 $'\e[38;5;153m' lilac_3 $'\e[38;5;183m' lilac_4 $'\e[38;5;183m' purple_light $'\e[38;5;183m' violet_4 $'\e[38;5;147m' lilac_5 $'\e[38;5;147m' peri_4 $'\e[38;5;111m' peri_5 $'\e[38;5;105m' violet_3 $'\e[38;5;104m' violet_2 $'\e[38;5;62m' violet_1 $'\e[38;5;56m' purple_deep $'\e[38;5;93m' neon_purple $'\e[38;5;92m' neon_magenta $'\e[38;5;128m' neon_pink $'\e[38;5;162m' pink_hot $'\e[38;5;205m' pink_light $'\e[38;5;218m' pastel_pink $'\e[38;5;217m' red_soft $'\e[38;5;210m' nlime_2 $'\e[38;5;190m' blue_cyan $'\e[38;5;51m' neon_red $'\e[38;5;161m' white $'\e[97m' paper_1 $'\e[38;5;231m' fade_1 $'\e[38;5;231m' paper_2 $'\e[38;5;255m' paper_3 $'\e[38;5;255m' paper_4 $'\e[38;5;254m' slate_5 $'\e[38;5;253m' fade_2 $'\e[38;5;253m' taupe_5 $'\e[38;5;253m' char_5 $'\e[38;5;253m' ink_5 $'\e[38;5;252m' grey_light $'\e[38;5;252m' paper_5 $'\e[38;5;252m' fade_3 $'\e[38;5;251m' ash_5 $'\e[38;5;251m' slate_4 $'\e[38;5;250m' taupe_4 $'\e[38;5;250m' ash_4 $'\e[38;5;249m' char_4 $'\e[38;5;145m' ink_4 $'\e[38;5;248m' fade_4 $'\e[38;5;248m' ash_3 $'\e[38;5;248m' slate_3 $'\e[38;5;247m' stone_1 $'\e[38;5;247m' taupe_3 $'\e[38;5;246m' ash_2 $'\e[38;5;246m' grey_mid $'\e[38;5;245m' sage_3 $'\e[38;5;244m' ash_1 $'\e[38;5;102m' char_3 $'\e[38;5;244m' stone_2 $'\e[38;5;102m' vellum_ink $'\e[38;5;244m' slate_2 $'\e[38;5;244m' bgrey_1 $'\e[38;5;243m' ink_3 $'\e[38;5;243m' stone_3 $'\e[38;5;243m' taupe_2 $'\e[38;5;243m' bgrey_2 $'\e[38;5;241m' jade_2 $'\e[38;5;240m' stone_4 $'\e[38;5;241m' fern_2 $'\e[38;5;239m' slate_1 $'\e[38;5;59m' char_2 $'\e[38;5;240m' taupe_1 $'\e[38;5;239m' ink_2 $'\e[38;5;239m' stone_5 $'\e[38;5;239m' slate_green $'\e[38;5;238m' fern_3 $'\e[38;5;237m' grey_dark $'\e[38;5;238m' bgrey_5 $'\e[38;5;238m' char_1 $'\e[38;5;237m' fern_4 $'\e[38;5;235m' ink_1 $'\e[38;5;235m' black $'\e[38;5;30m' cream_1 $'\e[38;5;231m' cream_2 $'\e[38;5;231m' cream_3 $'\e[38;5;255m' cream_4 $'\e[38;5;230m' cream $'\e[38;5;255m' vellum_1 $'\e[38;5;255m' mist $'\e[38;5;255m' vellum_2 $'\e[38;5;254m' vellum_3 $'\e[38;5;253m' vellum_4 $'\e[38;5;187m' sand $'\e[38;5;187m' oak_1 $'\e[38;5;187m' vellum_5 $'\e[38;5;181m' oak_2 $'\e[38;5;180m' oak_3 $'\e[38;5;180m' clay $'\e[38;5;180m' fog $'\e[38;5;248m' orange_white $'\e[38;5;231m' sunset_2 $'\e[38;5;223m' sage_2 $'\e[38;5;144m' moss_4 $'\e[38;5;238m' sage_5 $'\e[38;5;240m' leaf_1 $'\e[38;5;236m' cyan_5 $'\e[38;5;255m' ice_3 $'\e[38;5;189m' ice_2 $'\e[38;5;188m' denim_3 $'\e[38;5;146m' steel_1 $'\e[38;5;67m' bgrey_4 $'\e[38;5;60m' steel_3 $'\e[38;5;237m' steel_4 $'\e[38;5;23m' peri_2 $'\e[38;5;195m' lilac_1 $'\e[38;5;255m'
)
_cvars(){
  local k
  for k in ${(k)c}; do
    typeset -g c$k="${c[$k]}"
  done
}
show_colors(){
  _cvars
  emulate -L zsh
  setopt local_options

  local -i COLS=6 CELLW=12 CATW=9
  local BOX="${c171}"
  local -i BODYW=$(( 1 + COLS * CELLW + 1 ))

  # ── EDIT ORDER HERE ───────────────────────────────────────
  local -a GROUPS=( RED ORANGE YELLOW GREEN BLUE VIOLET PASTEL NEON GREYSCALE OTHER )
  local -A MEMBERS
  MEMBERS[RED]="1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19"
  MEMBERS[ORANGE]="20 21 22 23 24 25 26 27 28 29 30 31 32 33 34"
  MEMBERS[YELLOW]="35 36 37 38 39 40 41 42 24 25 43 44"
  MEMBERS[GREEN]="45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80"
  MEMBERS[BLUE]="81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 102 103 104"
  MEMBERS[VIOLET]="105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124"
  MEMBERS[PASTEL]="124 5 6 125 126 29 9 26 20 22 45 37 49 46 51 80 114 87 108 107 112 109 124"
  MEMBERS[NEON]="42 127 2 67 68 4 128 71 7 72 73 74 70 10 69 12 56 98 122 121 129 17 120 102"
  MEMBERS[GREYSCALE]="130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183"
  MEMBERS[OTHER]="184 185 186 187 188 189 190 191 192 193 194 195 196 197 198 199 200 33 34 0 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216"
  # ────────────────────────────────────────────────────────────

  local L=${(l:CATW+2::═:)}  Lh=${(l:CATW+2::━:)}  Ld=${(l:CATW+2::╶:)}
  local R=${(l:BODYW::═:)}   Rh=${(l:BODYW::━:)}   Rd=${(l:BODYW::╶:)}
  _sc_row(){
    local label="$1"; shift
    local -a cells=( "$@" )
    local -i i
    printf "%s║%s %s%-*s%s %s│ " \
      "$BOX" "$c0" "$cbold" $CATW "$label" "$c0" "$BOX"
    for (( i = 1; i <= COLS; i++ )); do
      if (( i <= ${#cells} )); then
        local code=${cells[i]}
        if [[ -n ${c[$code]} ]]; then
          printf "%s%-*s" "${c[$code]}" $CELLW "$code color"
        else
          printf "%s%-*s" "$c0" $CELLW "$code ??"
        fi
      else
        printf "%-*s" $CELLW ""
      fi
    done
    printf "%s ║%s\n" "$BOX" "$c0"
  }
  local title="Color Codes"
  local -i lpad=$(( (BODYW - ${#title}) / 2 ))
  local -i rpad=$(( BODYW - ${#title} - lpad ))

  print -r -- ""
  print -r -- "${cbold}COLORS TABLE:${c0}"
  print -r -- "${BOX}╔${L}╤${R}╗${c0}"
  printf "%s║%s %s%-*s%s %s┃%*s%s%*s%s║%s\n" \
    "$BOX" "$c0" "$cbold" $CATW "Cat" "$c0" "$BOX" \
    $lpad "" "${cbold}${title}${c0}" $rpad "" "$BOX" "$c0"
  print -r -- "${BOX}╟${Lh}╇${Rh}╢${c0}"

  local g label
  local -i first=1 n s e
  for g in "${GROUPS[@]}"; do
    (( first )) || print -r -- "${BOX}╟${Ld}├${Rd}╢${c0}"
    first=0
    local -a mem=( ${=MEMBERS[$g]} )
    n=${#mem}
    (( n )) || { _sc_row "$g"; continue }
    label="$g"
    for (( s = 1; s <= n; s += COLS )); do
      e=$(( s + COLS - 1 )); (( e > n )) && e=$n
      _sc_row "$label" "${(@)mem[s,e]}"
      label=""
    done
  done
  print -r -- "${BOX}╚${L}╧${R}╝${c0}"
  print -r -- "${cdim}entries may appear in more than one group${c0}"
  print -r -- ""
}
_show_colors(){
  _cvars
  printf "${c0}0\t${c1}1\t${c2}2\t${c3}3\t${c4}4\t${c5}5\t${c6}6\t${c7}7\t${c8}8\t${c9}9\t${c10}10\t${c11}11\n${c12}12\t${c13}13\t${c14}14\t${c15}15\t${c16}16\t${c17}17\t${c18}18\t${c19}19\t${c20}20\t${c21}21\t${c22}22\t${c23}23\n${c24}24\t${c25}25\t${c26}26\t${c27}27\t${c28}28\t${c29}29\t${c30}30\t${c31}31\t${c32}32\t${c33}33\t${c34}34\t${c35}35\n${c36}36\t${c37}37\t${c38}38\t${c39}39\t${c40}40\t${c41}41\t${c42}42\t${c43}43\t${c44}44\t${c45}45\t${c46}46\t${c47}47\n${c48}48\t${c49}49\t${c50}50\t${c51}51\t${c52}52\t${c53}53\t${c54}54\t${c55}55\t${c56}56\t${c57}57\t${c58}58\t${c59}59\n${c60}60\t${c61}61\t${c62}62\t${c63}63\t${c64}64\t${c65}65\t${c66}66\t${c67}67\t${c68}68\t${c69}69\t${c70}70\t${c71}71\n${c72}72\t${c73}73\t${c74}74\t${c75}75\t${c76}76\t${c77}77\t${c78}78\t${c79}79\t${c80}80\t${c81}81\t${c82}82\t${c83}83\n${c84}84\t${c85}85\t${c86}86\t${c87}87\t${c88}88\t${c89}89\t${c90}90\t${c91}91\t${c92}92\t${c93}93\t${c94}94\t${c95}95\n${c96}96\t${c97}97\t${c98}98\t${c99}99\t${c100}100\t${c101}101\t${c102}102\t${c103}103\t${c104}104\t${c105}105\t${c106}106\t${c107}107\n${c108}108\t${c109}109\t${c110}110\t${c111}111\t${c112}112\t${c113}113\t${c114}114\t${c115}115\t${c116}116\t${c117}117\t${c118}118\t${c119}119\n${c120}120\t${c121}121\t${c122}122\t${c123}123\t${c124}124\t${c125}125\t${c126}126\t${c127}127\t${c128}128\t${c129}129\t${c130}130\t${c131}131\n${c132}132\t${c133}133\t${c134}134\t${c135}135\t${c136}136\t${c137}137\t${c138}138\t${c139}139\t${c140}140\t${c141}141\t${c142}142\t${c143}143\n${c144}144\t${c145}145\t${c146}146\t${c147}147\t${c148}148\t${c149}149\t${c150}150\t${c151}151\t${c152}152\t${c153}153\t${c154}154\t${c155}155\n${c156}156\t${c157}157\t${c158}158\t${c159}159\t${c160}160\t${c161}161\t${c162}162\t${c163}163\t${c164}164\t${c165}165\t${c166}166\t${c167}167\n${c168}168\t${c169}169\t${c170}170\t${c171}171\t${c172}172\t${c173}173\t${c174}174\t${c175}175\t${c176}176\t${c177}177\t${c178}178\t${c179}179\n${c180}180\t${c181}181\t${c182}182\t${c183}183\t${c184}184\t${c185}185\t${c186}186\t${c187}187\t${c188}188\t${c189}189\t${c190}190\t${c191}191\n${c192}192\t${c193}193\t${c194}194\t${c195}195\t${c196}196\t${c197}197\t${c198}198\t${c199}199\t${c200}200\t${c201}201\t${c202}202\t${c203}203\n${c204}204\t${c205}205\t${c206}206\t${c207}207\t${c208}208\t${c209}209\t${c210}210\t${c211}211\t${c212}212\t${c213}213\t${c214}214\t${c215}215\n${c216}216${c0}\n"
}
reset=$'\e[0m'
alias _show_color='_show_colors' show_color='_show_colors' colors='show_colors' _colors='show_colors' color_grid='_show_colors' _color_grid='_show_colors'
clr_favs=("130" "90" "112" "45" "169")
fav_clrs() {
  _key command k && sleep 0.1
  local clr
  printf "$c13$underline\nFavorite Colors:$underline_off$c0" && echo ""
  for clr in "${clr_favs[@]}"; do
    printf ' %s: is this color.%s\n' "${c[$clr]}${bold}c${clr}" "$reset"
  done && echo "$c0"
}
# --- Initializer Blocks ---
_init_keys() {
  local k
  local -a keys
  if [[ ${(t)c} == association* ]]; then
    keys=( ${(k)c} )
  else
    keys=( {1..${#c}} )
  fi
  for k in $keys; do
    typeset -g -- "c$k=${c[$k]}"
  done
}
_init_styles() {
  local esc=$'\e'
  typeset -g bold="${esc}[1m" thin="${esc}[2m" italic="${esc}[3m" underline="${esc}[4m" blink="${esc}[5m" reverse="${esc}[7m" hidden="${esc}[8m"
  typeset -g _b="${esc}[1m" _t="${esc}[2m" _i="${esc}[3m" _u="${esc}[4m" _bl="${esc}[5m" _r="${esc}[7m" _h="${esc}[8m"
  typeset -g bl="${esc}[5m"
  typeset -g bold_italic="${esc}[1;3m" bold_underline="${esc}[1;4m" bold_blink="${esc}[1;5m"
  typeset -g italic_underline="${esc}[3;4m" italic_blink="${esc}[3;5m"
  typeset -g underline_blink="${esc}[4;5m"
  typeset -g bold_italic_underline="${esc}[1;3;4m"
  typeset -g _b_i="${esc}[1;3m" _b_u="${esc}[1;4m" _b_bl="${esc}[1;5m"
  typeset -g _i_u="${esc}[3;4m" _i_bl="${esc}[3;5m"
  typeset -g _u_bl="${esc}[4;5m"
  typeset -g _b_i_u="${esc}[1;3;4m"
}
set_favs(){
  typeset -g white=${c130} red=${c12} orange=${c30} yellow=${c40} green=${c45} blue=${c90} purple=${c112} indigo=${c113} grey=${c169} _grey=${c169} lgrey=${c140} dgrey=${c179}
  typeset -g reset=${c0}${white}
  typeset -g _b=${bold} _bo=${bold_off} _t=${thin} _to=${thin_off} _u=${underline} _uo=${underline_off} _i=${italic} _io=${italic_off} _bl=${blink} _blo=${blink_off} _r=${reverse} _ro=${reverse_off} _h=${hidden} _ho=${hidden_off} _s=${strike} _so=${strike_off}
}
# --- Styling Blocks ---
style(){
  local -A code=( bold 1 thin 2 italic 3 underline 4 blink 5 reverse 7 hidden 8 )
  local -a sgr
  local s
  for s in "$@"; do
    [[ -n $code[$s] ]] && sgr+=( $code[$s] )
  done
  print -rn -- $'\e['${(j:;:)sgr}m
}
bold_off=$'\e[22m'; thin_off=$'\e[22m'; italic_off=$'\e[23m'; underline_off=$'\e[24m'; blink_off=$'\e[25m'; reverse_off=$'\e[27m'; hidden_off=$'\e[28m'
strikethrough(){
  local text="$1" i out=""
  for (( i = 1; i <= ${#text}; i++ )); do
    out+="${text[i]}"$'̶'
  done
  print -rn -- "$out"
}
alias strike="strikethrough"
strike_off=""
# Execute Initializers in Correct Dependency Order
_init_keys
_init_styles
set_favs
# Useful echo / styling functions
_b(){ printf "${bold}"; }
_bo(){ printf "${bold_off}"; }
_i(){ printf "${italic}"; }
_io(){ printf "${italic_off}"; }
_u(){ printf "${underline}"; }
_uo(){ printf "${underline_off}"; }
_t(){ printf "${thin}"; }
_to(){ printf "${thin_off}"; }
_s(){ printf "${strike}"; }
_so(){ printf "${strike_off}"; }
_bl(){ printf "${blink}"; }
_blo(){ printf "${blink_off}"; }
_r(){ printf "${reverse}"; }
_ro(){ printf "${reverse_off}"; }
_h(){ printf "${hidden}"; }
_ho(){ printf "${hidden_off}"; }
_printer_helper_(){  # shared by _echo and _printf: styles in "$@[1,-2]", text = last arg → REPLY = styled text (no newline)
  local text="${@[-1]}" s on="" off=""
  local -A code=( bold 1 thin 2 italic 3 underline 4 blink 5 reverse 7 hidden 8 _b 1 _t 2 _i 3 _u 4 _bl 5 bl 5 _r 7 _h 8 )
  local -A stop=( bold 22 thin 22 italic 23 underline 24 blink 25 reverse 27 hidden 28 _b 22 _t 22 _i 23 _u 24 _bl 25 bl 25 _r 27 _h 28 )
  local -A off_map=( _bo 22 _to 22 _io 23 _uo 24 _blo 25 _ro 27 _ho 28 bold_off 22 thin_off 22 italic_off 23 underline_off 24 blink_off 25 reverse_off 27 hidden_off 28 )
  for s in "${@[1,-2]}"; do
    if [[ $s == strike ]]; then
      text=$(strike "$text")
    elif [[ -n ${off_map[$s]} ]]; then
      on+=$'\e['${off_map[$s]}m
    elif [[ -n ${code[$s]} ]]; then
      on+=$'\e['${code[$s]}m; off+=$'\e['${stop[$s]}m
    elif [[ -n ${c[$s]} ]]; then
      on+=${c[$s]}; off+=$'\e[39m'
    elif [[ $s == $'\e['* ]]; then
      on+=$s; off+=$'\e[39m'
    elif [[ $s == [A-Za-z_]* && -n ${(P)s} ]]; then
      on+=${(P)s}; off+=$'\e[39m'
    else
      print -u2 -- "${funcstack[2]:-_style}: unknown style '$s'"
    fi
  done
  REPLY="${on}${text}${off}"
}
_echo(){    # _echo [styles…] text  → styled text + newline (text printed exactly as given)
  (( $# )) || { echo; return }
  _printer_helper_ "$@"; print -r -- "$REPLY"
}
_printf(){  # _printf [styles…] text  → styled text, NO newline; \n \t etc. in the text work like printf
  (( $# )) || return 0
  _printer_helper_ "$@"; print -n -- "$REPLY"
}
bold(){
  _b && echo "${1}" && _bo
}
_echo_func(){
  _echo bold white white
  _echo blink red red
  _echo underline orange orange
  _echo strike yellow yellow
  _echo reverse green green
  _echo blue blue
  _echo purple purple
  _echo indigo indigo
  _echo grey grey
  _echo lgrey lgrey
  _echo dgrey dgrey
  _echo reset reset
}
blue_grey(){
  local expr shown result
  if [[ "$*" == *'{'* ]]; then
    print -r -- "${yellow}⚠ f1 usage:${reset}"
    cat <<'EOF'
f1 PWD                    # ${PWD}: /Users/henryblair/...
f1 '${f:t}'               # zsh modifiers
f1 '$(date)'              # command substitution
f1 '$((60*60*24))'        # arithmetic
f1 '~/Documents'          # tilde → /Users/henryblair/Documents
f1 '*.pdf'                # globs → lists matching files
f1 '${PWD}' '$(whoami)'   # several at once
EOF
    sleep 1
  fi
  for expr in "$@"; do
    if [[ $expr =~ '^[A-Za-z_][A-Za-z0-9_]*$' ]]; 
    then shown="\${$expr}"
    else shown=$expr
    fi
    result=$(eval "print -r -- $shown" 2>&1)
printf '%s%-14s %s%s%s\n' "$blue" "$shown:" "$grey" "$result" "$reset"
  done
}
