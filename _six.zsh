#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                            Coding Tutorials                              ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
coding_tutorials(){
  comment(){
    : 
    # this is a script which prints out commented coding tutorials
  }
  _zsh_indirect_expansion(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║          Example below uses name="A_string"; A_string="_zsh_filename_conventions"   ║
╠══════════════╤══════════════╦════════════════════════════════╦══════════════════════╣
║ Expression   │ Term         │ Meaning                        │ Example              ║
╟──────────────┼──────────────┼────────────────────────────────┼──────────────────────╢
║ $name        │ normal       │ … expands value stored in name │ … "A_string"         ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ ${(P)name}   │ indirect     │ … treats $name as another      │ … "_zsh_filename_    ║
║              │ expansion    │   variable's NAME, then gets   │    conventions"      ║
║              │              │   that variable's value        │                      ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ (P)          │ flag         │ … tells zsh the value is the   │ … parameter          ║
║              │              │   NAME of another parameter    │   indirection        ║
╚══════════════╧══════════════╩════════════════════════════════╩══════════════════════╝
Practical example: without indirect expansion it requires 3 lines of code.
  choice="A"; 
  choice_var="${choice}_string";
  A_string="_zsh_filename_conventions"
  echo choice_var="A_string" ⮕ (doesnt print _zsh_filename_conventions); 
    instead, it evaluates choice var rather than double evaluating...
      
Practical example: with indirect expansion it only takes one.
  tutorial="${(P)choice_var}"
    → tutorial="_zsh_filename_conventions"
  choice="A"; 
  choice_var="${choice}_string";
  "_zsh_filename_conventions"
  echo "${${choice}_string}"
  case $choice in [Aa]*) ;; esac 
Therefore:
  functions "$tutorial"
becomes:
  functions "_zsh_filename_conventions"
  
  
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Think of it like **mailboxes in an apartment building**.
Suppose you have:
choice="a"
A_string="_zsh_filename_conventions"
You want the user typing `a` to eventually give you:
_zsh_filename_conventions
The problem is that there are **two separate jobs**:
1. Build the name of the variable you want: `A_string`
2. Look inside that variable and get its value: `_zsh_filename_conventions`
### Everyday analogy: mailbox number vs. what's inside the mailbox
Imagine:
choice = A
means:
> "Go to mailbox A_string."
And mailbox `A_string` contains:
_zsh_filename_conventions
This line:
local choice_var="${choice:u}_string"
only constructs the **mailbox label**.
If:
choice="a"
then:
${choice:u}
means uppercase `choice`:
a
↓
A
then appending `_string` gives:
A_string
So:
local choice_var="${choice:u}_string"
produces:
choice_var="A_string"
At this point you do **not** yet have:
_zsh_filename_conventions
You merely have the *name of the variable* that contains it.
---
Then this:
local tutorial="${(P)choice_var}"
says:
> "`choice_var` contains the NAME of another parameter. Go look up that parameter."
So:
choice_var
    ↓
"A_string"
    ↓
(P) says: treat "A_string" as a variable name
    ↓
$A_string
    ↓
"_zsh_filename_conventions"
Therefore:
tutorial="_zsh_filename_conventions"
### Why doesn't this do the same thing?
${${choice}_string}
Because you're conceptually saying:
> "Expand `$choice`, stick `_string` onto the result, and somehow automatically treat the resulting text as another variable."
But **constructing text that happens to look like a variable name does not automatically mean "look up this variable."**
For example:
choice="A"
echo "${choice}_string"
prints:
A_string
It doesn't magically print the value of `$A_string`.
That's the key distinction:
| Expression             | What you're asking zsh for                      | Result                      |
| ---------------------- | ----------------------------------------------- | --------------------------- |
| `$choice`              | value of `choice`                               | `a`                         |
| `${choice:u}`          | uppercase value of `choice`                     | `A`                         |
| `"${choice:u}_string"` | build some text                                 | `A_string`                  |
| `$choice_var`          | value of `choice_var`                           | `A_string`                  |
| `${(P)choice_var}`     | treat `A_string` as another variable's **name** | `_zsh_filename_conventions` |
So `(P)` is essentially:
> **"The value I have is not the answer; it is the name/address of where the answer is stored."**
A very normal real-life programming example would be user settings:
theme_dark="black"
theme_light="white"
mode="dark"
You could dynamically determine which variable to read:
local setting_name="theme_${mode}"
local color="${(P)setting_name}"
Flow:
mode
 ↓
dark
"theme_${mode}"
 ↓
theme_dark
${(P)setting_name}
 ↓
$theme_dark
 ↓
black
That's why your menu code is a good use case:
A_string="_zsh_filename_conventions"
B_string="_zsh_indirect_expansion"
read choice
local choice_var="${choice:u}_string"
local tutorial="${(P)choice_var}"
If the user enters:
b
then:
b
→ B
→ B_string
→ _zsh_indirect_expansion
and now:
"$tutorial"
actually runs:
_zsh_indirect_expansion
So I would mentally translate the two lines as:
local choice_var="${choice:u}_string"
# Build the NAME of the variable I want.
local tutorial="${(P)choice_var}"
# Open that named variable and get what is stored inside.
HEREDOC
  }
  _zsh_var_expansion(){
    cat  << 'HEREDOC'
  CH && sleep 1
  printf "${c12}Welcome to f_exp()\!${c520}\n"
  printf "This function demonstrates how Zsh path expansions work.\n"
  printf "Let's begin.\n\n"
  printf "${c261}1. Enter your filepath:${c280}\n" # && read "f? " ← uncomment here
  f="path/to/parent/filename.ext" # comment out this line
  printf "\n${c261}2. Populating expansions of \$f (${f})...${c510}\n"
  printf "   \${f}:     ${c310}%s/${c106}%s${c510}\n" "${f:h}" "${f:t}"
  printf "${c310}   \${f:h}:   %-25s ${c533}# Directory path (head)${c510}\n" "${f:h}"
  printf "${c106}   \${f:t}:   %-25s ${c533}# Filename + extension (tail)${c510}\n" "${f:t}"
  printf "${c359}   \${f:r}:   %-25s ${c533}# Full path without extension (root)${c510}\n" "${f:r}"
  printf "${c359}   \${f:r:t}: %-25s ${c533}# Same result as \${f:t:r} (less standard)${c510}\n" "${f:r:t}"
  printf "${c7}   \${f:e}:   %-25s ${c533}# File extension only (extension)${c510}\n" "${f:e}"
  printf "${c7}   \${f:t:r}: %-25s ${c533}# Filename WITHOUT extension${c510}\n" "${f:t:r}"

  f="path/to/parent/fil-_name-_1.ext"
  printf "\n${c261}3. Nested & Pattern Expansions: \n"
  printf "${c510}   \$f:              %-20s ${c533}# path/to/parent/fil${c207}-_${c533}name${c207}-_${c533}1.ext${c520}\n"
  printf "${c510}   \${\${f:t}##*_}:   %-20s ${c533}# Remove longest match ending in ${c207}'_'${c533}\n" "${${f:t}##*_}"
  printf "${c510}   \${\${f:t}##*-}:   %-20s ${c533}# Remove longest match ending in ${c207}'-'${c533}\n" "${${f:t}##*-}"
  printf "${c510}   \${\${f:t}#*_}:    %-20s ${c533}# Remove shortest match ending in ${c207}'_'${c533}\n" "${${f:t}#*_}"
  printf "${c510}   \${\${f:t}#*-}:    %-20s ${c533}# Remove shortest match ending in ${c207}'-'${c533}\n" "${${f:t}#*-}"
  printf "${c510}   \${\${f:t:r}##*_}: %-20s ${c533}# Strip longest through '_' (no extension)\n" "${${f:t:r}##*_}"
HEREDOC
  }
  _zsh_var_math(){
    :
    cat << 'HEREDOC'
Need to add tutorial for this
HEREDOC
  }
  _zsh_filename_conventions(){
    cat <<'HEREDOC'
╔════════════════════════════════════════════════════════════════════════════════════╗
║            Example below uses if f="/Users/henry/docs/paper.final.pdf"             ║
╠══════════╤════════════╦═════════════════════════════════╦══════════════════════════╣
║ Modifier │ Term       │ Meaning                         │ Example                  ║
╟──────────┼────────────┼─────────────────────────────────┼──────────────────────────╢
║ :r       │ root       │ … removes the final extension   │ … "paper.final"          ║
╟╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ :e       │ extension  │ … returns only final extension  │ … "pdf"                  ║
╟╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ :h       │ head       │ … directory/path portion        │ … "/Users/henry/docs"    ║
╟╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ :t       │ tail       │ … filename portion only         │ … "paper.final.pdf"      ║
╚══════════╧════════════╧═════════════════════════════════╧══════════════════════════╝
HEREDOC
  }
  _zsh_array_dispatch(){
    cat <<'HEREDOC'
╔═════════════════════════════════════════════════════════════════════════════════════╗
║   Menu dispatch: 13 X_string globals + a 13-arm case  ->  one array                  ║
╠══════════════════╤══════════════╦════════════════════════════════╦═══════════════════╣
║ Expression       │ Term         │ Meaning                        │ Example           ║
╟──────────────────┼──────────────┼────────────────────────────────┼───────────────────╢
║ ${a[3]}          │ subscript    │ … the 3rd element (1-based!)   │ … "boomerframe"   ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ ${a[(Ie)C]}      │ reverse      │ … the INDEX of element "C",    │ … 3               ║
║                  │ subscript    │   or 0 when it isn't there     │                   ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ (I)              │ flag         │ … give me the index, not the   │ … I = Index       ║
║                  │              │   value; LAST match            │                   ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ (e)              │ flag         │ … match EXACTLY; no globbing   │ … e = exact       ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ ( {A..Z} )       │ brace range  │ … builds A B C … Z             │ … no typing them  ║
╟╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶├╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╢
║ "$fn"            │ dispatch     │ … run the function whose NAME  │ … runs boomerframe║
║                  │              │   is in $fn                    │                   ║
╚══════════════════╧══════════════╩════════════════════════════════╩═══════════════════╝
THE PROBLEM
A menu has THREE lists that must stay in step:
  1. the printed menu lines        A. framify   B. unframify   C. boomerframe …
  2. the letter -> name mapping    A_string="framify"  B_string="unframify" …
  3. the letter -> action mapping  [Aa]*) … && framify ;;  [Bb]*) … && unframify ;;
