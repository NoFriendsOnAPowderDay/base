#!/usr/bin/env zsh
# ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
# ┃                               Aliases                                    ┃
# ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
# Aliases
alias anki_be="run ${two}/anki_be.sh"
alias anki_html="run ${two}/anki_uw_html_from_txts.sh"
alias anki_txt="run ${two}/anki_from_txt.sh"
alias bl1='blend "$@"'
alias bl2='unblend "$@"'
alias bl3='blend_dir'
alias bl4='unblend_dir'
alias cs='printf "\033[2J\033[H"'
alias ch="CH"
alias const_map="run ${two}/const_map.sh"
alias count='noglob _count'
alias da="run ${two}/da.sh"
alias empty="command find . -depth -type d -empty -exec rmdir {} +"
alias esp="open '/Users/henryblair/Library/Application Support/espanso/match/base.yml' -a BBEdit"
alias find='rc'
alias fullscreen="ensure_fullscreen"
alias fs="ensure_fullscreen"
# alias gci="chmod +x ${two}/gci.sh && ${two}/gci.sh"
alias kill_BB='kill_BBE'
alias .km='CT && close'
alias LS="list"
alias mh="run ${three}/2/master_html.sh"
alias new="run ${two}/new.sh"
alias not_fullscreen="ensure_not_fullscreen"
alias nfs="ensure_not_fullscreen"
alias "one"='run "${two}/one.sh"'
alias py='python3'
alias recursive="rc"
alias sketchy='run "${two}/sketchy.sh"'
alias tnx_copy='open "${PWD}/query_dumps/_ALL_rows_copy.txt" -a TextEdit'
alias tnx_src='open "${PWD}/query_dumps/_ALL_rows.txt" -a TextEdit'
alias upd='run $two/uw_update.sh'
alias upd_esp="run ${two}/const_map.sh"
export uw_usr="henrymblair@gmail.com"
save_source_file(){
  : 
  # work in process...
  newdir="newdir"; 
  new_source_file="$newdir/new_source_file_$date.zshrc"
  mkdir -p newdir 
  touch new_source_file
  _key fcn f
  ozz && read "ignore?Press 'Enter' once you have copied everything in source file"
  command perl -0777 -ne '@p=split /(?=^[A-Za-z_.][\w.]*[ \t]*\(\)[ \t]*\{)/m; for my $c (@p){next unless $c=~/\S/; my @L=split /^/,$c; if($L[0]=~/^([A-Za-z_.][\w.]*)[ \t]*\(\)/){my $nm=$1;my $last=-1;for my $j (0..$#L){$last=$j if $L[$j]=~/^[ \t]*\}[ \t]*$/} if($last>=0 && $last<$#L){my @t=splice(@L,$last+1); w($nm,join("",@L)); my $t=join("",@t); w("interlude",$t) if $t=~/\S/; next} w($nm,join("",@L)); next} w($n?"interlude":"intro",$c)} sub w{my($nm,$txt)=@_;$n++;my $f=sprintf("src_%03d_%s.txt",$n,$nm);open my $F,">",$f or die $!;print $F $txt}' $ssf
  # also make all outputs go into a folder called source_file_dir_Mon-DD-YYYY → then compress the zip folder and remove the original dir so only a zip file remains.
}

# figure out what to do with these...
