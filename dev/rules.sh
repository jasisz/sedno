#!/bin/sh
# dev/rules.sh KERNELF TASKFILE [N]: the time of a check by command, and the
# substitutions split by how their groups come out: no group, every group
# once and in order (the rule only edits the text between the groups), in
# order with some dropped, another order or a group twice, a backreference in
# the pattern.  For a rule followed by 't', the runs that matched are the
# jumps taken, and their time is the rule's time less 0.3 us for a run that
# did not match (FAIL=).  Then the N commands with the most time.
# Needs a GNU sed with dev/sedprof.patch (sed 4.10, macOS clock): SEDP=.
# Development tool only (awk); no check uses it.
export LC_ALL=C
P=${SEDP:-$HOME/pestka-experiments/sedno-work/gsed-prof/sed-4.10/sed/sed}
k=$1; task=$2; n=${3:-40}
w=${TMPDIR:-/tmp}/sedno-rules.$$; mkdir -p "$w"; trap 'rm -rf "$w"' EXIT
# the commands as GNU sed numbers them: its --debug listing, a command a line
# (a line that does not begin with two spaces goes on the one before)
"$P" --debug -n -f "$k" /dev/null | awk 'NR==1{next} /^- end program/{exit} /^  /{if(l!="")print l; l=$0; next} {l=l "\\n" $0} END{print l}' > "$w/cmds"
SEDPROF="$w/prof" "$P" -u -f "$k" "$task" | cut -c1-6 | sort | uniq -c
awk -v n="$n" -v fail="${FAIL:-0.3}" '
function endre(s,i,   c){ # the index of the / that closes a regex which starts at i
  while(i<=length(s)){c=substr(s,i,1)
    if(c=="\\"){i+=2;continue}
    if(c=="["){i++; if(substr(s,i,1)=="^")i++; if(substr(s,i,1)=="]")i++; while(i<=length(s)&&substr(s,i,1)!="]")i++; i++; continue}
    if(c=="/")return i
    i++}
  return 0}
function kind(s,   e,a,pat,rep,j,c,ng,refs,last,ord,nr,seen,t){
  sub(/^ +/,"",s); a=""
  if(substr(s,1,1)=="/"){e=endre(s,2); s=substr(s,e+1); sub(/^ */,"",s); a="+addr"; if(substr(s,1,1)=="!"){s=substr(s,2); sub(/^ */,"",s)}}
  if(substr(s,1,2)!="s/"){ if(a!="")return "address"; c=substr(s,1,1); return (c=="b"||c=="t"||c=="}"||c==":")?"jump":"other" }
  e=endre(s,3); pat=substr(s,3,e-3); gsub(/\\\\/,"\\",pat)
  rep=""; for(j=e+1;j<=length(s);j++){c=substr(s,j,1); if(c=="\\"){rep=rep substr(s,j,2);j++;continue} if(c=="/")break; rep=rep c}
  t=pat; ng=gsub(/\\\(/,"",t)
  if(ng==0)return "no group" a
  if(pat ~ /\\[1-9]/)return "backreference" a
  last=0; ord=1; nr=0; split("",seen)
  while(match(rep,/\\[1-9]/)){j=substr(rep,RSTART+1,1)+0; if(j<=last)ord=0; last=j; nr++; rep=substr(rep,RSTART+2)}
  if(!ord)return "another order" a
  return (nr==ng?"in order":"in order, some dropped") a}
FNR==NR{cmd[FNR-1]=$0; next}
{c[$1]=$2; t[$1]=$3*125/3/1e9; T+=t[$1]; if($1>mx)mx=$1}
END{
  for(i=0;i<=mx;i++){ if(!(i in c))continue
    k=kind(cmd[i]); s=cmd[i+1]; sub(/^ +/,"",s); m=-1
    if(k!="address"&&k!="jump"&&k!="other"){
      if(substr(s,1,2)=="t "){ s2=cmd[i+2]; sub(/^ +/,"",s2)
        if(substr(s2,1,1)!=":"){m=c[i+1]-c[i+2]; if(m<0)m=0; if(m>c[i])m=c[i]} }
      if(m<0)k=k " (no t)" }
    R[k]++; C[k]+=c[i]; S[k]+=t[i]
    if(m>=0){M[k]+=m; x=t[i]-(c[i]-m)*fail/1e6; if(x<0)x=0; X[k]+=x}
    printf "%.4f %d %d %s #%d %s\n", t[i], c[i], m, k, i, substr(cmd[i],1,150) > "/dev/stderr" }
  printf "total %.2f s\n%-34s %6s %10s %10s %8s %6s %9s %6s\n", T, "", "rules", "runs", "matched", "time s", "share", "matched s", "share"
  for(k in S) printf "%012.4f\t%-34s %6d %10d %10d %8.2f %5.1f%% %9.2f %5.1f%%\n", S[k], k, R[k], C[k], M[k], S[k], 100*S[k]/T, X[k], 100*X[k]/T | "sort -rn | cut -f2-"
  close("sort -rn | cut -f2-") }' "$w/cmds" "$w/prof" 2> "$w/rows"
echo
sort -rn "$w/rows" | head -n "$n" | awk '{t=$1; c=$2; m=$3; $1=$2=$3=""; printf "%6.2f s %9d runs %9s matched %7.2f us %s\n", t, c, (m<0?"-":m), 1e6*t/c, substr($0,4)}'
