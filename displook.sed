# Sedno 2 dispatcher, fast layout: the look-up of a variable by the last two
# digits of its number, written out for a line of fast.parts
#   #@% TAG SIGN KIND           the tree of addresses to the leaf of the key
#   #@% TAG SIGN KIND leaves    the hundred leaves and the comparison
# (other lines pass).  The lines are parted by ^^ while they are made.
/^#@% /!b
s/$/0:0123456789;1:0123456789;2:0123456789;3:0123456789;4:0123456789;5:0123456789;6:0123456789;7:0123456789;8:0123456789;9:0123456789;/
/ leaves/b lv
s/^#@% \(..\) \(.\) \(.\)/\/~\1|\2\/{\1|\2\3/
:la
s/\([^]*\)\(.\)\([0-9]\):/\/~\1[0-9]*\3 ;\/{\1\2\3=/
t lb
:lb
s/\([^]*\)\(.\)\([0-9]\)=\([0-9]\)/\/~\1[0-9]*\4\3 ;\/b \2\4\3\1\2\3=/
t lb
s/\([^]*\)[0-9]=;/}\1/
t la
s/[^]*\(.\)$/b \1var}/
y//\n/
b
:lv
s/^#@% \(..\) \(.\) \(.\) leaves/\1\2\3/
:va
s/\([0-9]\):/\1=/
t vb
:vb
s/\(..\)\(.\)\(.\)\([0-9]\)=\([0-9]\)/:\3\5\4Hgs\/^[^]*\/\/s\/{\3 \2\\([0-9]*\5\4\\)|\/\\1|\/gb \3ver\1\2\3\4=/
t vb
s/\(\)[0-9]=;/\1/
t va
s/\(..\)\(.\)\(.\)$/:\3varHgs\/^[^]*\/\/:\3vers\/{[vxT] [^}]*}\/\/g\/^[^]*[^]*\\n\/b one:\3v1t \3v2:\3v2s\/^.*\\([0-9]*\\)|\\([^}]*\\)}.*\\n\\([^~]*~\\)\1|\2\\1 ;\/\\3=\\2;\/t lkrs\/.*\/REJECT: unknown variable or named value\/b end/
y//\n/