Adding ONE entry means editing all three. Forget one and the menu lies to you:
it prints "Running speedster" and then runs ch_dims.
THE FIX: ONE list, three uses
  local -a fns=( framify unframify boomerframe … _frame_scan )
  local -a keys=( {A..Z} )
`fns` is now the single source of truth. Everything else is derived from it.
  1. PRINT the menu by walking it:
       for (( i = 1; i <= $#fns; i++ )); do
         print -r -- "  ${keys[i]}. ${fns[i]}"
       done
  2. LOOK UP the letter with a reverse subscript:
       n=${keys[(Ie)${choice[1]:u}]}
     Normal subscript:   value at an index    keys[3]      -> "C"
     Reverse subscript:  index of a value     keys[(Ie)C]  -> 3
     They are inverses of each other. That is the whole trick.
  3. DISPATCH by name — no case statement at all:
       fn=${fns[n]}
       "$fn"
     A bare "$fn" runs the command named by its value.
WALKTHROUGH — user types "c"
    choice="c"
      ↓  ${choice[1]}          first character only
    "c"
      ↓  :u                    uppercase
    "C"
      ↓  ${keys[(Ie)C]}        index of "C" in ( A B C … Z )
    3
      ↓  ${fns[3]}
    "boomerframe"
      ↓  "$fn"
    runs boomerframe
WHY (I) AND (e) BOTH
  (I) alone still treats the subscript as a PATTERN:
      a=( framify gif webp )
      echo ${a[(I)g*]}      ->  2      "g*" globbed and matched "gif"
  With (e) it must match the literal text:
      echo ${a[(Ie)g*]}     ->  0      nothing is literally named "g*"
  For a menu you want (e). Otherwise a user typing a glob character
  silently selects some unrelated entry.
  (I) returns the LAST match and 0 for no match — which is exactly the
  error check you need, for free:
      (( n )) || { print -u2 "no such option: $choice"; return 1 }
  Lowercase (i) is the mirror image: FIRST match, and $#a+1 for no match.
  Easy to confuse. (I) is the one that gives you a falsy miss.
WHAT ABOUT ${(P)…} ?
  (P) also maps a letter to a name, via a variable per entry:
      A_string="framify"
      choice_var="${choice:u}_string"
      fn="${(P)choice_var}"          -> "framify"
  It works, but you are still hand-writing one assignment per entry, so
  the list is not truly single-source. Use (P) when the names are NOT a
  list — theme_dark / theme_light, where "dark" comes from somewhere else
  entirely. Use an array when they are a list, like a menu.
A BUG THE ARRAY VERSION ALSO FIXES
  A_string="framify"
  inside a function is a GLOBAL assignment (no `local`, no `typeset`).
  _vid_helper and teaching_menu both set A_string and B_string, so
  whichever ran last wins, and they silently overwrite each other.
  local -a fns=( … ) is scoped to the function. Nothing leaks.
ADDING AN ENTRY
  before:  a menu line + an X_string= + a case arm   (3 edits)
  after:   one word appended to fns                  (1 edit)
HEREDOC
  }
  if_file_exists_logic(){
    cat <<'HEREDOC'
Lesson A
  [[ -f ${exmpl} ]]                               → says file ${exmpl} exists                                   note: you can use -d instead of -f for directories...
  [[ ! -f ${exmpl} ]]                             → says file ${exmpl} does not exist


Lesson B
  [[ -f ${exmpl} ]] && func_one                   → says "if the file ${exmpl} exists, then do func_one"
  [[ ! -f ${exmpl} ]] && func_one                 → says "if the file ${exmpl} does not exist, then do func_one"


Lesson C
  [[ -f ${exmpl} ]] && func_one || alt_func       → says "if the file ${exmpl} exists, then do func_one, ** BUT ** if ${exmpl} doesnt exist, then do alt_func
  [[ ! -f ${exmpl} ]] && func_one || alt_funcm    → says "if the file ${exmpl} does not exist, then do func_one,  ** BUT ** if ${exmpl} does exist, then do alt_func"


Lesson D: Easier convention is employing if-then statements...
  if [[ -f ${exmpl} ]]; then func_one;            → it might take more space but its easier to follow and less 
  else alt_func; fi                                 complicated syntactically bc it breakes the code into more lines 
  if [[ ! -f ${exmpl} ]]; then func_one;          → You have to keep in mind that without the ifs, thens, etc, you are 
  [[ ! -f ${exmpl} ]] && func_one || alt_func       basically just doing ... && ___ && ___ && ___ || ___ && ___ && ___


See example funca(){} and funcb(){} below
CH && sleep 1 && echo "${z}Zz\n${y}Yy\n${x}Xx\n${w}Ww\n${v}Vv\n${u}Uu"
  echo "${z}Welcome"
  funca(){
    aseparator(){ printf "${y}\n\n╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶${z}" ; } 
    zseparator(){ printf "${y}╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶\n\n${z}" ; } 
    for d in *(/); do
      f="$d/${d}_1.gif"
      [[ ! -f "${f}" ]] && printf "\n${v}No ${w}\$f in \$d ($d)" || {
        aseparator && printf "\n${y}\$d contains \$f\!${z}\n  ${y}\$d: ${x}$d\n  ${y}\$f: ${x}$f\n" && zseparator && printf "Continuing"
      }
    done
  }
  funcb(){
    aseparator(){ printf "${y}\n\n╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶${z}" ; } 
    zseparator(){ printf "${y}╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶╶\n\n${z}" ; } 
    for d in *(/); do
      f="$d/${d}_1.gif"
      if [[ ! -f "$f" ]]; then 
        printf "\n${v}No ${w}\$f in \$d ($d)"
      else
        aseparator
        printf "\n${y}\$d contains \$f" && printf '!' 
        printf "${z}\n  ${y}\$d: ${x}$d\n  ${y}\$f: ${x}$f\n" 
        zseparator
        printf "Continuing"
      fi
    done
  }
HEREDOC
  } 
  _find_zsh_function(){
    :
    cat <<'HEREDOC'
    # 1. Finding Items by Name
      # Case-insensitive search: Find files named "invoice" regardless of capitalization (e.g., Invoice.pdf, INVOICE.txt).
        find /home/user/Documents -iname "*invoice*"
      # Find multiple extensions: Locate all images that are either .png or .jpg
        find . -type f \( -name "*.png" -o -name "*.jpg" \)
  
    # 2. Cleaning Up Disk Space (Size & Type)
      # You can isolate regular files (-type f) from directories (-type d) and filter by size
      # Find massive files: Search the whole system for files larger than 1 Gigabyte.bash
        find / -type f -size +1G
      # Find empty folders and files: Spot empty directories to clean up clutter.bash
        find . -type d -empty
  
    # 3. Time-Based File Management  
      # find can look at the data modification time (-mtime) or access time (-atime) in days.
      # Find recently modified files: See everything changed in the last 48 hours (less than 2 days ago).bash
        find . -type f -mtime -2
      # Find "stale" files: Find files that havent been modified in over a year (365 days).bash
        find /var/log -type f -mtime +365
      
    # 4. Security & Permissions Audits
      # Find world-writable files: Locate files that anyone on the system can modify (a major security risk).bash
        find /var/www -type f -perm 777
      # Find files belonging to a specific user:bash
        find /shared -user john
      
    # 5. Combining Search and Action (-exec vs -delete)
      # The true power of find comes from automating tasks on the results.
      # The Safest Action (Delete empty logs): The -delete flag safely deletes files right from the command.bash
        find ./logs -type f -name "*.log" -empty -delete
      # The Batch Action (Change permissions): The -exec ... {} + syntax groups hundreds of files into a single command, making it incredibly fast. This changes all directories to standard 755 permissions:bash
        find ./project -type d -exec chmod 755 {} +
      # The Individual Action (Compress old backups): The -exec ... {} \; syntax runs the command individually for every single file found. Here, it compresses files older than 30 days:bash
        # (Note: {} acts as a placeholder for the file name, and \; tells find where the command ends.)
        find ./backups -type f -mtime +30 -exec gzip {} \;
  
    # 6. Pro-Tip: The "Dry Run" Safety Check
      # Before running a destructive command like -delete or -exec rm, always run the search by itself first.
      # A. Do a dry run to see what will be targeted:
           find . -type f -name "*.tmp"
      # B. Only add the execution command once you've verified the list:
           find . -type f -name "*.tmp" -delete
HEREDOC
  }
  _python_len_stuff(){
    :
    cat <<'HEREDOC'
current_date=$(date "+%a %b %d %T %Z %Y")
my_var=$(python3 << PYDOC
text = "${current_date}"
L_result = text[:10]
R_result = text[-10:]
fL = L_result[-6:] 
fR = R_result[-4:]
print(fL)
PYDOC
)
echo "Result: ${my_var}" 
HEREDOC
   }
   _date_variations(){
    :
    cat <<'HEREDOC'
date_wk=$(date "+%a"); date_mo=$(date "+%b"); date_dy=$(date "+%d"); date_md=$(date "+%b %d"); date_mdy=$(date "+%b %d %Y"); date_time=$(date "+%T"); date_zone=$(date "+%Z"); date_tz=$(date "+%T %Z"); date_full=$(date "+%a %b %d %T %Z %Y");
blue_grey date_wk
blue_grey date_mo
blue_grey date_dy
blue_grey date_md
blue_grey date_mdy
blue_grey date_time
blue_grey date_zone
blue_grey date_tz
HEREDOC
   }
  pass_continue_return_exit(){
    cat <<'HEREDOC'
  : 
Command		Scope Affected		Exit?		What Happens Next?					Command
: (pass)	case block			0			Exits the case block				pass
							 				Continues immediately below esac	–
continue	Surrounding loop	0			Skips remaining loop item			continue
			(for/while/until)				Jumps to the next iteration.		–
return 0	Current function 	0			Immediately exits func/script;		return 0
			(or sourced script)	(success)										–
return 1	Current function 	1 			Immediately exits func/script;		return 1
			(or sourced script)	(Error)		+ Signals the error					–
exit 0		Entire shell/script	0 			Terminates script or 				exit 0
								(Success)	Closes terminal						–
exit 1		Entire shell/script	1			+ Signals the error					exit 1
								(Error)		
HEREDOC
}
  find_string(){
    cat << 'HEREDOC'
string="${1}"; f="${2:-f}"
grep -ninw "${string}" "${2}"
HEREDOC
  }
  teaching_menu(){
    A_string="_zsh_filename_conventions"; B_string="_zsh_indirect_expansion"; C_string="_zsh_array_dispatch"; 
    D_string="if_file_exists_logic"; E_string="_find_zsh_function"; F_string="_python_len_stuff"; 
    G_string="pass_continue_return_exit"; H_string="_zsh_var_math"; I_string="find_string"; 
    J_string="tutorial_name"; K_string="tutorial_name"; L_string="tutorial_name"; 
    M_string="tutorial_name"; 
    printf "Choose from the following:${c0}
  A. ${c21}${A_string}${c0}
  B. ${c21}${B_string}${c0}
  C. ${c21}${C_string}${c0}
  D. ${c21}${D_string}${c0}
  E. ${c21}${E_string}${c0}
  F. ${c21}${F_string}${c0}
  G. ${c21}${G_string}${c0}
  H. ${c21}${H_string}${c0}
  I. ${c21}${I_string}${c0}
  J. ${c21}${J_string}${c0}
  K. ${c21}${K_string}${c0}
  L. ${c21}${L_string}${c0}
  M. ${c21}${M_string}${c0}"
    read choice
    local choice_var="${choice:u}_string"
    local tutorial="${(P)choice_var}"
    qprint(){
      echo "${c0}Okay, printing ${c15}${tutorial}${c21}"
      functions "$tutorial"
    }
    qprint
  }
  # teaching_menu
}

_tutorial(){ coding_tutorials ; } 
tutorial(){ coding_tutorials ; } 
_teach_me(){ coding_tutorials ; } 
teach_me(){ coding_tutorials ; }
