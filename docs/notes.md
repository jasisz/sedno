# Sedno

A Lean 4 type-checking kernel written in sed. *Sedno* is Polish for "the
heart of the matter".

Someone on X claimed that "a string rewriter can't tell `0 + n = n` from
`n + 0 = n`". A type checker for Lean is a rewriter: it applies β, δ, ζ and ι
rules mechanically and compares the results. Sedno shows this. All of the
checking is one list of `s///` rules in `kernel.sed`, applied to one line of
text until the line stops changing. Given Lean's definition of `Nat.add`,
recursion on the second argument, those rules accept `n + 0 = n` by `rfl` and
reject `0 + n = n` by `rfl`:

```
PASS  add_zero               accept
PASS  zero_add_rfl           reject
PASS  zero_add               accept      (the same statement, by induction)
```

The rejection says why:

```
REJECT zero_add_rfl: x3 and (app (app (app (app (const Nat.rec 1) (lam Nat Nat)) Nat.zero) (lam Nat (lam Nat (app Nat.succ #0)))) x3) are not definitionally equal
```

`n + 0` unfolds to `Nat.rec … n` applied to `Nat.zero`, and the ι rule fires.
`0 + n` unfolds to `Nat.rec … n` applied to the variable `n`. No rule applies
to that term, so it stays stuck and is not `n`. The rewriter tells the two
statements apart because it has the same rules as Lean.

From there Sedno grew into a full kernel: universe polymorphism, inductive
types checked and their recursors derived, mutual inductives, definitional
η, proof irrelevance, projections, structure η, unit-like types, K-like
reduction, Nat literals with arithmetic, String literals, quotients. It also
reads real Lean exports: `convert.sed` turns lean4export ndjson into Sedno
declarations.

## Sedno 2 (branch `main`): a Lean export on its own term graph

Sedno 1 (branch `v1`, described below) spells every term out as a tree.
That cannot reach a real library: all of Init is 7.7e8 tree nodes, but only
6e6 nodes in the export, which is a graph with shared subterms. Sedno 2 runs
the same kernel rules on that graph. What is independent of how terms are
written (universe levels, strings, Nat arithmetic, the inductive checks, the
messages) is the same code; the 240 cases of `./test.sh` pass unchanged.

What changed:

- **Tokens.** A term may hold `$:17 ` (node 17 of the export, closed) or
  `[:17=@0000003=#i ` (node 17 with values for the bound variables it uses:
  a closure). `ex` opens a token one level; its children are tokens again.
  A value that is not one token is named (`-0000007`, kept as
  `{v -0000007|TERM}`), so closures hold only atoms.
- **The export's nodes are sed rules** (sed writes sed). `raw.sed` turns each
  ndjson record into one line and keeps nothing between lines. The tables of
  names and levels become rules (`gentab.sed`, `trie.sed`) that
  `resolve.sed` applies. `lbr.sed` finds for each node how many enclosing
  binders' variables it uses, so a child is handed only those values.
  `gennodes.sed` and `trie.sed` write the nodes as pages of ten records
  inside nested blocks, one block per digit of the node's number: a lookup
  is a handful of failing addresses, with no table to search.
- **The environment is sed rules** too (`genenv.sed`, `declenv.sed`): asking
  for a constant (`en|Nat.add;`) is a rule that answers with its entries.
  In an export every declaration is known from the start, so the
  declarations can be checked in parallel; each entry carries its place in
  the export (`{o N}`) and a use before the declaration is rejected.
- **Names are forgotten when their binder closes** (`gc`), and names are
  fixed-width decimal numbers: the work line stays short.
- **Skip guards** (written into `kernel.sed`, plain sed):
  a line jumps over runs of rules that act on other kinds of frame.

```
./sedno-export build FILE.ndjson DIR     convert (all sed)
./sedno-export pre DIR                   the inductive types, in order
./sedno-export check DIR 6               everything else, on 6 processes
./test-export.sh                         2 good exports accepted, 5 spoiled ones rejected
```

Everything that decides is a sed rule. The shell starts sed, joins files
and hands lines out (`split`, sed); it decides nothing. The
scripts are POSIX sed and give the same output on BSD `/usr/bin/sed` and
GNU sed; `SED=` chooses the engine. The only option outside POSIX is `-u`
(both have it), so that a verdict reaches its file when it is reached.

### Measured on Init.Prelude (1,824 declarations, 54,799 nodes; M2, 6 processes)

GNU sed 4.10, 20 s limit per declaration:

| step | time | result |
|---|---|---|
| `build` (ndjson to rules; 1 process) | 76 s | 54,799 nodes, 7,373 names |
| `pre` (inductive types; 1 process) | 34 s | 118 of 126 accepted |
| `check` (the rest; 6 processes) | 444 s | 1,596 accepted, 182 rejected, 41 no verdict, of 1,819 |

All 8 + 182 rejections are `Lean.Syntax` and what uses it (nested inductive
type, not supported yet). The 41 without a verdict are mostly `match_1`,
`noConfusion` and `Nat.mod_lt`-like proofs: equality is still decided by
reducing both sides all the way, where Lean unfolds the taller definition
first; some of these run away. No declaration was rejected for a wrong
reason, and none of the three spoiled exports is accepted.

One declaration alone, `Pow.noConfusion` (716 kernel operations in the
reference count, 30,400 rewriting steps, mean line 7.7 KB):

| | BSD sed | GNU sed |
|---|---|---|
| before skip guards | 34.3 s | 7.6 s |
| with skip guards | 17.1 s | 4.6 s |

That is 6.4 ms per kernel operation on GNU sed, 24 ms on BSD sed.

Since then (each step measured; times of one declaration, load included):

| step | `Pow.noConfusion` (716 ops) GNU / BSD | `Lean.ParserDescr.ctorElim` (4,480 ops) GNU / BSD | Prelude `check`, 6 GNU processes |
|---|---|---|---|
| lazy unfolding by height | 3.02 s / - | | 226 s, 7 no verdict |
| one rule list per frame kind (`kernel.run.sed`) | 1.82 s / 3.87 s | | |
| short line, names in the hold space, two-level stack (`kernel.fast.sed`) | 1.13 s / 3.64 s | 16.7 s / 30.2 s | 140 s, 4 no verdict |
| environment as a trie by name | 0.82 s / 3.40 s | 7.9 s / 27.5 s | 96 s, 2 no verdict |
| whole-term split and instantiate; iota rule asked for alone | 0.78 s / 3.25 s | 4.3 s / 15.6 s | 78 s, all decided |
| answers per name; iota rules without binder types | 0.76 s / 3.22 s | 2.4 s / 9.3 s | 70 s |
| the commonest walks as one rule | 0.72 s / 3.00 s | 2.25 s / 8.5 s | 67 s |

Now 1.0 ms (GNU) and 4.2 ms (BSD) per kernel operation on the first, 0.50 ms
and 1.9 ms on the second; Init.Prelude: 1,637 accepted, 182 rejected (nested
`Lean.Syntax`), none without a verdict.  `dev/prof.sh` shows where the time
of a declaration goes (it replays recorded steps of each frame kind alone).

From the ndjson file to the last verdict on 4 GNU processes (the way the
Lean Kernel Arena runs `init-prelude`, limit 40 s): 203 s at first, about
100 s then (68 s now, see below).

| stage | first | now | what changed |
|---|---|---|---|
| `build`, 1 process | 76 s | 16 s (BSD: 54 -> 25 s) | the loose ranges of a run's nodes sit in a positional table, reached by cuts on the last three digits of the number |
| `pre`, serial | 54 s | 22 s | the trie of the definitions is made once; an accepted type appends its rules; the kernel is read as four files |
| `check`, 4 processes | 73 s | 58-63 s | names without a slow path, chained exposure, iota by a compiled body, shares handed out by `xargs` (later: a line at a time, see below) |

`Lean.ParserDescr.ctorElim` now takes 1.63 s on GNU sed (0.34 ms per kernel
operation, 7.7 passes through the dispatcher per operation, about 45 us a
pass) and 5.7 s on BSD sed; `Pow.noConfusion` 0.62 s and 2.57 s.

Delta as one rule per definition (`gendelta.sed`, `genenv.sed`): the value
is walked down its leading lambdas and down the head of its body, and the
definition gets a rule that turns the frame that asked, `N` applied to
single-token arguments, into the body with each argument in the place of
its variable (the levels as groups too).  In the fast layout closures among
the arguments are named first, in the same pass.  `ctorElim`: 7.7 -> 6.1
passes per operation, 2.15 -> 1.63 s (GNU), 5.8 -> 4.8 s (BSD), measured side
by side on a loaded machine; `check` of Init.Prelude on 4 GNU processes 58-61
-> 54 s; the verdicts are the same, line for line.  A Python checker (a
development tool, since removed) recomputed every such rule from the nodes on its own and
compared: it caught a rule generator that took `u` for a prefix of `u_1`.

With nested inductive types Init.Prelude is accepted whole: 127 of 127
blocks of inductive types in `pre`, 1,822 of 1,822 in `check`, nothing
rejected, nothing without a verdict.  From the ndjson file on 4 GNU
processes: `build` 16 s, `pre` 31 s, `check` 64 s (the 185 declarations
that were rejected before are checked now; machine under load).

`pre` in rounds: what is left of the inductive types goes through the kernel
in JOBS shares, one sed a share; a type that needs one not accepted yet is
rejected for now and comes back in the next round, until a round accepts
nothing (Init.Prelude: 12 rounds, 87 of 127 in the first).  The node pages
are loaded 4 x 12 times instead of 127 times: 31 -> 12-13 s on 4 GNU
processes, 44 -> 21 s on BSD sed; entries, rules and verdicts are the same
files, byte for byte.  A type used before its declaration is still rejected
by the place of its name (`tests/bad/type_after_its_use.ndjson`).  In
`build`, 9.8 of 16 s is the loose ranges (`lbr.sed`, 55 runs in a row, each
after the pages of those before): not parallel yet.

A node opened where its token stands (`dev/genxf.sh` writes the routine
`:xi` of the fast layout, `dev/genx.sh` the count rules of the other one;
`gennodes.sed` writes each record with the number of values each child
keeps as two decimal digits).  The token is marked, the page puts the
record behind it, and one substitution per child hands it its values: no
`ex|` frame, no return through the dispatcher.  A closure with more than 99
values is rejected there (Init.Prelude: 48 at most).  Then the names of
variables: four digits instead of seven (half of a working line is names);
a declaration that runs out of 9,999 names answers `too many variables` and
the worker runs it once more with seven (checked on all of Init.Prelude
with two digits: the same verdicts); since then the names grow longer in place, see below).  Then the results that only hand a
term on (`=V;nd;l1|`, `=V;nd;l2|`, `ui`, `pu`) in one step.

| step | `ctorElim` passes/op, GNU, BSD | `Pow.noConfusion` passes/op, GNU, BSD | Prelude `check`, 4 GNU processes |
|---|---|---|---|
| before | 6.1, 1.39 s, 4.62 s | 16.0, 0.66 s, 2.69 s | 62-63 s |
| a node opened in place | 4.6, 1.13 s, 4.27 s | 13.4, 0.52 s, 2.69 s | 50 s |
| names of four digits | | | 44 s |
| results handed on in one step | 4.1, 1.01 s, 3.25 s | 10.8, 0.44 s, 1.62 s | 42 s |

From the ndjson file to the last verdict on 4 GNU processes: `build` 13-15
s, `pre` 12 s, `check` 42 s, about 68 s (the Arena's limit is 40 s).  The
verdicts are the same line for line at every step.  All of Init.Prelude on
BSD sed (4 processes): `build` 25 s, `pre` 21 s, `check` 172 s, the same
verdicts as GNU sed; two declarations (`Trans.noConfusion`,
`Lean.ParserDescr.brecOn.eq`) need more than the 30 s a line gets there
(73 s for the two), and are accepted when given the time.

What a step costs (measured on GNU sed 4.9, glibc regex, by rules run in a
loop on lines of 300 to 3,000 bytes):

- a substitution with groups that matches: about 50 ns per byte of the
  span it matches; without groups about 5 ns per byte;
- a rule or an address that does not match: next to nothing in GNU sed
  (it looks for the rule's literal first), about 66 us of dispatch per pass
  in BSD sed;
- a compiled regex: about 9 KB (GNU) and 2.2 KB (BSD) of memory; the pages
  of Init.Prelude's 54,799 nodes are 57 MB in GNU sed.

So the time is not the number of passes (a pass through the dispatcher is
about 5 us of a 50-110 us step): it is the bytes that substitutions with
groups carry.  Cutting passes from 13.4 to 10.8 per operation moved the
time by 1-4 %.  The heavy declarations are the ones with long lines:
`Trans.noConfusion` (6 s, 19 passes per operation, 2.3 ms per operation)
has closures of about 40 values, a line of 2,600 bytes on average and
30 KB in the hold space, and every node opened copies the values to each
child.

`build`: the stages that do not wait for each other run side by side
(15 -> 13 s).  The loose ranges stay 55 runs in a row (7.6 s is the runs
themselves, 2.2 s the pages each run adds for the next): a run in rounds
(a node waits for the nodes of earlier runs it refers to) would need 4 to
6 rounds, and each round loads pages again, so it was not built.

A memo of types (fast layout, `dev/genm.sh`).  Beyond Init.Prelude some
declarations ask for the type of the same token hundreds of times:
`Lean.Omega.Constraint.scale_sat` makes 83,780 `ty` requests for 7,759
different terms, 105,076 `wh` requests for 18,945, 41,271 `eq` requests for
8,642.  `ty|TOKEN ;` for one node token now looks for `{T TOKEN |TYPE}` in
the hold space: the entries whose node number ends in the same two digits
are marked by one `s///g`, then the whole token is compared.  A miss opens
the node as before and leaves `tM|COUNTER|TOKEN ;` behind the request; the
result is kept when it meets `tM`, unless nothing was named meanwhile.  An
entry stands at the end of the hold space, so a gc that cuts a name it
mentions cuts the entry too; names are never given twice.  A look-up by one
backreference over the whole hold space (30 KB) costs 6 ms in GNU sed, which
is why the candidates are marked first.

| | `Trans.noConfusion` | `scale_sat` |
|---|---|---|
| no memo | 6.1 s | 56 s (and a second run: 9,999 names are not enough) |
| memo from the first name | 9.1 s (24 hits, 1,607 misses; hold space 30 -> 74 KB) | 17.8 s (787 hits, 7,133 misses) |
| memo after 100 names | 9.1 s | 17.6 s |
| memo after 1000 names (built) | 6.2 s | 18.1 s |
| memo after 10,000 names | 6.1 s | no gain in the first run |

The condition (1000 names) is a threshold, and the table is its measure: a
small declaration pays for a longer hold space and gets no hits.  A memo of
`wh` in an earlier form of the look-up: for all tokens it lost (`scale_sat`
20.4 s, `Trans.noConfusion` 11.6 s); for closed tokens only, together with
the memo of types, it gave the best `scale_sat` measured (15.5 s) and is
the next thing to build.  `wh` under `nd` cannot use one as it is: there
`wh` stops
earlier.  Init.Prelude gives the same verdicts with the memo from the first
name on (`MEMO=all`), and `test-export.sh` runs every export both ways.

The 1000 names are a fixed threshold, and the owner's rule is that a
threshold must regulate itself and hold at a quarter and at four times its
value.  This one is known only at a tenth and at ten times (the table), and
fails at both ends.  Two signals measured in its place, neither built:

- credit earned by hits (an entry written takes one unit, an entry found
  gives 4, 16 or 64 back; start 2, 8 or 32): the memo never starts.
  `scale_sat` runs out of credit before its first hits come (42 s and out
  of names, as with no memo; 54 s with start 32), and every declaration
  pays for the look-ups (`ctorElim` +13 %, `Pow.noConfusion` +8 %,
  `Trans.noConfusion` +7 %).
- a request for a node asked for within the last L requests: at L = 8 it is
  3.7 % of the `ty` requests of `Trans.noConfusion` and 13.9 % of
  `scale_sat`'s; at L = 32, 10.5 % and 42.3 %; at L = 2, 0 % and 5.4 %.
  The two differ by a factor of four, which is not enough room for a
  threshold that must hold at four times its value; L = 2 separates them
  (none against some) and is the candidate to try next.

The memo turns itself on (built; the 1000 names are gone).  While it is
off, the last request for the type of a node waits in the line's head as
`{m TOKEN }`; the same request twice in a row writes `{M}` there, and from
then on the declaration uses the memo.  Measured on nine declarations (`ty`
requests for node tokens in the first run, kernel without a memo):

| declaration | requests | repeated | twice in a row (L = 1) | within 2 | within 8 |
|---|---|---|---|---|---|
| `Pow.noConfusion` | 374 | 23 % | none | 0.5 % | 8.0 % |
| `Lean.ParserDescr.ctorElim` | 640 | 25 % | none | 0.6 % | 1.6 % |
| `Trans.noConfusion` | 1,791 | 19 % | none | none | 3.5 % |
| `Lean.ParserDescr.brecOn.eq` | 411 | 34 % | none | 1.0 % | 5.6 % |
| `Lean.Omega.Constraint.scale_sat` | 35,017 | 91 % | 5.2 %, first at request 38 | 5.7 % | 13.9 % |
| `Std.Iter.toArray_eq_match_step` | 11,586 | 70 % | 0.9 %, at 59 | 0.9 % | 14.5 % |
| `Array.foldlM_toList.aux._unary` | 17,873 | 67 % | 4.0 %, at 82 | 6.3 % | 16.4 % |
| `..instLawfulHasSizeNat._proof_2` | 25,662 | 97 % | 4.7 %, at 30 | 4.7 % | 16.7 % |
| `..instFinitenessRelation._proof_1` | 16,865 | 63 % | 1.9 %, at 496 | 8.1 % | 13.2 % |

The window of two requests, the candidate above, does not hold beyond the
pair it was measured on: three of the four declarations that gain nothing
ask again within two.  Twice in a row separates all nine.  It is the
smallest window there is, so there is nothing below it to check, and it
does not hold at four times: with a window of 2 or 4 the light
declarations turn the memo on too and pay what `MEMO=all` costs.  (By the
node's number alone, without its values, the four light ones repeat once
each: the whole token is compared.)  What it costs and gives, in
instructions (GNU sed, one declaration, kernel load included):

| | no memo | turns itself on | memo from the start |
|---|---|---|---|
| `Pow.noConfusion` | 6.02 G | 6.30 G (+4.7 %) | 6.87 G (+14 %) |
| `ctorElim` | 14.43 G | 14.72 G (+2.0 %) | 16.49 G (+14 %) |
| `brecOn.eq` | 85.5 G | 86.9 G (+1.7 %) | 88.8 G (+3.8 %) |
| `Trans.noConfusion` | 91.6 G, 7.1 s | 95.3 G (+4.0 %), 7.2 s | 137.3 G (+50 %), 9.4 s |
| `scale_sat` | out of names after 41 s | 219.7 G, 22.1 s | 219.7 G, 19.2 s |
| `toArray_eq_match_step` | | 2,128 G, 171 s (1000 names: 2,404 G, 162 s) | |

The 2 to 5 % of a light declaration is the remembered request: the token
(187 bytes at the median in `Trans.noConfusion`) stands in the line's head
between two requests.  The three other heavy ones still run out of 9,999
names in their first run (33, 81 and 101 s) as they did before.  The
look-up itself changed too: an address on the hold space first tells
whether any entry ends in the node's two digits (nothing is copied when
none does); then the candidates are marked without groups, all else is cut
away, and the token is compared by a backreference on that short text, not
over the whole hold space (`Pow.noConfusion`: 7 hits where the old look-up
found 1).  `MEMO=all` and `MEMO=none` are for tests and measurements.

Where a line's bytes are (every pass through the dispatcher, no memo):
`Trans.noConfusion` 2,773 bytes a line, 80 % of them the value lists of
closures (16.8 closures a line, 22 values each); `ctorElim` 736 bytes, 54 %
(12.5 closures, 5 values); `Pow.noConfusion` 921 bytes, 64 % (13.3
closures, 7.5 values).  That is the room the shared environment has.

- `kernel.run.sed` and `kernel.fast.sed` are generated from `kernel.sed` by
  `./dispatch`: sed scripts, the shell file is glue with `sort`.  Step 1
  (`disp1.sed`) cuts the rules after `:top` into items; step 2 reads the key
  of each item off its pattern (the kind of line and the two tag characters
  it can act on; what it does not understand makes the key wider, never
  narrower); step 3 lists the classes; step 4 writes a sed script that deals
  the items to the classes; step 5 lays the lists out under their labels;
  step 6 builds the tree of addresses at `:top`; step 7 writes the labels.
  For the fast layout the items are edited first: `fast.parts` holds the
  blocks that differ there (the stack window, the look-ups in the hold
  space, the environment request), `dispparts.sed` turns them into rules,
  `displook.sed` writes the look-up trees by the last two digits, and
  `dispfastb.sed` moves every other rule from the front of the line to
  behind its first `~`.  Both outputs are byte for byte what the Python
  generator made (now removed), on GNU and on BSD sed, in about a second.
  No Python and no awk is on the path from an export to a verdict, and the
  repository holds none of either outside `dev/` (awk there, for traces).
- The environment (`genenv.sed`, `envkey.sed`, `trie.sed`, `envaddr.sed`):
  `en|N;` walks a few character classes of the name and answers with N's own
  records; `en|R|C;` answers with the one iota rule of recursor R for
  constructor C, its leading lambdas without binder types.
- Split and instantiate work on the whole term: innermost nodes are folded
  into single tokens by `s///g` and unfolded by `y`.

At the first measurement a sample
of GNU sed shows over half of the time in `dfaexec`: every rule that fails
still scans the line to its end, so the cost of a step is (rules tried) x
(line length).  Script load: 0.12 s and 135 MB (GNU), 0.15 s and 34 MB
(BSD); with one regex per node instead of pages it was 1.1 GB and 455 MB.
The test suites (266 cases; 15 exports, each run three times) pass on both seds.
A malformed export (a node that refers to a later node, `order.sed`; a name
declared twice, `dup.sed`) is rejected as a whole.

### Closures hold only the variables a node uses

A closure `[:N=v1=v2..` used to carry the value of every variable in scope,
and opening a node copied the whole list to each child.  Now `lbr.sed` marks
for each node which of the enclosing variables it uses (a mask, innermost
first), and a child takes only its own: the first K values by one rule for
the count (`dev/genx.sh`, `dev/genxf.sh`: one rule for each count 00..99),
then the others each by its place in the node's list.  The body of a binder
that does not use its variable gets no value for it.  A closed node carries
nothing.  A node with a hundred or more values goes through a general loop
in the run layout; the fast layout rejects it.

All of Init.Prelude in one GNU process (M2, the same machine and export):

| | instructions | time | peak memory |
|---|---|---|---|
| every variable in scope | 4,202 G | | |
| used variables only | 1,299 G | 133 s | 703 MB |

`Trans.noConfusion` 35.2 G, `Pow.noConfusion` 4.72 G.  The verdicts are the
same (1,822 accepted).  The masks of `lbr.sed` were compared with an
independent reference on the whole export; the general loop was run by
lowering its threshold from 100 to 2 in a copy (the same `pre` verdicts).

End to end with 4 GNU processes, load average 11 to 13: `build` 16 s, `pre`
14 s, `check` 44 s, 74 s together.  The Arena's limit for init-prelude is
40 s.

### The stack in the hold space is skipped, not matched

In the fast layout the frames beyond the window and the named values lie in
the hold space.  Measured on a hold space of 470 KB (GNU sed): a byte that
a regex only searches past costs about 5 instructions, a byte inside a
match (`.*`) about 180, and a failed attempt to match about 450 for each
byte it read.  The look-up of a value and the move of the window both
matched the whole stack.  Now:

- the look-up copies the hold space (`g`), sets a newline behind the stack
  and drops the stack with `D` (the first line goes without a regex; the
  script starts again and a line with a newline goes on at `dres`); the
  value is written into the line that asked, which stands behind it;
- frames that leave the window go in front of the stack by `H`, `G`, `h`
  and `D`: the stack is copied, never matched.

Pulling frames back into the window and the return of a result from the
environment, the scanner and the arithmetic (`rst`) still match the stack.
A return that wrote the result in behind the stack was slower on
Init.Prelude (it matches the rest of the line, which is longer there than
the stack) and was not kept.

| one declaration, one GNU process | before | after |
|---|---|---|
| `perf/church-numerals` (a stack of 870 KB; limit 40 s) | 1,725 G, 104 s | 662 G, 38.5 s |
| `Trans.noConfusion` of Init.Prelude | 35.18 G | 34.27 G |
| all of Init.Prelude, one process for all tasks | 3,425 G | 3,320 G |

All of Init.Prelude through `check` with one worker: 123.3 s before, 124.8 s
after (load average 5), the same 1,822 verdicts.  The small tests of the
Arena: the same table as above on GNU and on BSD sed, no wrong verdict.

### Names grow longer in place

A name is the counter's number, four digits in the fast layout.  A
declaration that needed more than 9,999 answered `too many variables` and
the worker ran it again from the start with seven digits: the first run was
lost (`perf/unfold-before-literal`: 2,030 G and 150 s before three
declarations ran out).  Widening the counter where it stands is not enough:
the scanner tells that a named value is newer than a variable by the first
digit in which they differ, which is right only for equal lengths (with
plain widening `eq_of_heq` of `tests/export2/fin_eq_of_val_eq.ndjson` never
ends).

Now the counter widens so that no name is the beginning of another and a
later name is later in the order of the digits: when the first digit behind
the leading 9s turns from 8 to 9, three zeros are added.  0001 to 8999, then
9000000 to 9899999, then 9900000000 and so on (with two digits to start:
01 to 89, 90000 to 98999).  The scanner's comparison holds as it is, the
look-ups compare whole names between delimiters, and nothing is run twice;
`too many variables` cannot be reached any more.

All of Init.Prelude in one GNU process: 1,409.4 G before, 1,409.0 G after,
the same 1,822 verdicts (no declaration there reaches 9,000 names).  Tests:
273 + 90 on GNU and BSD sed; the Arena's small tests as in the table below
on both.

### A newline stands between the stack and the names

What an operation on a large hold space costs in GNU sed (C locale, a hold
space of 870 KB, measured in a loop): `x`, `g`, `G`, `H`, `D` and a
substitution that matches at the very start cost next to nothing; any other
regex costs 4 to 11 instructions for every byte of the buffer even when it
fails at once, 45 for a byte inside its match, and about 700 for a byte
inside the match of a rule with groups.  Only a prefix can be dropped for
nothing (`D`, or a match at the start); dropping an end is always one scan.

The hold space is now `STACK newline ^B NAMES`, the newline is always
there.  A look-up is `H`, `g`, `D`: the stack goes without a regex and
without `y`.  The line that `H` appended is cut off again at `newline {U `
(every line starts so); rules that looked for "the first newline" look for
it behind `^B`.  Frames that leave the window take two `D` (the stack,
then the names).

| one GNU process | before | after |
|---|---|---|
| `perf/church-numerals` (limit 40 s) | 662.0 G, 38.5 s | 436.5 G, 28 s |
| all of Init.Prelude | 1,409.0 G | 1,400.0 G |

The same 1,822 verdicts.  What is left on a deep stack is one scan of the
hold space for each look-up (the cut), each move of the window and each
return of a subroutine: with two buffers there is no way to take the line
back out of `STACK NAMES LINE` and keep `STACK NAMES` without one.

### The environment answers where the request stands

A request `en|NAME;` used to put the whole line aside (`H`), cut the line
down to the request, walk the trie, and bring the answer back through `G`
and two regexes over the hold space: the cost of every request grew with
the stack and the names, and a request is every fifth pass through the
dispatcher (16 to 20 % of the passes in the Arena's perf tests).  The line
in the fast layout is short as it is (the window), and its head holds no
`;`, so the trie's addresses (`^[^;]*..;`, the end of the name) and its
rules (`s/~en|NAME;/~F..;/`) work on the whole line: the answer is written
in place, nothing goes to the hold space.  Where the old block kept the
next frame away from the one-rule delta (`wh|..;nd;`), a mark behind the
request does it now; naming the closures among a definition's arguments
puts the request back from the answer's own name.

| one GNU process | before | after |
|---|---|---|
| all of Init.Prelude | 1,400.0 G | 1,253.8 G |
| `perf/church-numerals` (78 requests) | 436.5 G | 436.4 G |

The same 1,822 verdicts.  Passes in 20 s on the heavy declaration of four
perf tests, before the two steps and after: `discarded-argument-match`
560 k and 834 k, `fueled-chain` 421 k and 503 k, `gf3-matrix-product` 401 k
and 529 k, `repeated-subproblem` 484 k and 594 k.

### Structure eta on the major premise of a recursor

The Arena's `init-prelude` (1,838 declarations) had six false rejections:
`UInt8.decEq._proof_1` and the same proof for `UInt16`, `UInt32`, `UInt64`,
`USize` and `BitVec` (`function expected, its type is (A .. UInt8.rec ..)`).
The recursor of a structure met a major premise that is no constructor and
stayed stuck.  Lean's kernel goes on there (`to_cnstr_when_structure`): for
a structure-like type I (one constructor C, no indices, not recursive), a
major premise M in whnf that is not a constructor, whose type in whnf is I
applied to the parameters and is not a proposition, is taken as
`C params M.1 .. M.n`, and the rule of C fires.

Here: a structure-like type whose sort is not written `0` declares
`{E I.rec|I|C|NF}` among its recursor's records.  When the recursor finds
no rule for the major premise, it asks for the premise's type (`kp`, `kq`),
for that type's sort (`kr`, `kx`) and whether the sort's level is zero
whatever its parameters are (`az`, `ko`); if not, it builds the constructor
on the type's levels and parameters with one projection for each field
(`ky`), asks for the rule of C alone and applies it (`kz`).  Any other
answer leaves the term stuck, as before.

What "a proposition" means was read off Lean 4.36 itself (declarations
handed to its kernel with levels as written, past the elaborator): `PW.{u}
: Sort u` with one field that is a proof is not expanded at `0`, `imax 1 0`,
`max 0 0` and `imax u 0`, and is expanded at `1`, `u`, `max u 0` and
`imax 0 u`.  So the level is normalized, and a sort that may be zero is
expanded.  `tests/defeq.sk` has these eight, a structure in Prop with large
elimination and a type with an index (both stay stuck).

This found a wrong acceptance.  The recursor of a type with one constructor
and no fields went through the K-like path whatever the sort was, so
`PUnit.rec` at `PUnit.{0}` reduced on a variable; Lean rejects that
(`tests/bad/unit_rec_at_sort_zero.ndjson`; 2.0.1 accepts it).  Such a type
goes through the rule above now, with the same test of the sort.  No test
of the Arena has this shape.

Tests: `tests/export2/uint8_deceq_proof.ndjson` (the proof for `UInt8` with
all it needs, 100 declarations cut out of the Arena's export, `BitVec`'s
among them), `tests/export2/struct_rec_eta.ndjson`,
`tests/bad/struct_eta_on_proof.ndjson` (`And.rec` on a variable).

| all of the Arena's `init-prelude`, one GNU process | before | after |
|---|---|---|
| accepted | 1,832 of 1,838 | 1,838 |
| instructions | 1,271.0 G | 1,273.8 G |
| the six alone (load taken off) | 5.95 G, rejected | 8.36 G, accepted |
| the other 1,832 | 1,265.0 G | 1,265.4 G |
| time, peak memory | 110 s, 872 MB | 117 s, 872 MB (load average 5 to 6) |

From the ndjson file with 4 GNU processes: 127 blocks of inductive types and
1,838 declarations accepted, `check` 33 to 39 s (36 s before, with the six
rejected).  Tests: 291 + 105 on GNU and BSD sed.

### Equality: one pass over the arguments, proofs first, failures kept

`bugs/str-lit-utf8-bad` of the Arena (a false statement: the literal "é"
against `String.ofList` of the characters 195 and 169, its bytes) ran
without end, and so did `perf/refute-cheap-last` and
`perf/irrelevance-before-evaluation`.  The literal is read rightly; what
ran was the refutation.  Five things; the first, third, fourth and fifth
are what Lean's kernel does, the second is an order of our own:

- Two stuck applications were compared as function against function and
  argument against argument, and the function parts went through `eq`
  again, each with its own attempt at eta and the rest (`!K|xs`): an
  application of n arguments tried all of that n times.  Now the spines are
  walked once (`eS`); eta, unit-like types and proof irrelevance are tried
  for the whole applications only.
- On the way each pair of arguments is looked at (`eQ`): both reduced
  without unfolding; a pair whose heads are two different constants or
  literals (`Bool.false` and `Bool.true`, `List.nil` and `List.cons`) is
  compared at once, any other waits until the spine is done.  Only the
  order changes: every pair is still compared in full unless an earlier one
  fails.
- Structure eta is not tried between two applications of the same
  constructor: the projections of the one are its arguments, which were
  just compared with the other's.
- Proof irrelevance before unfolding: the first time a side has a
  definition at its head, its type is asked for; if that is a proposition,
  the two are equal exactly when the other has the same type, and nothing
  is unfolded (`lp`, `lm`, `ln`, `lo`).
- When the arguments of one definition on both sides are not equal and the
  two unfolded are not equal either, the pair is remembered in the line's
  head (`{n S|T}`, fast layout), and the same pair fails at once the next
  time (`lF`, `lG`).  Pairs with named values and variables are kept too
  (a name stands for one text while it lives and is never given twice);
  every gc drops the ones with named values.  See "Failed pairs with named
  values are kept" below.

Unfolding the head before comparing the arguments (never the arguments
first) was measured and is not built: `perf/discarded-argument` and
`-match` pass in 2 s with it, and Init.Prelude does not end (275 of 1,838
declarations in 900 s).

| all of the Arena's `init-prelude`, one GNU process | instructions | time |
|---|---|---|
| before | 1,273.8 G | 116 s |
| proof irrelevance before unfolding alone | 1,326.5 G | 116 s |
| all of the above | 1,211.8 G | 104 s |

| test of the Arena (4 GNU processes, limit 40 s) | before | after |
|---|---|---|
| `perf/irrelevance-before-evaluation` | no verdict | accepted, 1 s |
| `perf/refute-cheap-last` (bad) | no verdict | rejected, 1 s |
| `bugs/str-lit-utf8-bad` | no verdict in 300 s | no verdict in 900 s |
| `perf/discarded-argument`, `-match`, `repeated-subproblem` | no verdict | no verdict |

`str-lit-utf8-bad` is still open.  After the lists are found different both
`String.ofList` are unfolded and the bytes of both sides computed, and on
the way `Char.val c`, `UInt32.toNat ..` and the like are compared again and
again with `c` under a new name each time: the memory of failures does not
see them.  It needs names that are given once for one value, or a memory
of equalities that looks through names.

### The binders of a recursor are bound in one walk

`pre` took 13 to 16 s for the 127 inductive types of Init.Prelude on 4
processes, and two rounds of its twelve were one type each:
`Lean.ParserDescr` (3.3 s) and `Lean.Syntax` (2.7 s), alone in a process
while three stood idle.  A pass of the run layout was timed by replaying
it (the line of every pass written out, then each kind of frame run for one
pass): 74 % of `Lean.ParserDescr` was `mk`, which binds free variables
around a term.  It bound one variable a walk: for each of the 15 to 18
variables of a rule of the recursor the scanner went over the whole body
(10 to 20 KB), and the variable's type was found by a pattern with a
back-reference across the whole line (3.7 ms each, 274 times).

Now `mk` writes the binders first, each with the type its variable was
declared with, around the body as it stands, `(K T1 (K T2 .. BODY`, and the
scanner walks the result once (mode `am`): the variable that stands i-th in
the list, met under d binders, becomes `#(d-i)`.  The types are looked up on
a copy of the local context from which every entry but the variables' is
deleted, beside the line.  The scanner's step takes the token to the front
of the line, so the back-reference compares within the head.  The old
rules stay for what the walk does not cover: a body or a type with a
closure or a named value, a variable listed twice or without a type, and a
type that mentions its own variable or a later one (under a binder of the
type itself the walk would bind it; found by a review, with the case
`mk|P|@1 |!0 ;` where `@1 : (P !0 @1`).  On every case tried, old and
new give the same term; the entries of the 127 types of Init.Prelude are
the same byte for byte.

| `pre`, Init.Prelude, 4 GNU processes | before | after |
|---|---|---|
| wall (load 2 to 3) | 13.2 s | 10.0 s |
| wall (load 5) | 15.9 s | 10.1 s |
| round of `Lean.ParserDescr` | 3.7 s | 1.8 s |
| round of `Lean.Syntax` | 2.9 s | 2.5 s |

What is left of `Lean.ParserDescr` is the walk itself (28 walks of 20 ms: a
step of the scanner costs by the length of what is done) and of
`Lean.Syntax` the rules that write a nested type's auxiliary types back
(`v0`, `v6`, `vk`: patterns with a back-reference across a line of 21 KB,
30 ms an application, and 1.9 GB for a moment in one process).

### The masks: a run is given the pages it refers to

`build` gave each run of 1000 nodes the pages of all the nodes before it.
Now the numbers a run refers to are read off it (`lbrrefs.sed`, the runs
four at a time), sorted, and joined with the records of the runs before:
the run gets those pages and no others, and `lbr.sed` is read as three
files instead of being written anew for each run.  The files `build` makes
are the same byte for byte on GNU and BSD sed.  Init.Prelude: 18.9 -> 12.9 s
(GNU, load 5).  The runs themselves still go one after another: a
node's mask needs the masks of the nodes it refers to, and those chains go
through up to 5 runs, so runs side by side would be done over 5 times.

With both, Init.Prelude through `bin/arena-run` on 4 GNU processes
(1,965 declarations accepted): 78 s -> 57 s at load 5 (build 12.9, pre
10.1, check 33.8).

### Where a check's time goes, by command

`dev/rules.sh` runs a check in a GNU sed that counts and times every
command (`dev/sedprof.patch`, a development tool) and splits the
substitutions by how their groups come out.  All 1,838 declarations of the
Arena's `init-prelude` in one process, 96 to 100 s, 5.0 M steps:

| where | share of the time |
|---|---|
| the two tests of the stack window at `:top` | 10.6 % |
| the tests for `X`, `=`, `F` and the tree of addresses behind them | 12.2 % |
| the lists of rules (the rules, their addresses, the rules that fail) | 56.5 % |
| the pages of nodes and the routines behind them (a node opened in place, the look-ups in the hold space) | 20.4 % |

| command | runs | time | of it, runs that matched |
|---|---|---|---|
| an address alone (27 a step) | 101.9 M | 39.9 % | |
| `s`, a backreference in the pattern | 3.7 M | 14.7 % | 12.9 % |
| `s`, every group once and in order | 14.8 M | 14.8 % | 9.7 % (2.8 % more in routines) |
| `s`, the groups in another order or twice | 17.1 M | 15.5 % | 8.6 % (3.6 % more in routines) |
| `s`, no group | 11.9 M | 12.6 % | |
| `s`, in order with groups dropped | 3.4 M | 1.2 % | |
| jumps, labels, the rest | 130.8 M | 1.2 % | |

A rule whose groups come out in order only edits the text between them, and
could do so without groups.  Such rules are 551 of the 2,200 with a `t`
behind them, but they are 9.7 % of the time when they match (12.5 % with
the routines), not most of the 42 % that substitutions take: a rule of this
kind costs 3 us where it matches (the lines are short), and no rule is more
than 1.1 % of the time.  The tests that choose the rule are the larger
part, and of the steps that come back to `:top`, 22 % leave a frame whose
tag stands in the rule and do not change the number of frames, 21 % leave a
result without changing it, 17 % take frames away, 6 % add some; the other
28 % come from routines.  The return from a look-up in the hold space
(`rst`: 245,138 times, 24 us) is 6 % by itself.

### A rule goes straight to the list of the frame it leaves

Every rule of the fast layout ended in `t top`, and `:top` tested the stack
window twice (frames enough; not too many), then `X`, `=`, `F`, then went
down the tree of addresses to the list of the frame in front.  The other
layout has gone straight to that list since the lists were made (NEXT in
`disp2.sed`); the fast one did so only into a look-up or a walk, because of
the window.  Now `dispnext.sed` reads off each rule, as it stands in the
fast layout, the tag its replacement leaves in front and how many frames it
adds or takes away: the `;` of the replacement against the `;` of the
pattern, where the pattern can match a `;` nowhere else (no `.`, no set
that lets `;` in, no `;` inside a group or under a star, no `&`).  A rule
that keeps the number goes straight to the list (`t Kp7768`, `t topr`, or
`t topx` behind the window's tests when the tag is not in the rule); one
that adds frames goes by the test for too many (`:UKp7768`), one that takes
frames away by the test for frames enough (`:DKp7768`); a rule whose frames
cannot be read off goes to `:top` as before.  The five tags that were
jumped to whatever the rule did now pass the lower test when frames are
taken away or not known: fewer frames than a rule looks at is the one
thing that can change what the kernel does.

Two things the first version got wrong, both found by Init.Prelude (two
declarations without a verdict), neither by reading:

- a `t` jumps for any rule before it that fired and has no `t` of its own
  (`s/~t[iy]|-NAME ;/~ex|..;tx|..;/` stands so before the rule for a sort),
  so the label read off a rule is right only when the flag is known to be
  down before it.  `dispjump.sed` follows the flag down each list (down
  behind a label, a `t`, a `b`; an address with a `b` and a block that ends
  in a `b` leave it; anything else may raise it) and sends a rule with the
  flag in doubt to `:top`.
- a list must be entered with the flag down, for the same reason; three
  hand-written jumps in `fast.parts` came with it up (`b Kr7778` after a
  look-up, `b topr` after a node opened in place).  They clear it now
  (`t L` then `b L`).

`dev/window.sh` writes a kernel that tests both at the label of every list
(frames enough or the mark of an empty stack; the flag down): all of the
Arena's `init-prelude` passes it with no line caught.  The return from a
look-up in the hold space and the answer of the environment go to `topr`
and `topf` without the window's tests (they change no frame).

| all of the Arena's `init-prelude` | before | after |
|---|---|---|
| passes through `:top0` | 3.80 M | 0.83 M |
| one GNU process, instructions | 1,212.2 G | 1,127.5 G |
| one profiling process (`dev/rules.sh`) | 100.2 s | 90.1 s (the tests at `:top` and the tree: 22.9 -> 11.2 s) |
| `check`, 4 GNU processes (load 4 to 5) | 32.6 s | 30.6 s |
| `build`, `pre` | 12.6 s, 10.3 s | 12.7 s, 10.0 s |

The same 1,838 verdict lines, byte for byte.  Tests: 312 + 111 on GNU and
BSD sed; the Arena's small tests as before on both (191 right, one
declined, one without a verdict, none wrong).  `kernel.fast.sed` is the
same file from GNU and from BSD sed.

What still comes back to `:top` (0.83 M passes): the counter's routine
after a binder (134,000), the ends of `pu` and `ui` (150,000), `;nd;` taken
away (88,000), rules whose pattern has a set that could let a `;` in
(`[^|]*`, the records of an answer of the environment), and whatever a
split of the window leaves.

The runs of the masks cannot go side by side as they are: read off
`refs.*`, run k refers to nodes of run k-1 in 55 of 56 runs of
Init.Prelude (1 to 70 of them with a set of their own), so the runs by
level of dependency are 55 levels of one run.  All 56 runs of `lbr.sed`
together are 6.9 s in the profiling sed, and no command of it is more than
12 % (the nine cuts that reach an entry of the table by its last three
digits are 2.1 s together).

### The masks in four shares

The runs of the masks went one after another, 56 of them for Init.Prelude,
because a run needs the sets of the runs before it.  Now four processes
take a quarter of the runs each, and each does again what it needs from
before its quarter: the nodes that its own nodes refer to, the nodes those
refer to, and so on.  These are found from the references of all nodes
(`lbredges.sed`, one line a reference) by joining the nodes found last with
them, a round for each step down: 10 to 15 rounds and 1,319, 2,472 and
3,610 nodes for the second, third and fourth quarter of Init.Prelude, of
14,000 to 42,000 before them.  A round costs about a fifth of a run; a
share that is not done after four rounds for each run before it takes all
the nodes before it, so a chain of references as long as the export costs
twice what it did and no more.  (The first bound was one round for each
run: the share that begins at node 20,000 needs 23 rounds with 20 runs
before it, and fell back.)  Of an
earlier run a share is given the lines it needs and, for every other line,
the node's number alone (`E17`): the table of `lbr.sed` is reached by
place.  A run with nothing needed is left out, and what an earlier run
prints is used for the share's pages only.

Measured before building: pending references resolved in rounds (a run
whose reference is not known yet comes back) need 5 to 6 rounds, in which
the nodes are read 1.8 to 2.6 times, and the sets bottom-up by `sort` and
`join` alone need a round for each of the 111 levels of the graph.

| `build`, Init.Prelude, GNU sed | before | after |
|---|---|---|
| the masks | 7.8 s | 4.1 s (the shares end after 1.8, 2.7, 3.3 and 3.9 s) |
| `build` | 12.9 s | 9.0 s |
| `build`, BSD sed | 25 s | 13.1 s |

`nodes.lbr` and every other file of `build` are the same, byte for byte, on
GNU and on BSD sed.  A run of an earlier quarter costs a share 40 ms with
86 of its 1000 nodes needed; that, and the shares being equal, is why the
last share ended at twice the time of the first.  The shares are now 5, 4,
3 and 2 of every 14 runs (with a run before a share at a third of a run of
its own, equal shares end at 1.8 to 3.9 s and these at 2.6 to 3.0 s by the
count; measured, the gain is 0.2 s, because the search of the second share
is deeper where it begins now), and `gendelta.sed` writes into
`genenv.sed` through a pipe: `build` 9.0 -> 8.4 s.

Not built, measured: the pages of the nodes written in parts side by side
(`trie.sed` on the numbers of one length and first digit each).  The two
page files already take four processes for 1.7 s (`gennodes.sed` and
`genwalk.sed` each beside its `trie.sed`), and in parts they took 2.8 s.
`build` as a whole uses 27 s of processor time in 8.4 s: it is no longer
one process waiting for another, and what is left is work.

### The auxiliary types written back on a short line

`Lean.Syntax` alone in its round of `pre` took 2.8 s and 2.2 GB for a
moment.  A profile by command (`dev/sedprof.patch`): 80 % of it was seven
rules of the write-back of a nested block, and of these the rules of `v0`
were the most: `AUX.rec` and the entries of an auxiliary type were found by
a back-reference from the entries to the record `{_7 AUX|..}` at the far
end of a line of 21 KB, 16 to 32 ms each time, 45 times.

- Before the write-back the local context is cut down to the records that
  the rules of the write-back read (`{_1}` to `{_9}`, `{_v}`): 11.8 KB of
  the 21 KB were records of the checks before, read by nothing after.
- `v0` has the name of the auxiliary type in front (`v0 AUX REC|ENTRIES;`).
  What may be a use of it is found by the shape of an auxiliary name
  (`._n` and digits), with no remembered text; the name found goes to the
  front and is compared with AUX there, and the entries are changed where
  a mark was left.  A name of that shape that is not AUX gets a mark so
  that it is not found again, in a place where only the rule that set it
  looks; the marks go when the type is done.

A review (Codex) of the first version found a case where a mark hid an
entry from another rule: a constructor whose own name ends in `._n3`.  Such
a block is rejected a step later as it was before (the uses of auxiliary
types are found by the same shape; `tests/nested.sk`), and the marks no
longer stand in each other's way.  The second review compared 1,728 states
of old and new rules on both seds and found no difference.

| `Lean.Syntax`, one GNU process | before | cut context | and `v0` in front |
|---|---|---|---|
| time | 2.77 s | 1.80 s | 1.17 s |
| instructions | 38.2 G | 23.7 G | 17.0 G |
| peak memory | 2,193 MB | 1,248 MB | 679 MB |

`pre` of the Arena's `init-prelude`, 4 GNU processes: 10.0 s -> 8.7 s; the
entries of the 127 types are the same byte for byte.  Left in that round:
the rules that put each use of an auxiliary type back (`v6`, `vk`: 86 uses,
6 ms each, every one a pass over the entries with groups).  The round of
`Lean.ParserDescr` (1.8 s) is the walk that binds the variables of its
recursor's rules (28 walks; the step that looks a variable up in the list,
a back-reference within the head of the line, is 467 us, 586 times).  And
every round costs 0.2 s whatever
it checks (0.16 s to load the kernel with the pages of all nodes): the
twelve rounds are 2.5 s of the 8.7.

### A worker waits for its sed

A worker of `check` looked every 0.2 s whether its sed had ended and counted
the verdicts each time (`wc`, `tr`, `kill -0`): a share that ended stood
0.1 s on average before the next began, 32 shares, and the looking itself
was processes started five times a second by each worker.  Now the worker
waits for its sed, and a watch beside it counts the verdicts once a second
and ends a sed that gives none for LIMIT seconds, as before.

| `check`, the Arena's `init-prelude`, 4 GNU processes (load 3 to 6) | before | after |
|---|---|---|
| wall, two runs each, in turn | 31.3 s, 30.8 s | 30.3 s, 29.7 s |
| system time | 6.9 s | 4.1 s |

The same 1,838 verdict lines.  With LIMIT=3 one declaration gets TIMEOUT
and the 1,837 others are accepted by the seds that go on after it.

### Steps that only hand text on

Counted against a reference kernel (`dev/ops.prelude`), a check takes 14.8
arrivals at a list of rules for each of the reference's operations (median
9), and a few declarations stand far off: `Nat.ble_eq_true_of_le.match_1_7`
66,022 arrivals for 165 operations.  That one is no fault of the rules: its
type and value are the same two nodes as `Nat.succ_le_succ.match_1_7`, which
costs the reference 2,437 operations, and the reference remembers what it
inferred for the first.  26 declarations of the Arena's `init-prelude` repeat
an earlier one's type and value, 20.1 G of the 1,127 G of a check (1.8 %).
With them set aside the ratio is flat, 20 to 30 for whole families
(`noConfusion`, `match_N`, `recOn`), and the trace of any of them shows the
same thing: a question is passed through several frames that only move
text.  `ty|(A f a` asked the scanner to split `f a`, the scanner answered
`=f|a;ta;`, and only then `ty|f;tb|a;` stood there; a pi type went through
`wh` to come back as it was; two applications were compared one argument a
round, five arrivals each.

Built (each new rule stands before the rules it shortens and leaves the line
they would reach):

- a function, an argument or a binder's domain that is one token is taken
  where it stands, without the scanner: `ty` and `ti` of an application, of
  a pi and of a lambda, the pi type of a function met with its argument
  (`tb`, `tc`, `tk`, `tu`), two binders compared (`ew`);
- two applications that are spines of atoms, `(A (A h a b`: the last atom is
  the last argument (`eS`, `ew`, `ls`), no walk;
- a sort, a free variable, a binder and an application of a free variable
  are in whnf as they stand: they leave `wh` by the first rules of its list,
  and for the commonest askers the answer is handed on in the same step;
- the same text on both sides is equal without the second side's whnf
  (`=X;nd;l1|X;`, and the type of an argument that is its domain letter for
  letter).

Checked on every eighth declaration: with the last kind of rule taken out,
the requests to the environment, the equalities, the unfoldings and the
binders closed (94,662 lines with their first three frames and the counter
of names) are the same lines in the same order as before; a review (Codex)
of every rule against the rules behind it found nothing.

| the Arena's `init-prelude` | before | after |
|---|---|---|
| arrivals at a list, every eighth declaration | 742,072 | 579,059 |
| instructions, the same | 146.8 G | 132.6 G |
| all 1,838, one GNU process | 1,126.6 G, 91 s | 1,015.8 G, 81 s |
| `check`, 4 GNU processes, in turn (load 5 to 6) | 30.3 s, 30.3 s | 28.1 s, 27.6 s |

The same 1,965 verdict lines.  Tests: 314 + 111 on GNU and BSD sed; the
Arena's small tests as before on both (191 right, one declined, one without
a verdict, none wrong).  From the ndjson file on 4 GNU processes: `build`
8.5 s, `pre` 8.5 s, `check` 28 s.

The arrivals fell by 22 % and the instructions by 10 %: the steps that went
were the cheap ones.  A rule that fails costs about 0.3 us wherever it
stands, so a shortcut put in front of a long list is paid for by every other
frame of that list (thirteen early exits of `wh` written plainly gave
nothing; behind two addresses they give 1.3 %).  Measured and not built:

- the height of a definition carried from the whnf that met it to the choice
  of the side to unfold, so that `lw` does not ask the environment again:
  0.4 % (most such questions come from the arguments of two applications,
  not from the start of an equality);
- a sort handed on without `wh` where a type's sort is asked for: 0.2 %;
- a first test of the declaration order by leading zeros: nothing (a rule
  with a backreference costs the same whatever it can skip);
- one check for declarations with the same type and value: 1.8 % at most,
  and it needs either one line for two verdicts or what a worker keeps
  between lines.

Where the time of a check is now, by label (`dev/rules.sh`, every eighth
declaration, 10.5 s): the return from a look-up in the hold space 6.4 %, the
test that a constant was declared before the declaration checked (nine
addresses with a backreference for each answer of the environment) 5.3 %,
the tests at `:top` 4.6 %, instantiation 3.6 %, abstraction one token a step
3.5 %, the look-up of a named value 3.0 % and of a variable's type 2.5 %
(about 70 us for each of 14,000 look-ups with its return: near 10 % in all),
and no list of rules above 3 %.

### Declared before used, asked once

The environment of `check` is the whole export, so every answer carried its
place and the kernel compared it with the place of the declaration checked:
nine addresses with a backreference for each answer, 5.3 % of the time.
Now the question is asked once for the export, at the end of `pre`
(`before.sed`, `beforerefs.sed`, `beforeok.sed`; `sort` and `join` put the
lines side by side, sed compares).  `build` notes for each declaration the
number of the last node written before it.  Then:

- every node a declaration names has a number not above that one, and the
  numbers do not fall from one declaration to the next;
- a node names only nodes with lower numbers (`order.sed`, as before);
- every name a node can make the kernel ask for was declared before the
  node was written: the constant of a leaf, the type of a projection, for
  `same` the name itself; for a Nat literal, `Nat.zero`, `Nat.succ` and the
  fourteen functions computed on literals also `Nat`, `Nat.zero`,
  `Nat.succ` (and `Bool.true`, `Bool.false` for `Nat.beq`, `Nat.ble`); for a
  String literal what it is written out with.  A name of an inductive type's
  block may be used from the declaration before the block on, for the block
  itself, which `pre` checks with its own test.

A declaration then reaches only nodes written before it, the names in them
were declared before those nodes, and what an entry of the environment
mentions was declared no later than the entry.  When all of it holds, `pre`
leaves the word `ordered` and `check` takes the test out of the kernel; a
name that is not declared, a node of a shape that is not known, a number of
more than nine digits or anything else leaves the test in, and the export is
checked as before.  The names and their places are read off the rules of the
environment themselves.  A review (Codex) went through every rule that asks
the environment and every name the kernel writes by itself, and found no
export that is called ordered and would have been rejected.

| the Arena's `init-prelude` | before | after |
|---|---|---|
| instructions, every eighth declaration | 132.5 G | 127.0 G |
| all 1,838, one GNU process | 1,015.8 G, 81 s | 976.5 G, 81 s |
| the pass itself | | 0.2 s beside the rounds of `pre`, 0.1 s after them |

The same 1,965 verdict lines.  All 12 good exports of the tests and 15 of
the 25 spoiled ones are ordered; `tests/bad/used_before_declared.ndjson` and
the Arena's `tutorial/014_selfProof` are not, and are rejected by the test
in the kernel with the words they were rejected with before.

### A variable is found by its digits; a term without binders is filled in where it stands

Three things in the returns from the hold space, measured with
`dev/rules.sh` and by instructions (GNU sed).  What a substitution costs
there: with a group in the replacement about 1,000 instructions for each
byte the match spans; with a backreference in the pattern about 2,600 for
each position, and the whole buffer is prepared first, so on the hold space
one comparison was 385,000 instructions (25 us), 14,000 times in every
eighth declaration.

- The look-up of a variable or a named value (`ex|-N`, `ty|@N`).  The tree
  by the last two digits of the number now reads the line before the hold
  space is fetched, and the leaf fetches it and drops the stack by one
  anchored substitution (no second pass from the top).  When one entry is
  left and its number and the key's have four digits, the first digit and
  then the second are told by ten addresses each: with the two that chose
  the leaf, the numbers are the same, and the value is moved by a rule
  without a backreference.  More entries than one, or numbers of another
  length, go to the comparison of the whole numbers as before, and so does
  anything the short way does not match.  Four digits is where the counter
  of names starts; nothing depends on it but the time.
- `sc|in` of a term without binders and an argument of one token
  (14,000 of the 25,000 trips to the scanner): the rules that did it in the
  scanner do it on the frame in the line, and nothing is set aside or
  brought back.
- Ten rules whose only group handed on the rest of the frame
  (`s/~F[^;]*;w[hD]|\([^;]*\);/~=\1;/`) match the tag alone
  (`s/~F[^;]*;w[hD]|/~=/`): the number of frames they add or take is the
  same, read off them by `dispnext.sed` as before.

| the Arena's `init-prelude` | before | after |
|---|---|---|
| every eighth declaration, instructions | 127.0 G | 115.1 G (124.1 with the term in place, 119.2 with the look-up too) |
| all 1,838, one GNU process | 976.5 G, 81 s | 884.3 G, 74 s |
| `check`, 4 GNU processes | 27.1 s | 25.5 s |

The same 1,965 verdict lines; the tests and the Arena's small tests as
before on both seds; `kernel.fast.sed` and `kernel.run.sed` are the same
files from GNU and from BSD sed.

A branch was missing in the first form of the short way (one commit, never
tagged): behind the ten addresses for the second digit the text ran on into
the rule that moves the value, so an entry 1234 answered the key 1134.  No
export that the kernel accepted before could reach it (a variable that is
looked up is there), and the tests did not; a review (Codex) of the pushed
commit found it.  `test-export.sh` now puts three buffers through the rules
of `:one` as they stand in `kernel.fast.sed`: the same number, a number that
differs in the second digit, one that differs in the first.

Measured beside it and not built: an address anchored at the line's start
(`/^[^~]*~wh|/` for `/~wh|/`) does not fail sooner, the sample got 3 %
slower; the stack window (5 frames at least, 16 at most, 8 after a split)
with the lower bound kept is flat within 2 % from (5, 10, 6) to (5, 12, 8),
and (5, 7, 5) and (8, 24, 12) lose 5 and 7 %.

### GNU sed takes its fast matcher's word for a plain address

GNU sed matches an address twice when it holds: its fast matcher (a DFA)
says that there is a match, and the slow one is run to find where, though
an address does not ask where.  With the flag `M` on the address the first
answer is final.

`M` is GNU's, and it changes what `^`, `$`, `.` and a list that begins
with `^` do when the pattern space holds a newline.  So `check` puts it
(`gnum.sed`, when `$SED --version` names GNU sed; `GNUM=no` leaves it out)
only on an address that has none of them and no backslash but before
`.`, `*`, `/` or `\\` (none inside a list): plain text and lists of characters, which match
the same texts with the flag and without it whatever the pattern space
holds.  That is 7,130 of the 8,463 addresses of the kernel of
`init-prelude` (the pages of nodes and most of the tree).  `kernel.sed`,
`kernel.fast.sed` and what any other sed runs do not change.

| the Arena's `init-prelude` | without | with `M` |
|---|---|---|
| every eighth declaration, instructions | 115.1 G | 111.3 G |
| `check`, 4 GNU processes (one run each, load 6 to 8) | 25.0 s | 23.9 s |

The same 1,965 verdict lines with the flag and without it; the tests and
the Arena's small tests as before with it, without it and on BSD sed.  A
review (Codex) before the commit found no address that the flag changes.

### A worker keeps its sed and takes the next line

`check` dealt the lines into 32 shares for 4 processes, one sed a share:
32 times the kernel was read (0.14 s, 1.95 G instructions each), and the
last shares still ended two seconds apart.  Two things were measured
before anything was built (every declaration of `init-prelude` timed on one
process, then schedules simulated on those times; ideal 20.2 s of work for
each of 4 processes):

| how the lines are handed out | the last process ends at |
|---|---|
| 32 shares in the order of the export, as before | 22.3 s |
| 4 to 16 shares, heaviest first by a guess (nodes written for the declaration, or all nodes it reaches) | 21.1 to 25.2 s |
| 4 shares, heaviest first by the true times | 20.4 s |
| a line at a time to whoever is free, in the order of the export | 21.9 s |
| the same, heaviest first by the true times | 20.4 s |

No guess read off the export tells what a declaration costs (the node
counts correlate 0.57 to 0.60 with the time; the dearest declaration of
all is a definition of one node, a String literal).  So shares are not made
from a guess.  A worker is now one sed that stays: it reads lines from a
pipe and writes verdicts to another, and the shell between them hands a
line in when the verdict of the one before has come out.  The lines stand
in one file that all workers read through one descriptor, a line at a
time; they take turns by a pipe that holds one empty line (who reads it
may take a line, and puts it back).  The kernel is read once by each
process, no process waits while another has lines, and nothing is tuned to
an export: more lines are more turns.  A sed that gives no verdict for
`LIMIT` seconds is ended as before, its line gets `TIMEOUT`, and a new sed
goes on.  The verdict files are `out.0` to `out.3` now, in the order in
which the verdicts came; nothing reads an order from them.

The guess is still worth something as a hint: what may take long should
be begun early, so that the end of the run is made of small lines.
`build` writes for every declaration an `i` for each character of the
nodes written for it, adds the `i`s of the declarations for which the nodes
it names were written (a declaration that only names old nodes is as heavy
as the one they were written for; `weigh.sed`, `sort`), and puts the task
lines in that order, most first (`tasks.sorted`; it must hold the lines of
`tasks`, each once, or `check` gets them as they stand).  The order
changes no verdict.

The two static passes of "declared before used" moved from `pre` to
`build` (beside its other passes); a list gets its name only when the sed
that wrote it ended well, and `pre` calls nothing ordered without both.
`check`, `pre`, `build` and `bin/arena-run` end what they started when
they are ended from outside (a run that the Arena's clock stops leaves no
sed behind), and `bin/arena-run` expects as many verdicts as `build` wrote
task lines.

| the Arena's `init-prelude`, `check` on 4 GNU processes | before | after |
|---|---|---|
| times the kernel is read | 32 | 4 |
| processor time of the whole `check` | 91.1 s | 85.4 s |
| the processes end at (load 6 to 7) | 20.2 to 24.1 s | 21.4, 21.4, 21.4, 23.8 s |

The same 1,965 verdict lines (compared sorted).  Three processes end
together and one 2.4 s later: it met `Lean.maxRecDepthErrorMessage`, the
String literal (3.3 s, 9,332 steps), near the end.  A review (Codex) of the
driver found that a list of "declared before used" cut short by a sed that
died would have been read as whole, and that a `sort` that died could have
left fewer task lines than declarations with `bin/arena-run` none the
wiser; both are closed as said above.

### The type of a String literal, the short way

A String literal counts as its term, `String.ofList` of a list of
`Char.ofNat` codes, and had the type of that term, found cell by cell:
about 60 steps a character, on a line that carries the rest of the list.
`Lean.maxRecDepthErrorMessage` (157 characters) took 9,332 steps and 3.3 s,
the dearest declaration of `init-prelude`, and the 25 literals of the
export are named by many declarations.

Now the kernel first reads what the term is made of (`kernel.sed`, frames
`SA` to `SG`), for a literal of code points only (one that still holds
UTF-8 bytes is decoded and checked the long way, the empty one has no
cell).  It asks the environment for the seven constants in the order in
which the long way meets them: `String.ofList`, `List.cons`, `Char`,
`Char.ofNat`, `Nat.zero`, `Nat.succ`, `List.nil`.  The constructors must be
entries of the inductive types `List` and `Nat` with the types Lean's have,
read as they are written; the declared types of the other three are
compared by `eq` with `List Char -> String`, `Type` and `Nat -> Char`.
Then every cell has the type `List Char` and the literal the type
`String`: 108 steps for the long literal.  If an entry is not there or
reads otherwise, or an `eq` fails, the literal is typed the long way as
before; nothing on the short way rejects.  So the rule is the old one with
a shorter proof for the usual environment, not Lean's (there a literal is
a `String` outright, whatever `String.ofList` is).

A first form typed one cell as a function of a variable; a review (Codex)
refuted it with a `List.cons` whose result type is computed from its head,
a function type at every literal and stuck at a variable: the long way
accepts such a literal, the probe ran into "function expected", which is
final (`tests/str_other5.sk`; `str_other.sk` to `str_other4.sk` are other
unusual environments, with the verdicts of the long way).  The second
review found one difference left: in an export that is not in order and
is rejected anyway, the comparison of types may ask for a constant that
the long way never asks for, and name it in the rejection.

| the Arena's `init-prelude` | before | after |
|---|---|---|
| all 1,838 on one GNU process, instructions | 857.1 G, 82.5 s | 774.5 G, 75.5 s |
| `Lean.maxRecDepthErrorMessage` alone | 9,332 steps, 3.3 s | 226 steps, 0.01 s after the kernel is read |

The same 1,965 verdict lines.

### The inductive types do not wait for a round to end

`pre` ran the types in rounds: all that were left in four shares, and the
next round when the last share had ended.  On Init.Prelude that was twelve
rounds, most of them 0.3 s (a sed reads the kernel and rejects for now what
still waits), but two types take long, `Lean.ParserDescr` 1.9 s and
`Lean.Syntax` 1.4 s, in two rounds one after the other, though neither
waits for the other: `Lean.Syntax` waited for the round of
`Lean.SourceInfo` to end, and that round was as long as `Lean.ParserDescr`.

Now a share that ends does not wait for the others.  What it accepted
joins the environment, and every type that was rejected with fewer types
than there are now, and is not being tried, is tried again at once, in as
many shares as processes are free.  It is over when nothing runs and every
type left was rejected with all accepted types declared, which is where
the rounds ended too; the verdicts of `pre` come out in the order of the
declarations as before.

| the Arena's `init-prelude`, 4 GNU processes | rounds | now |
|---|---|---|
| `pre` | 9.1 s (processor 17.4 s) | 7.3 s (processor 19.6 s) |
| seds started | 12 rounds, 40 | 45 shares |

The same verdicts, entries and environment files, byte for byte.  A review
(Codex) found the end the same as with rounds, under the sentence the
rounds stood on (a type accepted with fewer types declared is accepted
with more), and one thing left open: a share started in the instant before
`pre` is ended from outside has not yet written the number of its sed, and
that sed runs on to its own end.

### The flag M on the tests of the window too

The 51 tests of the window (five frames at least, sixteen at most; in
`:top` and behind the rules that change the number of frames) pass about
250,000 times in every eighth declaration, and each pass was matched twice
(see "GNU sed takes its fast matcher's word").  Their lists begin with `^`,
so with `M` they do not match a newline: the flag is right only where the
pattern space holds none.  It holds none at these tests.  Checked twice:
a kernel with a rule before each of the 51 tests that rejects on a newline
went through the Arena's small tests, `test-export.sh` and `init-prelude`
with the verdicts unchanged; and a review (Codex) went through every
command that brings a newline into the pattern space (the fetches from the
hold space in the look-ups, the memo, the scanner, `split`, `rst` and
`end`, the node pages) and found each cut off before a jump that leads to
a test.  `gnum.sed` writes the flag; without GNU sed, or with `GNUM=no`,
nothing changes.

| the Arena's `init-prelude` | without | with `M` on the window |
|---|---|---|
| every eighth declaration, instructions | 104.67 G | 102.88 G |

Measured beside it and not built: the lower bound of the window at four
frames instead of five gives 103.45 G against 104.67 G (both without the
flag on the tests), 1.2 %, the same verdicts on that sample; no audit of
the rules that read five frames was made.

### `pre`: fewer processes between two shares, and a shorter end

Twelve shares stand one behind the other on Init.Prelude (a type waits for
the types it names), so what the shell does between the end of one share
and the start of the next is paid twelve times, and the end of `pre` was
one process after another.

- Between two shares: one sed reads the verdicts beside the lines and
  writes the three lists (not accepted, entries, verdicts with their
  places) where there were four processes and two counts; about seven
  processes fewer a share.
- The rules of the accepted types were written a second time at the end,
  by `genenv.sed` from the sorted entries, to have them in the order of the
  declarations (0.29 s).  Each rule is two lines and carries the place of
  its declaration: `sort` puts them in that order (if a rule does not read
  so, `genenv.sed` writes them as before).
- The trie of the whole environment is written beside the test of names
  declared twice and the test of "declared before used", not before them.
- `pre` wrote a whole kernel with the environment (`kernel`) that nothing
  read; it is gone.

| the Arena's `init-prelude`, 4 GNU processes (three runs each, in turn, load 5 to 6) | before | after |
|---|---|---|
| `pre` | 7.35, 7.39, 7.10 s | 6.28, 6.22, 6.22 s |

The same `pre.out`, entries, rules and trie, byte for byte.

### A constant's page says what the environment answers

A leaf of the export that is a constant was opened to its name, and the
name then asked the environment: under `wh` to hear that there is nothing
to unfold (`en`, the answer `F{..}`, dropped: two steps for `=`), under
`ty` for its type.  On every eighth declaration 35,382 of the 578,275
arrivals at a list were requests to the environment, 16,171 of them from
`wh` and 7,123 from `ty`.

Now `pre`, when the environment is whole, writes the pages a second time
for `check` (`nodes.k`).  `leafenv.sed` reads from each rule of the
environment the name, the parameters and the type of its own first entry,
and whether the answer holds a definition or a recursor (`{d `, `{R `);
`nl`, `sort` and `join` put that beside the leaf records by name and the
records back in their places, and a record `D=pl|NAME:LEVELS ;` becomes
`D=pK|NAME:LEVELS ;k|PARAMS|TYPE` (`u` for `k` when there is a definition
or a recursor).  In the kernel (`yp` in `fast.parts`) such a leaf

- under `ty` or `ti` goes straight to `ui|PARAMS|LEVELS|TYPE;`, where the
  answer of the environment would have brought it (through `ui` or `pu`
  first when the leaf has universe parameters; the frame `tX` waits for
  that);
- under `wh` or `wD`, with `k`, is its own value with what it is applied
  to (`wk` waits when there are universe parameters), unless its name
  begins `Nat.`: the list of `wh` has rules that spell such names out;
- is a leaf like any other everywhere else.

The record skips two things that the answer went through: the test that a
constant is declared (a name without a rule gets no record) and the test of
its place.  So `check` reads `nodes.k` only for an export that is in order
(`ordered`), where the test of the place is left out anyway; `LEAFENV=no`
reads the pages as `build` wrote them.  `nodes.k` gets its name when it is
whole (as many lines as `nodes`), and `pre` writes it beside the trie, so
it costs no time of its own.  Of the 2,420 leaf records of `init-prelude`
2,320 are constants with a rule: 822 `k`, 1,498 `u`.

| the Arena's `init-prelude` | before | after |
|---|---|---|
| every eighth declaration: arrivals at a list | 578,275 | 551,795 |
| requests to the environment among them | 35,382 | 22,272 |
| instructions, the same | 109.30 G | 105.32 G |
| `check`, 4 GNU processes, in the gate (load 10 to 12) | 21.8 s | 19.8 s |

The same 1,965 verdict lines; on that sample the arrivals at the lists of
`eq`, `gc`, `lw`, `ld`, `du`, `le`, `ew`, `eS`, `eQ`, `lb`, `ia`, `ie` and
`dw` (85,328, with their first three frames and the counter of names) are
the same lines in the same order.  A review (Codex) went through the old
and the new path for every form of leaf (closed, with closed levels, with
parameters, with and without levels in the closure), the rules of `wh`
that stand before the request, the rejections of both paths and the joins,
and found no difference.  What is left of the requests comes from terms
that are text already (the value of a `wh` asked again, types spelled out
by the environment) and from `lw`, which asks for two heights.

### `build`: the pages and the rules in pieces side by side

Three passes of `build` (and one of `pre`) ran as one process while the
other processors waited: the pages of nodes (two `trie.sed`, one for the
kernel and one for the walk of `gendelta`, 1.9 s for `init-prelude`), the
rules of the environment (`gendelta.sed` and `genenv.sed`, 0.5 s) and the
pages of the environment (`mkenv`, in `build`'s place for `check` and at
the end of `pre`).

- `trie.sed` nests the pages by the number of digits of a key and then by
  its digits.  So the nodes are dealt out into one file for the numbers of
  up to three digits and one for each first digit of each longer length;
  the pages of each file are written by themselves, four files at a time,
  and put one behind the other, with the two lines that open the block of
  a length and the two that close it written once.  The same for the keys
  of the environment, by their first digit.  A line that does not read as
  a node, and the nodes go through one `trie.sed` as before.
- A line of `entries0` is an entry by itself: four shares of the lines go
  through `gendelta.sed` and `genenv.sed` each, and the outputs are put
  one behind the other.
- The declarations (their task lines, entries, weights and places) are
  begun before the nodes are parsed and not after; the two tables of names
  and of levels are written side by side.
- The weights are put together without a back-reference (a declaration's
  own line is marked to sort first among those with its number).
- `lbr.sed` takes four places of two masks in a step, both where a node's
  set is the union of its children's and where a child's set is written as
  a choice among the node's values (15 % fewer instructions for a run of
  1,000 nodes of `init-prelude`).

Every file that `build` and `pre` leave is the same, byte for byte, for
`init-prelude` and for the 37 exports of the tests, with GNU sed and with
BSD sed.  `build` of `init-prelude`, five runs each in turn, load 6 to 7:
8.5 to 9.2 s (median 8.7) before, 7.8 to 8.5 s (median 8.0) after.

Tried and dropped: `raw.sed` in four shares (`split` by lines costs 0.45 s
for the 65,000 lines of the export on macOS, as much as `raw.sed` itself;
for the 0.4 s that the same `split` costs for the runs of `lbr` see
below), and a test of the references of each run in place of `order.sed`
(1.7 s of processor time against 1.4 s).

### `lbr`: the children of a run without a back-reference

`lbr.sed` knows a child of the run it is reading by the thousands of its
number, the same as the node's own, and compared the two by a
back-reference: 150,000 instructions for a line of 50 characters, 1,209
times in a run of 1,000 nodes (186 M of 2,037 M).  A run is the nodes of
one thousand, so `sedno-export` reads the thousands off the run's first
line (`own.sed`, written by `build`) and puts a rule that spells them out
at a mark in `lbr.sed` (`#@RUN@`); the rule with the back-reference stays
behind it for a line that these thousands do not fit, and is all there is
when the first line is not read.  A run of 1,000 nodes: 2,038 M → 1,802 M
instructions; the last run of `init-prelude`, 1,263 M → 1,059 M.

And the nodes are cut into the runs while `parse.sed` writes them (`tee`
and `split` behind it) and not after: `split` by lines takes 0.4 s for the
56,000 nodes of `init-prelude` on macOS.

The files that `build` leaves are the same byte for byte, `init-prelude`
and the 37 exports of the tests, GNU and BSD.

### `lbr`: what a share needs from before it, as a few whole runs

Three of the four shares of `lbr` begin with the nodes they need of the
runs before their own (2,300 to 2,900 of up to 48,000 in `init-prelude`).
Those runs were done in their places, 1,000 lines each with the node's
number alone on a line that is not needed: 20 to 48 runs of about 57 nodes,
and a run costs its seven processes whatever it holds (1.2 to 2.5 s a
share).  Now the nodes needed are numbered anew from 0 in their order
(`lbrnum.sed`: the new numbers are pages written by `trie.sed`, asked as
`lbr.sed` asks the pages of sets), which makes them three whole runs, and
the records of their sets get their own numbers back by a `join`: 0.65 to
0.75 s a share.  If a line comes out without its number, or the lines are
not as many as the numbers, the runs are done in their places as before.
With that the shares are 5, 3, 3 and 3 of every 14 runs (they were 5, 4, 3
and 2).

`build` of `init-prelude`, three runs each in turn (load 7 to 9): 7.73,
7.58, 7.53 s (29.4 s of processor time) before, 6.84, 6.69, 7.01 s (25.4 s)
after.  The files that `build` leaves are the same byte for byte,
`init-prelude` and the 37 exports of the tests, GNU and BSD.

### `lbr`: the nodes of the current ten ride with the line

GNU sed pays for every command by the length of the pattern space, whether
the command matches or not: an address that fails costs about 5
instructions a byte, a substitution that skips text about 40 (BSD sed about
ten times that).  A look-up in the table of a run fetched the whole table
(15,000 bytes at the end of a run of deep terms) and then tried up to 27
addresses and three cuts on it: 728,000 instructions a look-up, half of a
run.  (This is what a tracer showed as a constant 436,000 at every cut of
the hundreds: the addresses that fail before it, not the cut.)

Where the children are: of the references inside a run 73 % are to a node
of the same ten as the node itself, 91 % of the same hundred, 85 % within
ten nodes back.

- The entries of the current ten are the end of the hold space, behind its
  first newline (when a ten is full, `y` turns the newlines of the table
  into another character and a new first newline is put at its end).  A
  node ends with `g`, `N`, `D`: the table, the next line behind it, and all
  up to the first newline dropped, so the next line begins with at most
  nine entries before it and the table was never matched.  Rules written
  for the run (`ten`, from the run's thousands: one block a ten, the blocks
  of a hundred inside one address) mark the children of the node's own
  ten, and one rule for each last digit puts the entry at that place after
  the child.  The few bytes are then cut off and the line goes on as before.
- A child that is not of the node's ten is looked up in the whole table as
  before, but the hundreds are told apart before the table is fetched, and
  what stands behind the hundred and behind the ten that hold the entry is
  cut off before the next addresses are tried.

A run of 1,000 nodes (the twentieth of `init-prelude`, deep terms): 1,800 M
instructions before, 1,304 M after; BSD sed 7,722 M and 4,161 M.  Ten such
runs one after another: 1.45 s and 1.11 s of processor time.  In `build`
the gain is smaller, the average run has shorter sets: the first share's
20 runs 2.43, 2.45 s before and 2.30, 2.18 s after, `build` of
`init-prelude` 25.2 s of processor time before and 24.3 s after, 0.1 to 0.2
s sooner (load 12 to 13, three runs each in turn: 6.99, 6.70, 6.94 s and
6.82, 6.69, 6.67 s).  The files that `build` leaves are the same byte for
byte: `init-prelude` (GNU, BSD, and with the runs before a share done the
long way), the 37 exports of the tests (GNU and BSD) and the first 130,000
lines of Init (GNU; 16.6 s before, 14.5 s after).

What is left of a run, by the same tracer: the union of the children's
sets and each child's choice among the node's values, a place or four a
step with nine groups a rule, 700 M of the 1,304 M; the 400 look-ups in the
whole table 120 M; the pages of earlier runs 118 M.  Looked at and not
built: a window of the hundred (a rule with groups over 1,000 bytes costs
more than the look-up it replaces; two first newlines cannot be kept
without a substitution on the whole table for every ten), the table with
its newest entry first (the tail must then be cut, which costs what the
skip costs).

### `build` into a directory given by a relative path

Since "The masks in four shares" (c4970cb, 8 December) a share of `lbr`
reads its lists from inside the directory of the runs
(`(cd "$w" && .. "$o/before")`), and `$o` was the output directory as it
was given.  With a relative path the lists of references and the runs done
again came out empty (sed said `can't read .../s.b/run.*` and `build` went
on): the shares b, c and d had no record of any node before their own, took
every such child for one that uses no variable, and wrote the masks of
their own nodes from that.  `./sedno-export build Init.ndjson out`, as the
README has it, was such a call for any export of more than a thousand
nodes; `bin/arena-run`, `test-export.sh` and the measurements of these
notes give the whole path.  Before c4970cb the two builds are the same
files; at c4970cb six files differ.  `build` now takes the directory by its
whole path.

What the wrong masks do to the verdicts.  A node's page is written by the
share that owns the node; a parent in a later share wrote the child as a
closed token, `$:N` with no values, where the page asks for some.

- Measured at 03bddc4, each export built both ways and checked: four bad
  exports of the Arena of more than one share (`proj-of-subst-prop`,
  `rec-of-subst-prop`, `proj-of-stuck-prop`, `rec-missing-ih`), two good
  ones (`nat-shift-huge`, `tests/export2/uint8_deceq_proof.ndjson`) and
  `init-prelude`.  No declaration is accepted with the wrong masks that the
  right ones reject; 24 to 1,174 are rejected that the right ones accept
  (`init-prelude`: 791 of 1,965 accepted), most with `a bound variable
  without a binder`, the others for a name whose type was rejected.
- A review (Codex) of the rules: a page opened with fewer values than its
  children ask for is a final rejection in every form (the count, a value by
  its place, a bound variable, the body of a binder; no rule takes other
  text for the missing value), and a declaration is typed in full before it
  is accepted, so one whose own type or value holds such a token is
  rejected.  But a definition is in the environment whether or not it is
  accepted, and equality takes two terms of the same text for equal without
  opening them: a later declaration that unfolds the definition to
  `C $:N` on both sides can be accepted where the right masks, `C [:N=a`
  and `C [:N=b`, reject it.  So the wrong masks can accept one declaration
  wrongly, in an export that has a rejection of its own (the definition);
  no export was built that shows it.  Not gone through: the inductive
  types of `pre`, and that typing in full opens every node a declaration
  reaches.

`test-export.sh` builds `uint8_deceq_proof` (3,112 nodes, three shares) with
a relative path and compares every file with the build by the whole path;
at 03bddc4 the test fails.

### The window from four frames

The window held five frames at least; now four (`fast.parts`, the test
`low`; `gnum.sed` for its flag).  A line fetches frames from the hold space
less often.

| the Arena's `init-prelude`, every eighth declaration | five | four |
|---|---|---|
| instructions (two runs each) | 99.42 G, 99.43 G | 98.50 G, 98.52 G |

What stands behind it:

- No rule reads more than four frames: counted over `kernel.fast.sed`,
  the one pattern with four frame ends is the rule of iota that takes
  `F..;ip|..;ix|..;id|..;` (and nothing behind the fourth); three is the
  next.  Three frames would not do for that rule.
- `dev/window.sh` writes the test behind the label of every list (a line
  that arrives with fewer frames than `:top` would leave answers `REJECT:
  window`): no such answer on `init-prelude`, the 115 tests of
  `test-export.sh` and the Arena's small tests.
- A review (Codex) of the rules that could look past the fourth frame: the
  failure that looks for its attempt (`X`, which fetches when the window
  shows none), the tests that something is absent, the sets that let a `;`
  in, the memo, the look-ups, the scanner, `split` and `rst`, the pages.
  It found none that reads a fifth frame.  Not gone through there: the
  pages and rules of a given export, only what writes them.

The same verdicts everywhere (the gates of every change), and on the first
130,000 lines of Init (30 s a declaration, 4 GNU processes): 1,856
accepted and 3 without a verdict with either window, the same lines.

### `pre`: the kernel is read once by each process

Every share of `pre` was a new sed, and a sed reads the whole kernel: 2.25
G instructions, 48 times on Init.Prelude, more than `pre` computes (see
"Measured and not built").  What changes from share to share is only the
rules of the inductive types accepted so far.  So the kernel's sed now
stays, one for each process, with the trie of the definitions, and the
rules of the types are read by a small sed that is started for the share
(569 plain rules at the end of Init.Prelude: 0.09 G to read, 0.5 M
instructions a request).  Where those rules stood in the kernel there are
three commands: the request that the trie did not answer is written to a
pipe (`w`), the next line of input is taken (`N`), and that line, when it
is not empty, stands in the request's place.  The small sed reads the
request from the pipe, puts it through the share's rules as they are, and
writes what comes out, or an empty line when no rule fitted, into the
kernel's input.  The same rules meet the same line in the same order as
when the kernel read them; the shares, their snapshots of the rules and
the order of the retries are as they were.  All of `pre` asks the
environment 938 times on Init.Prelude, so the two changes of process for
a request do not count.

Tried first and dropped: the rules of the types as data in the hold space
of the kernel's sed.  A look-up by a back-reference in the 111 KB of data
is 204 M instructions in GNU sed (1 G in BSD sed), and the routines of the
kernel pass over the first line of the hold space at every return.

| the Arena's `init-prelude`, `pre`, 4 processes, in turn | before | after |
|---|---|---|
| GNU sed, load 6 | 6.97 s, 7.12 s (processor 20.1 s, 20.5 s) | 5.15 s (12.7 s) |
| GNU sed, load 13 to 14 | 8.70 s, 9.53 s (22.8 s, 22.6 s) | 6.74 s, 7.17 s (15.1 s, 15.9 s) |
| sedes, load 13 | 4.35 s (8.1 s) | 3.80 s (4.8 s) |
| seds that read the kernel | 48 to 50 | 4 |

`pre.out`, the entries, the rules, the trie and `nodes.k` are the same
byte for byte.  A review (Codex) went through the three paths of a
request (answered, not answered, and the recursor asked again when its
rule is missing) with the flag of `t` on each, the keys with `|`, the
rules of unfolding that an entry can bring, and both seds' `N` and `w` on
a pipe, and found the look-up the same.  It found three things in what
happens when a sed ends that should not: a small sed that ends leaves the
kernel's sed waiting for an answer, a kernel's sed that ends between the
test and the share's first write leaves the share waiting, and `pre` ended
from outside did not end the shares.  Now a share looks at its small sed once a second and ends the kernel's sed
when the small one is gone before the share is, a kernel's sed that has
ended is started again by the next share, and the shares are ended with
`pre`.  (A first repair let the kernel's sed be ended by its own request
when nobody read the pipe.  On a machine with a load of 37 a share's first
request was often written before the small sed had opened the pipe: 4
of 178 tests of the Arena without a verdict and 2 that stood still.  The
kernel's sed holds that pipe open itself again.)  An export without inductive types starts no kernel's sed
(the first share of a process starts it): started ahead and ended at
once, a sed whose shell had not yet become a sed missed the signal and
`pre` waited for it for ever, which the tests of BSD sed met.  Left open: a kernel's
sed that ends in the instant between a share's test and its opening of
the pipes, and `pre` ended from outside in the instant before a share's
number is written, and a small sed that
ends by itself just as its share ends (the watcher may then end the
kernel's sed of the next share).  Each of these stands still or leaves a
process; the second review found no way to a wrong verdict.

What stands in the way of the next step.  With the load gone, the two long
types (`Lean.Syntax` 1.1 s, `Lean.ParserDescr` 1.9 s) still begin late,
at 2.6 to 2.9 s, because the chain before them is resolved one link a
retry: `Array` needs `List`, `ByteArray` needs `Array`,
`ByteArray.IsValidUTF8` needs `ByteArray`, `String` needs that, `Lean.Name`
and `Substring.Raw` need `String`, `Lean.SourceInfo` needs
`Substring.Raw`, `Lean.Syntax` needs `Lean.SourceInfo`.  Tried outside
the repository: the lines handed out one at a time in the order of the
declarations, each accepted type joining the environment at once, the
small sed started again only for a line that was rejected while newer
rules existed (its rules are then those since the kernel's sed began, and
the kernel is read again when they add up to its own size), the waiting
lines going back when the queue is empty.  Same files; 278 to 353 tries
where there were 332, but `pre` 4.6 to 5.0 s against 5.15 s for the shares
above, no better: a line costs about 45 ms beside its check on a loaded
machine (the turn, a process for the rules of each accepted type, a small
sed for each second try), and the chain still waits for the first pass to
end.  What would start the long types at about 1 s is a line that goes
back the moment the constant it lacked is declared, which is the schedule
that is parked (see "Measured and not built").  Not built.

### A proposition is a type whose sort is zero as a level

A quarter of Init (every fourth declaration with all it needs) had ten false
rejections, each a proof by `rfl`: `List.pmap.eq_2`, `List.pmap_map`,
`List.map_pmap`, `List.length_pmap`, `List.pmap_eq_map`,
`List.pmap_toArray`, `List.attach_cons`, `List.attach_toArray`,
`List.attachWith_toArray` and
`Std.IterM.DefaultConsumers.forIn'_eq_match_step`.  One cause.  In
`List.pmap.eq_2` the two sides come down to `pmap f l H1` against
`pmap f l H2`, where `H1` is `And.right ..` and `H2` is
`List.pmap._proof_2 ..`, two proofs of `forall a, a in l -> P a`.  They are
equal by proof irrelevance and by nothing else.  Sedno asked whether the
type of `H1` is a proposition by looking for a sort written `!0 `; the sort
of a pi is written as the imax of its binders' levels over the body's, here
`!i<s<'u_1'>,i<0,0>> `, so the answer was no and the two proofs were
compared part by part and found different.

Lean's kernel builds the sort of a pi with `mk_imax` (`infer_pi`), which
gives 0 when the second level is 0, and `is_prop` compares the result with
`Prop`.  Lean 4.36's kernel was asked directly, with levels as written
(`addDeclCore`): `fun (p : Sort L) (a b : p) => Eq.refl a : a = b` is
accepted for L = `0`, `imax u 0`, `max 0 0`, `imax 1 0`, `imax 0 0` and
rejected for `u`, `max u 0`, `1`; the same with `a b : C.{L}` for an axiom
`C.{u} : Sort u`.  So a proposition is a type whose sort is zero as a level
whatever its parameters are, which is what `az` answers (it did so already
for structure eta on a recursor's major premise and for the type of a
projected proof).

Four places decided by the written `!0 ` and now ask `az` when the sort is
a max or an imax (a sort written `0`, `s<..>` or a parameter goes as
before, in the same number of steps):

- proof irrelevance before unfolding (`lo`, then `lO`);
- proof irrelevance when two terms in whnf did not match (`ek`, then `eK`):
  the place of the ten;
- the type of a projection: whether the structure is a proposition (`y9`,
  then `yZ`).  No verdict changes by this one alone: a structure whose sort
  is zero as a level and not written `0` has only fields that are proofs;
- the type of a projection out of a structure in Prop: whether an earlier
  field is a proof (`yi`, then `yI`).  This was a second false rejection of
  the same kind, `projection depends on a field that is not a proof` for a
  field `h : forall n, n = n` followed by `k : h = h`; Lean accepts it.

Tests: `tests/prop_sort.sk` (15: the pairs above with their rejected twins,
a definition at the head, the projections; Lean 4.36 gives the same
verdicts), `tests/export2/irrel_pi_proof.ndjson` (rejected before) and
`tests/bad/irrel_pi_not_proof.ndjson` (two functions into a family of
types, never equal by this).

The ten are accepted (each alone, with the kernel of the quarter's build;
0.3 to 1.3 s each on a fast sed, `forIn'_eq_match_step` 24 s; on GNU sed
2 to 19 s, and 12 minutes for the last, which took 7 to be rejected).  Gates:
375 + 121 tests on GNU and BSD sed; the Arena's small tests as before with
the flag `M`, without it and on BSD sed (191 right, one declined, one
without a verdict, the same lines); init-prelude 1,965 accepted of 1,965,
the same verdict lines.  A review of the four places found no way to accept
what Lean rejects: both proof irrelevances still compare the two types
(`el`), `az` is exact, and the projections only check more or reject less
where Lean does the same.

### Measured and not built (the night of 12-09)

**A page with the head of an application opened in place.**  A third of
the opens are followed at once by the open of the head.  Tried outside the
build (the masks of the head's children put through the mask of the head,
then `gennodes.sed` and `trie.sed` as they are): the same verdicts on
`init-prelude`, and on every eighth declaration

| | pages | instructions |
|---|---|---|
| as now | 2.04 MB | 99.33 G |
| the head opened, one level | 2.22 MB | 98.48 G |
| two levels | 2.37 MB | 98.64 G |
| the whole spine | 2.81 MB | 100.35 G |

An open costs by the length of its page, so what the saved opens give the
longer pages take back.  0.85 % of `check` is under 0.2 s; the build would
need the head's line beside each node (a sort and a join over all nodes),
which costs about that.  Not built.

**`pre` with the pages cut for each share.**  A sed of `pre` reads the
whole kernel: 2.25 G instructions (the rules 0.62 G, the pages of nodes
0.71 G, the environment 0.91 G), 48 times on Init.Prelude, which is more
than half of what `pre` computes; twelve of them stand one behind the
other.  The types tried are 332 for 127 types (205 rejections for now,
all `unknown constant`).  An inductive type reaches a quarter of the
nodes on average (the last node written before it: 12,794 of 55,960), so
a share was given the pages up to its last type only, with all pages
again if a cut share answered `unknown node`.  Same files; processor time
the same (22.9 s both), time 9.6 and 10.7 s against 7.9 and 8.2 s on a
loaded machine.  A share holds types from everywhere, the long chain is
late types (their pages end at 55 to 67 %), and finding the cut is four
passes for each share.  Taken out.  What would count is a `pre` that does
not start a sed for each step of the chain (the entries of the types as
data that a running sed is handed), or shares that wait for the constant
they were rejected for; neither is built.

**`pre`: a type waits for the constant it was rejected for.**  Of the 209
rejections for now 160 repeat one that the same type had before (49
different pairs of a type and the constant it lacks).  Tried: a type
rejected with `unknown constant NAME` is held and tried when rules that
declare NAME come, and, when nothing runs and nothing is left to try,
with all there is.  Init.Prelude, three runs each: processor time 16.6 to
16.8 s against 20.4 to 20.8 s, time the same (6.7 to 7.6 s against 6.7 to
7.0 s: the chain of twelve is what it was); the same files.  A review
(Codex) found the queue sound (no type lost, tried twice or held for
ever) and one difference from the scheduler as it is: a constant that is
not declared yet is only stuck under `wh`, so a type can be accepted
while a name it meets there is missing and rejected once that name is
there with a later place.  The scheduler as it is tries the type at every
step and may accept it early; the one that waits tries it late and
rejects it.  That needs a definition that names something declared after
itself, which `check` rejects, so the export is rejected either way, but
the line of that type differs.  Not pushed; the change is kept outside
the repository.

**What is still asked of the environment.**  17,835 requests on every
eighth declaration: 6,904 for a constant under `wh` (2,468 of them `Nat`),
4,029 and 3,665 from the two comparisons of unfolding (`lc`, `la`), 878
each for a type and an unfolding.  The trie alone costs 225,000
instructions a request on lines of 950 characters (about 37 commands at 6
instructions a character), 4 % of the sample.  None of these names comes
from a node's record any more: they stand in the text of the
environment's own answers (the types and rules of inductive types) and in
results.  Under `nd` the answer for a constant that is not unfolded is
only a turn (to `l2` or `l3`), but the turn needs to know whether the name
is a definition.

**The file `kernelf` before `check`.**  Its parts take 0.16 s (the trie
0.04, the pages 0.04, the kernel 0.02, putting them together 0.02, the
flags 0.05); it needs all three things that `pre` ends with, so `pre` has
nothing to do beside it.

**`bugs/str-lit-utf8-bad`.**  The literal is decoded in about 150 steps;
that is not where the time goes.  In the first 64,000 steps `Char.ofNat
233` against `Char.ofNat 195` fails 26 times, each time through
`Char.val`, `UInt32.toNat`, `BitVec.toNat`, `Fin.val` with the values
under new names (see above: the memory of failures does not see them).
No verdict in four minutes of processor time.  A rule that calls two
literals of different lists different would lean on what `String.ofList`
is defined as; not built.

### Dead ends

**Checking ahead while the inductive types are in their rounds.**  The later
rounds of `pre` are a few types, often one, and three of four processes
stand idle for about ten seconds on Init.Prelude.  Tried: after the first
round those processes check the other declarations with the types accepted
so far, only an ACCEPT of theirs is kept, and `check` runs the rest with
all types.  Gain: check 30.9 s to 26.0 s, pre 9.9 s to 11.7 s, 53.4 s to
50.4 s in all (about 470 of 1,838 declarations accepted ahead), at a peak
of up to 3.1 GB in `pre` instead of 1.9 GB.  It rests on a claim that does
not hold: that what is accepted with fewer types declared is accepted with
all of them.  The test (every declaration checked with the types of every
round, over 230 exports) found one that is not: in the Arena's
`bad/bugs/rec-of-subst-prop`, `Issue.opaqueEndpoint` compares
`Nat.add (modeG modeQ) 0` with `Nat.add (modeG x) 0`.  With `OfNat`
declared the first is computed to the literal `0` (`Acc.rec` runs on the
closed proof) and the second is stuck: rejected, as Lean rejects it.
With `OfNat` not yet there the `0` is no literal, nothing is computed, the
two are compared argument by argument, and the proofs `modeQ` and `x` of
one proposition are equal: accepted.  No rule there reads the absence of a
record as a licence; the two answers are two orders of the same rules, and
with `Acc.rec` and proof irrelevance the order decides.  So the claim fails
for a reason that no repair of a rule removes, and the gain was 3 s.  The
ordinary path is not touched by this: there every declaration is checked
with all accepted types, a type that was not accepted rejects the export,
and a constant with no record is `unknown constant` where its type is asked.

**A memo of answers shared between declarations, as rules written by the
run.**  Measured before building, on the log of every question of
Init.Prelude (3.80 M steps).  A question may be shared only if its text
says all of it: no name of a variable, and an answer that holds for every
declaration.  Of the questions without a context mark, the equalities
(12 % of the steps) are mostly of closures that hold names of the asking
declaration (`eq|[:N=@0006 |[:N=@0007`), so they are not such questions.
What is left is the type of a closed node, `ty|$:N`: 14.3 % of the steps if
every declaration saw the answers of all before it.  It could stand in the
node's line of its page, so a miss would cost nothing.  But an answer may
only be used by a declaration that stands later than the one that found it
(a hit skips the test that a constant is not used before it is declared),
so the shares must be runs of the declaration order and a share sees the
shares that ended before it began.  Simulated with four processes: 32 such
shares save 9.6 % of the steps and end 2.6 % sooner than an even split
without a memo, because shares in order are uneven (64 shares: 4.8 %, 128:
6.1 %, each share loading the kernel once more, 0.15 s).  That is under a
second of the check before the cost of writing and merging the answers.
Not built.

**A memo of the values of nodes within a declaration (`wh` of a node
token).**  Measured before building, on every 32nd declaration of
`init-prelude` (58 declarations, 132,356 steps): 11,562 requests
`wh|TOKEN ;` for one node token; about half ask for a token that the same
declaration asked for before.  Of the 3,118 requests whose end the trace
shows as a result on the same stack, 2,179 are such repeats, and none
ends with another result than the first time.  But a repeat is short: 4.2
steps on average, 1,455 of them two or three steps, 30 more than ten.  A
look-up in the hold space that finds its entry costs what two or three
steps cost (0.5 M instructions against 0.2 M a step), and every first
request would write an entry.  So the memo pays only on the few long
repeats and is about even on the whole; the memo of types, on from the
start, cost 7.5 %.  Not built.  What opening a node costs is better taken
away where the pages are written: a page that holds a node with its head
already opened (a third of the opens are followed at once by another), a
constant that is known not to unfold.

### Idea round 12-09

The cuts of instructions in `check` had run dry (nothing left that was
measured above 1 % of the time of a run), so the whole run was measured
again and two lists of ideas were written, one here and one by a second
reader (Codex) who was given the numbers and not the first list.

What a run of the Arena's `init-prelude` is made of (4 GNU processes, load
8 to 11): `build` 6.7 to 7.6 s (25.5 s of processor time), `pre` 6.8 to
7.1 s (20 s), `check` 18.8 to 19.5 s (76 s: four processes busy to the
end, 76 / 4 = 19.0).

- `build`: `raw.sed` to 0.51 s, the two tables to 0.72, the parsed nodes
  and the weights to 1.8, `lbr` 1.93 to 4.65, the pages 4.65 to 6.19, the
  rules of the definitions to 6.7.
- `pre`: 48 seds, each reading the whole kernel (2.25 to 2.32 G
  instructions, 0.16 s on a quiet machine: 85 % of it is compiling
  regexes, each twice, for the matcher and for the fast matcher; the
  compiled rules of unfolding are 0.56 G of it).  All 131 lines through
  one sed that has the whole environment take 4.1 s (the seven types that
  name themselves are rejected at once there; `Lean.Syntax` and
  `Lean.ParserDescr` are 1.4 and 1.9 s more), and all of `pre` asks the
  environment 938 times.  So `pre` computes for about 7.5 s and loaded
  kernels for about 8, and the two long types, which need little before
  them, began at 4.0 and 4.4 s.
- `check`: the longest declaration is 3.3 s and the lines are handed out
  heaviest first; nothing waits at the end.

The two lists put together, by the time a run would gain for an hour of
work (the ceiling is what the numbers above allow, not what was reached):

| | idea | ceiling | verdict |
|---|---|---|---|
| 1 | `pre`: the kernel's sed stays, the rules of the inductive types are asked of a small sed (both lists; the second list wanted them as data in the hold space) | 1.9 s | built, see "`pre`: the kernel is read once by each process" |
| 2 | `pre`: a verdict is known when it is reached, not when its share ends; lines handed out one at a time in the order of the declarations (both lists) | 1.5 to 1.8 s after 1: the long types could begin at about 1 s | measured outside the repository: 4.6 to 5.0 s against 5.15 s, not built (see "`pre`: the kernel is read once by each process") |
| 3 | `lbr`: the unions and choices of masks without groups for the common shapes (second list) | 1.4 s if all of it went (700 of 1,304 M instructions of a run), a third of that is likelier | open |
| 4 | the files of `check` (`kernelf`) written beside the end of `pre`; `kernel0` and the first trie beside the end of `build` (both lists) | 0.2 to 0.4 s | open |
| 5 | a cheaper trie of the environment, or what the environment answers carried in the terms it writes (both lists) | 0.13 s measured for the trie, 0.76 s if every request were free | open |
| 6 | a page with the head of an application opened | 0.16 s (0.85 % of `check`, measured) | not built, see below |
| 7 | one check for declarations with the same type and value (26 of them, 1.8 %) | 0.35 s | open; needs one line for two verdicts |
| 8 | the weights of `build` by a cheaper count (second list) | under 0.1 s: they are written beside the parsed nodes, which end no sooner | measured, not built |
| 9 | the end of `check` | under 0.3 s, inside the noise | nothing to do |
| 10 | a memory of failures that looks through names, within a declaration | no time on `init-prelude`; one more verdict of the Arena (`bugs/str-lit-utf8-bad`) | open; it cannot accept wrongly, it can reject wrongly |
| 11 | closures that hold a handle and not their values (second list) | all of `check` is in its reach, nothing measured | days; the lifetime of a handle can accept wrongly |
| 12 | `pre` without the compiled rules of unfolding (second list, first place there), a kernel for `pre` without the lists it does not reach | 0.5 s before 1, 0.04 s after it (four loads) | overtaken by 1 |
| 13 | the rules of the inductive types as data in the hold space, found by a back-reference | | dead: 204 M instructions a look-up in 111 KB (GNU), 1 G (BSD); and whatever stands in the first line of the hold space is passed over at every return of a routine |
| 14 | checking ahead on the processors that `pre` leaves idle, for declarations whose every name is settled | 1.5 s | dead as it was (see "Dead ends"); the names a declaration can reach are not known without doing the check |
| 15 | `build` in fewer and larger seds: a run of the Arena's `init-prelude` starts 1,069 seds (`build` 743, `pre` 312, `check` 14; counted by the measurements of sedes), and half of the processor time of `build` is the system's | on GNU sed under 1 s of `build` (25.5 s of processor time, of which the starts are about 3); on sedes, where a sed costs little, the starts are most of `build` | open; first the 351 small scripts (`trie.sed` 100 times, `lbr` 65 times) |

Still parked for a decision: `pre` where a type waits for the constant it
was rejected for.

**What of this exists because sed reads the whole line for every
command.**  GNU sed pays for a command by the length of the pattern space
whether it matches or not: about 5 instructions a byte for an address
that fails and about 40 for a substitution that passes over text.  A step
of `check` is 27 addresses and about 0.18 M instructions on a line of
some 950 bytes (98.5 G for 550,000 arrivals at a list on every eighth
declaration), so about 0.13 M of a step, near three quarters, is
addresses reading the line to say no; addresses alone are 39.9 % of the
time and the rules that fail most of the 56.5 % that the lists take.
Suppose an engine in which a test on a long buffer that was edited in one
place costs the edit and a logarithm, not the length.  Then:

- a step would cost its 27 tests and one edit, a few thousand
  instructions and not 180,000: `check` would be 10 to 30 times cheaper in
  instructions, and what is left would be the number of steps (5.0 M for
  `init-prelude`) and the walk down the list of rules;
- the window (four to sixteen frames in the line, the rest in the hold
  space, `split`, `rst`: 10.6 % in the tests of the window, 6 % in the
  return of a look-up, about 10 % in the look-ups of names and types that
  fetch the hold space) would not be needed: the whole stack and the named
  values could stand in the line.  So would the routines that put the line
  aside to work on a short one (the scanner, the arithmetic, the
  environment) and, in `lbr`, the tens and hundreds (a look-up that
  fetched the table was 728,000 instructions, half of a run);
- the pages and the trie are there for another reason too: sed has no
  table, so a node and a constant are rules, and reading them is what a
  kernel costs to load (2.25 G, 85 % compiling regexes).  With cheap tests
  on a long buffer the nodes and the environment could be data in the
  buffer, found by a back-reference or a marked key: no pages to write in
  `build` (1.5 s), no trie (0.3 s twice), no load, and `pre` would need
  neither a new sed for a share nor a second sed to ask.  That holds only
  if the search for a key is cheap as well, which a logarithm for an edit
  does not give by itself: a look-up by back-reference in 111 KB is 204 M
  instructions today because the matcher tries the key at every place, and
  an engine that only stops re-reading text it has not touched would still
  pay the length once for each search.  It needs an index of the places
  where a marked key begins;
- what would not change: the number of steps, the 2,200 rules that must be
  told apart at every step (the skips and jumps between lists stay worth
  having unless the engine also finds the rule by the first bytes of the
  line), the copying when a closure's values are handed to a child, and
  the cost of a rule that matches (3 us).

So by these numbers about three quarters of the instructions of `check`,
the 2 G of every load, and most of what is intricate in the layout (the
window, the hold space as a second stack, pages of ten, rules written by
the run for its own thousands) answer to that one property of the engine;
the kernel's rules themselves, one list for each kind of frame, do not.

**The same list for a large export on a fast engine.**  The owner's next
aim is all of Init (6.5 million lines, about 100 times Init.Prelude) on
sedes, a sed written for these scripts, inside the Arena's 370 s.  There
the order changes: what is paid once for each sed, each share or each
process grows with the export, and what a step costs does not.

- Measured by a scout on a 64th of Init (101,000 lines, 1,688
  declarations, sedes, 4 processes; processor time and time): `build`
  15.6 and 7.3 s, `pre` 6.2 and 3.6 s, `check` 75.4 and 36.3 s, where
  Init.Prelude's `check` is 10.1 and 2.7 s for 65,000 lines.  All of Init
  by that line is about 50 minutes.
- Why a declaration of Init costs five times one of Init.Prelude.  Nothing
  in a step reads the environment by its length: a constant is found
  through nested addresses on the end of its name (about 37 commands for the 2,400 names of Init.Prelude; by how the trie
  is written a level more for ten times the names, which is not measured),
  a node through one address for each digit of its number.  What grows is
  the declarations: Init.Prelude is structures, instances and short
  lemmas, and behind it come proofs.  On the first 130,000 lines of Init
  (see "Init beyond Init.Prelude") one declaration in a hundred is most of
  the time, and the heavy ones ask the same `ty`, `wh`
  and `eq` again and again with only `ty` remembered; their lines are
  longer too, and every command is paid by the length of the line.  So
  the first measurement there is the steps of each declaration and the
  mean length of its line on the scout's slice (`dev/rules.sh`), not the
  environment; and the levers are the ones this list has for `check`: a
  memory of `wh` and of `eq` within a declaration (10, and the two memos
  of "Not there yet"), closures that do not carry their values (11).
- Memory.  The environment and the nodes are not in the pattern space;
  they are rules of the script, and each process compiles them: 237 MB in
  GNU sed for Init.Prelude's 54,799 nodes and about 140 bytes more for
  each further node, 54 MB in sedes for the 3 MB of `kernelf`.  All of
  Init is about 300 MB of script: gigabytes for each of four processes.
  Three ways out, by what they cost:
  - a share of `check` that reads only what it can reach.  `build` knows
    for every run of 1,000 nodes the runs it refers to (`lbr` is given the
    pages a run refers to), and in an export that is in order a
    declaration reaches only nodes and names written before it.  The
    closure over runs is a table of a few thousand lines for all of Init;
    a share of declarations would load the pages of its runs and the rules
    of the names those runs can ask for, and a share that answers `unknown
    node` or `unknown constant` is done again with everything, so a
    missing page can only cost time.  This bounds both the memory and the
    time of a load, and is the one I would build first;
  - the environment asked of another sed, as `pre` now does for the
    inductive types: one process holds the rules for all four and answers
    by a pipe for each asker.  That fits the environment (143,000 requests
    in all of Init.Prelude's `check`, two changes of process each) and not
    the nodes (a third of 5 million steps open one);
  - nodes and environment as data in one long buffer needs the engine of
    the paragraph above this one, with an index of keys.
- `pre`: before this night a share of all of Init would have read 300 MB
  of kernel for every step of every chain.  Now each process reads it
  once, and a share reads the rules of the types accepted so far (for
  Init a few MB, a share).  If that grows too heavy, the rules since the
  kernel's sed began, with the kernel read again when they add up to its
  size, is the scheme that was tried above.
- `build`: per node there must be nothing in the shell and no process: of
  the 743 seds of `build` for Init.Prelude, 65 are runs of `lbr` (seven
  processes a run of 1,000 nodes: 6,000 runs and 42,000 processes for
  Init) and 100 are `trie.sed` over pieces.  Runs that grow with the
  export (a fixed number of runs for each share, not 1,000 nodes a run)
  would need `lbr` to find a node by more than three digits.

The scout's build of all of Init on sedes (6.49 million lines, 58,784
declarations, 6.13 million nodes), which came after this list, sets the
order: 2,108 s of processor time and 1,206 s at a load of 30, 16 times
the nodes of the 16th for 40 times its processor time; 81 % of the time
is the shares of `lbr` and 16 % the references of the runs
(`lbredges.sed`); the peak of 4.66 GB is four `gendelta.sed` at once, each
with the 267 MB of pages as its script, and a kernel of `pre` would be
255 MB of script, about 3 GB for one process.  The same 198 declarations
cost 31.1 G instructions under the kernel of the 64th and 32.7 G under
that of the 16th, so `check` pays nothing for the size of the export; its
growth is the heavy declarations alone (2.6 to 7.7 T instructions each).
So for all of Init: (1) `lbr` and the references of its runs, which grow
faster than the export, (2) what is data and is read as a script
(`gendelta.sed` with the pages, the kernel with the pages and the
environment: shares that load what they reach, as above, in `pre` and in
`gendelta` as well as in `check`), (3) the heavy proofs, then the rest of
the table.

**What a heavy declaration of Init does** (measured after the list above, and not to its end).
`Nat.two_pow_succ_sub_succ_div_two._proof_1_1`, one of the six without a
verdict in 120 s on a 16th of Init, traced for 25 to 40 s on sedes.  It
is a proof by `omega`: the kernel reduces `Lean.Omega.LinearCombo.eval`,
`Int.rec`, `Int.add.match_1`, `List.rec`; no literal in it is longer than
two digits, so it is not arithmetic.  The line stays short (median 813
bytes, at most 2,481), with `wh` in front 15 % of the passes through
`:top`, the scanner that puts values in place 13 %, the levels of a
constant put in 11 %.  What grows is the hold space: its part of names is
0.1 to 1.5 MB, 2,300 to 21,800 named values alive at once (a few KB in
Init.Prelude), and every look-up of a named value or of a variable's type
fetches all of it.  A pass through `:top` costs about 120 us of processor
time there (86,000 passes in 12.4 s, of which 2 s are the load).  A
newer sedes, in which a look-up by a backreference on 1 MB went from 7.3 ms
to 55 us by its author's measurement, does the same passes in the same
time (86,318 against 85,873 in 12.4 s): the kernel's look-up is not of
that form.  The time by command (the sedes author's profile of
`Array.extract_append_extract._proof_1_3`, another of the six): 49 % of the
time in regexes is the one `s/{[vxT] [^}]*}//g` of the look-up, which cuts
every entry that was not marked, and about 40 % the rules that mark the
entries whose number ends in the key's two digits; all else is under
12 %.  Both run over all the names once for every look-up.  What the
names hold at a look-up, every 2,100th look-up of the first 45 s:

| look-ups so far | `Nat.two_pow_succ_sub_succ_div_two._proof_1_1`: bytes, values, variables' types, memo of types | `Array.extract_append_extract._proof_1_3` |
|---|---|---|
| 2,100 | 147 KB, 3,363, 6, 315 | 176 KB, 3,617, 20, 531 |
| 6,300 | 422 KB, 9,947, 6, 503 | 454 KB, 10,205, 20, 532 |
| 10,500 | 715 KB, 16,297, 6, 614 | 781 KB, 16,837, 20, 695 |
| 14,700 | 1,013 KB, 22,767, 6, 652 | 1,101 KB, 23,470, 20, 788 |
| 18,900 | 1,330 KB, 29,279, 6, 773 | 1,438 KB, 30,205, 20, 938 |

The named values grow by 1.55 to 1.6 for each look-up and none is dropped
in that time; the memo of types is a thirtieth of the entries.  So the time
of such a declaration grows with the square of its look-ups: this, and not
the size of the export, is the heavy tail.  Of 20,000 values, 27 to 124
can be reached from the line and the stack, and at most 230 more are
mentioned by an entry of the memo or by a variable's type; no value
mentions a later one.  The binder that would close and cut them does not
close while one long reduction runs.

### Named values that nothing reaches are dropped

Built on that (`fast.parts`, `:ggc`): when the counter of names reaches a
number that ends in 000, the kernel keeps only the values that can be
reached.  The roots are the stack, the line and the names without their
values (the types of variables, the memo of types, the marks of binders).
The mentions (`-` and digits) are taken from the front one at a time; a
value that is mentioned and not yet marked is marked, and its text is put
in front to be read too; at the end the unmarked values are cut and the
hold space is written again, the order of what stays unchanged.  It only
deletes: a value dropped by mistake is `unknown variable or named value`,
a rejection (Codex found no way to a wrong verdict and no root left out;
its one finding is the cost, below).

| one declaration of a 16th of Init, sedes, one process | before | after |
|---|---|---|
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 201.8 s, 2,619 G | 39.2 s, 474 G |
| `Array.extract_append_extract._proof_1_3` | no verdict in 900 s | 460.5 s, 5,646 G |

Memory was not measured.  The same declaration with other periods (a
prototype that looked only at one of the two places where names are
given; 1,000 there: 46.8 s): every 50 names 66.4 s, 100 48.2 s, 500
41.4 s, 4,000 76.7 s.  So 1,000 is a fixed number that holds at a quarter
and loses a factor of 1.6 at four times; nothing regulates it.

Init.Prelude through `check`, GNU sed, four processes, two runs each in
turn: 19.9 and 20.6 s (processor time 77.8 and 80.2 s) with it, 20.2 and
20.9 s (78.8 and 81.1 s) without; the same verdicts.  Few declarations
there reach 1,000 names.

What is not solved.  A mention costs one search with a backreference over
the names, also when its value is already marked.  In the heavy
declaration a gc reads 300 to 1,500 mentions, three quarters of them in
the memo of types and only a third to a quarter of them different.  In
sedes such a search is cheap.  In GNU sed it is not: the same declaration
makes 72,570 passes in 60 s with the gc and 69,087 without, so there the
gc costs about what it saves, and a declaration with a large stack and
many names could pay more than it gets (none of the tests does: the
Arena's small tests took 921 s in all with it and 1,021 s without, none
longer by 5 s).  With a gc every 10 names instead of every 1,000 the
exports of the tests and Init.Prelude give the same verdicts on GNU sed
(the tests on BSD sed too); Init.Prelude then takes 137 s of processor
time, which is what a mark costs there.  A budget of mentions after which a gc gives up (the hold space
is whole until the cut) would bound that; the right fix is a mark that
does not search once for every mention.

### The gc falls where its own work says

The gc of the section above ran at every thousandth name: a fixed number,
which held at a quarter and lost a factor of 1.6 at four times.  Three
things were changed, and the number is gone.

**When.**  The line carries `{g N}` behind the universe parameters, and the
gc runs when the counter of names equals N (and when there is no N yet, and
when the counter has grown longer: 8999 is followed by 9000000).  Each
mention the mark reads, found or not, leaves a letter behind the mark `^P`;
at the end N is the counter plus the mentions read plus a hundred, cut to
hundreds, so the test is made only at counters that end in `00`, by one
address without a backreference, as before.  The sum is made on a pattern
space of its own (the counter and the letters; the rest waits in the hold
space), digit by digit, tens carried as another letter.  So a name pays for
less than one search of the mark, whatever the declaration: a gc that had
much to read is followed by a long pause, one that had little by a short
one.  A sum longer than the counter is written `{g x}`, which no counter
equals: the next gc is then the one of the longer counter.

**What the mark reads.**  Before the names are appended the roots are cut
down to their mentions (`s/[^-]*\(-[0-9]*\)/\1/g`): a search no longer passes
over 15 to 50 KB of stack and memo first.

**The memo of types holds no values.**  In the heavy declaration three
quarters of the mentions a gc read stood in the types of the memo, and they
kept three times as many values alive as the stack and the line did (256
against 79 on average).  Of 2,408 hits of the memo there, 2,293 were on
types that mention no value (15 bytes on average: `Nat`, `Prop`), 115 on
the others.  A type that mentions a named value is no longer written to the
memo.  A gc then reads 140 mentions instead of 738.  (The keys of that
declaration's memo mention no value at all; a key that did would still be a
root.)

One declaration each, a 16th of Init, sedes (n24), one process, processor
time and instructions:

| | 853c6cc | now |
|---|---|---|
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 35.7 s, 438 G | 20.0 s, 211 G |
| `BitVec.extractLsb'_append_eq_ite._proof_1_6` | 37.1 s, 445 G | 26.3 s, 281 G |
| `Array.extract_append_extract._proof_1_2` | 93.5 s, 1,055 G | 48.6 s, 533 G |
| `Array.extract_append_extract._proof_1_3` | 410.5 s, 5,231 G | 223.4 s, 2,544 G |
| `Array.extract_append_extract._proof_1_1` | no verdict in 900 s | 531.6 s, 5,774 G |
| `Nat.Internal.Linear.ExprCnstr.denote_toNormPoly` | no verdict in 900 s | no verdict in 900 s |
| `Std.PRange.instLawfulHasSizeNat._proof_2` | 9.7 s, 114 G | 7.1 s, 71 G |
| `Std.Iter.toArray_eq_match_step` | 4.3 s, 50 G | 3.0 s, 31 G |
| `Std.Rxc.Iterator.instFinitenessRelation._proof_1` | 2.6 s, 27 G | 2.8 s, 27 G |

The two numbers that are left, each at a quarter (or a tenth), as it is, and
at four (or ten) times, on the first declaration of the table (sedes) and
on all of Init.Prelude's `check` through one GNU sed (1,838 lines, 1,653.0 G
before the change; the verdicts are the same in every column):

| | sedes, the heavy declaration | GNU sed, Init.Prelude |
|---|---|---|
| mentions read, a quarter of them | 239.9 G | 1,688.1 G |
| mentions read (as it is) | 211.2 G | 1,684.3 G (+1.9 %) |
| four times the mentions read | 218.4 G | 1,678.0 G |
| sixteen times | 333.2 G | |
| plus ten, cut to tens | 220.5 G | 1,843.8 G (+11.5 %) |
| plus a hundred, cut to hundreds (as it is) | 211.2 G | 1,684.3 G |
| plus a thousand, cut to thousands | 230.4 G | 1,659.4 G (+0.4 %) |

The multiple of the mentions holds from a quarter to four times.  The
hundred does not regulate itself: it is what a gc costs when it finds
nothing to do (about fifteen passes over the hold space and the sum),
counted in names, and GNU sed, where a pass costs most, sets it; ten is
too few there, a thousand costs sedes 9 % on the heavy declaration.

Measured and not built:

- A list of the values already marked, looked through before each search
  (a third to a quarter of the mentions are different): 374.5 G against
  211.2 G on sedes.  The look through the list is a search with a
  backreference too.
- A mark without a backreference: the entry found by the last two digits of
  the mention and then two digits at a time, a hundred rules for each step,
  as the look-up of a variable does.  One gc of the heavy declaration (160 KB,
  1,080 mentions): GNU sed 220 G as it is, 93 G so; sedes 1.4 G and 5.6 G;
  BSD sed 151 G and 628 G.  GNU sed pays about 7 instructions a byte for a
  command that passes over the text and about 7,000 for each place where a
  match is tried, a search with a backreference about 1,300 a byte; four
  passes for a mention are not cheap enough there to pay for what the
  other two lose.

What is not solved.  In GNU sed a search of the mark still costs 1,300
instructions a byte (200 M for one mention over 160 KB, where sedes needs
1.3 M): the heavy declarations of Init are not for GNU sed.  What is bounded
now is how often it is paid.  A mark that joins all mentions with the names
in one pass needs them in one order, and sed has no cheap sort.  The memo's
entries without a value are not collected: in the heavy declaration they are
250 entries and 12 KB, more than the values that stay (79, 3 KB), and every
look-up passes over them.

Codex read the change before it was pushed: no way to a wrong verdict (the
gc only deletes, an entry not written is a look-up that misses); its one
finding, a sum that outgrew the counter and was cut to its width, is the
`{g x}` above.

### The first gc waits for the thousandth name; the gc empties the memo of values

The commit before this one cost GNU sed 1.9 % of the instructions of
Init.Prelude's check, and the Arena runs Init.Prelude on GNU sed.  Where it
went (counted over all of the check, 785 gcs):

- 740 of the 785 fall in declarations that never reach a thousand names, 410
  of them are a declaration's first.  Such a gc reads 15 mentions, keeps 8
  values and frees 20, in 1.3 KB of names: it does find garbage (seven tenths
  of the entries), so a rule that skips a gc which "found little" would not
  have skipped these.  On GNU sed it costs about 40 M instructions, fifteen
  searches with a backreference, and what it frees saves less than that in
  a hundred names; on sedes, where a search costs what a pass does, the same
  gc is free.  Nothing the kernel can see tells the two engines apart.
- The rest, 0.7 %, was the memo: a type that mentions a value was not
  written, and the declarations that never have a gc lost its hits for
  nothing.

Two changes.  The memo is written as before, and the gc drops its entries
whose type mentions a value: they are not roots and are not written back
(they are answers that can be found again; the entries without a mention
stay).  Between two gcs the memo has all its hits, and it holds no value
past a gc.  And while a declaration has had no gc, the gc runs only at
counters that end in three zeros, the pace of the kernel before; after the
first one the number in `{g N}` decides as above.

| | 853c6cc | 9339a90 | this |
|---|---|---|---|
| Init.Prelude, check, GNU sed, one process | 1,654.1 G | 1,684.3 G | 1,656.6 G |
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1`, sedes | 438 G | 211.2 G | 213.4 G |
| `BitVec.extractLsb'_append_eq_ite._proof_1_6` | 445 G | 281 G | 282.1 G |
| `Array.extract_append_extract._proof_1_2` | 1,055 G | 533 G | 535.7 G |
| `Std.PRange.instLawfulHasSizeNat._proof_2` | 114 G | 71.4 G | 72.0 G |
| `Std.Iter.toArray_eq_match_step` | 49.7 G | 31.1 G | 30.7 G |
| `Rxc.Iterator.instFinitenessRelation._proof_1` | 27.3 G | 26.6 G | 20.8 G |

(The first row measured twice gives 1,653.0 and 1,654.1 G for 853c6cc, and
1,654.8 and 1,656.6 G for two builds of this rule: what is left is 0.1 %,
about the size of the scatter.  Memory per process is the same in all three
columns, 146 to 170 MB on sedes and 763 MB for all of Init.Prelude in one
GNU process.)

Both numbers at a quarter and at four times, each alone:

| | two_pow | _1_6 | HasSizeNat | toArray | Finiteness | Init.Prelude, GNU |
|---|---|---|---|---|---|---|
| as it is (first at 1,000, plus 100) | 213.3 G | 282.1 G | 72.0 G | 30.6 G | 20.7 G | 1,654.8 G |
| first gc at 300 | 213.2 | 281.6 | 71.8 | 30.5 | 20.6 | 1,668.5 (+0.8 %) |
| first gc at 4,000 | 216.8 | 284.7 | 75.3 | 32.6 | 20.7 | 1,655.6 |
| plus 25 (cut to tens) | 218.1 | 289.0 | 74.1 | 30.9 | 21.2 | 1,660.5 (+0.3 %) |
| plus 400 | 210.6 | 279.3 | 74.2 | 30.0 | 20.0 | 1,649.9 (-0.3 %) |

Nothing moves by more than 7 % on sedes or 0.8 % on GNU sed.  Both stay
fixed numbers, and what they stand for is an engine's property, not the
declaration's: how many passes a search with a backreference is worth (one
on sedes, about 185 on GNU sed).  The thousand is the side of GNU sed, the
hundred the side of sedes.

Tried on the way and dropped:

- The pause as a power of ten carried in the line, ten times longer when a
  gc freed less than a thirtieth of it, ten times shorter when it freed more
  than a third.  GNU sed 1,661.2 G; on sedes one declaration grew to a pause
  of 10,000 after a first gc that freed little and paid 37.1 G for 26.6 G:
  the garbage comes in bursts, and a pause set by the last gc is late for
  them.
- The memo's rule of 9339a90 only once a declaration has had a gc: GNU sed
  1,661.0 G, sedes 8 to 25 % worse (the entries written before the first gc
  stayed roots for good).
- A cheaper cut in the look-up of a named value (everything between the
  marked entries goes in runs, four commands for one that matched once for
  every entry): sedes 211.2 G -> 175.1 G and 31.1 -> 25.8 G, but GNU sed
  +2.0 % on Init.Prelude, where the names are few and three more commands a
  look-up cost more than they save.  Not built, for that loss.

### A 16th of Init on sedes after the two gc commits, and what the two heaviest spend

The first 405,441 lines of Init's export (4,392 declarations), sedes n24,
four workers, a limit of 900 s for a declaration, load 6 to 17:

| stage | wall | CPU (user + system) | peak memory of the tree |
|---|---|---|---|
| build | 19.5 s | 32.2 + 19.4 s | 132 MB |
| pre | 3.5 s | 1.7 + 2.3 s | 663 MB |
| check | 1,068 s | 2,120 + 23 s | 1,154 MB (one process at most 464 MB) |

4,391 accepted, none rejected, one without a verdict in 900 s
(`Nat.Internal.Linear.ExprCnstr.denote_toNormPoly`).  The kernel of the
scout's run (limit 120 s) left six without a verdict.  Without the one that
runs into the limit the check is about 1,220 s of CPU, and three
declarations are two thirds of it:

| declaration | worker seconds |
|---|---|
| `Array.extract_append_extract._proof_1_1` | 529 |
| `Array.extract_append_extract._proof_1_3` | 233 |
| `Array.extract_append_extract._proof_1_2` | 51 |
| `BitVec.extractLsb'_append_eq_ite._proof_1_6` | 27 |
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 21 |
| `Nat.testBit_two_pow_sub_succ._proof_1_3`, `BitVec.getMsbD_ushiftRight._proof_1_4` | 12 each |
| `BitVec.append_assoc` | 10 |
| all 227 that take a second or more | 1,211 |

Sixteen times this slice is some 19,500 s of CPU, against the 1,480 s that
four threads have in the Arena's 370 s: a factor of thirteen, and the
slice is the first sixteenth of the file, not a sample.

The profile of sedes (its build that counts, 200 s of each of the two):

- `_proof_1_1`: 7,929 gcs in 200 s.  The search of the mark is one regex,
  1.29 M calls, 24 % of all the time in regexes; 44 % of the calls are for a
  value already marked and find nothing.  The three commands that take the
  names apart and put them back are another 4.5 %.  The marks and cuts of
  the look-up (regexes without groups, 912 M calls) are 25 %.
- `denote_toNormPoly`: four gcs in 200 s, and the search of the mark is 78 %
  of the time in regexes: 222,164 calls, 73 % of them for a value already
  marked.  The stack is 717 comparisons deep, each level with the same
  mentions again, about 55,000 mentions for a gc to read, in a hold space
  of 2.2 MB.  The gc is not why it has no verdict.  The comparison is of
  two applications of `Poly.cancelAux._f` whose first argument is a
  literal near 1,000,000 that goes down by one a level: both sides are
  unfolded level after level, and the arguments, which differ only in the
  names of values with the same text, are never found equal first.  Lean's
  kernel compares the arguments of two applications of the same constant
  before it unfolds them.  40 % of this declaration's named values have the
  text of another one (24 to 38 % in the other heavy ones).

Two things follow, neither built.  A mention that was read once should not
be searched again: the dedup measured before lost because its own look
through a list is a search with a backreference, and the failing search is
the dear one (it passes over all the names).  And in sedes the search of
the mark runs in the slow class of regexes with a backreference (621 and
15,310 ticks a call, where the anchored ones of the fast class take 16):
once the digits behind the leading `-` are captured, the rest is a search
for a fixed text, `{v -N|`.

### Two texts that differ only in the names of equal values are one term

`Nat.Internal.Linear.ExprCnstr.denote_toNormPoly` had no verdict in 900 s.
Its proof compares `Poly.cancelAux._f FUEL x` with `Poly.cancelAux._f FUEL y`,
FUEL a literal near 1,000,000, where `x` and `y` are two named values with
the same text but for the names in it, and those names again stand for
values with one text: one term, built twice.  The kernel compared the
arguments by reducing them, found the same pair one level down, and went
down a million levels.  Lean's kernel sees at once that the two terms are
the same.

Now, where two applications of one constant are about to be compared
argument by argument, the texts are compared first (`sy`): they are equal
if they are one text, or part only at the names of two values whose texts
are equal in the same sense.  Nothing is reduced.  If it fails the
comparison goes on as before.  A value is written once and never changed,
and one text means one term, so this is sound; the rule is general, it
names no definition.  Two terms built apart with much sharing are walked
as trees, which can be far longer than they are: the attempt carries a
credit, the first text once more, and every pair of values it fetches takes
a character of it.  In the fast layout the attempt is one frame (credit,
texts, pairs still to do), because only a window of frames is in the
pattern space, and it is made only when one test says the texts do part at
a name.

| | e591640 | this |
|---|---|---|
| `denote_toNormPoly`, sedes | no verdict in 900 s | accepted, 0.35 s, 3.4 G, 146 MB |
| the same, GNU sed / BSD sed | | accepted (85 G / 221 G with an earlier form) |
| `Std.Iter.toArray_eq_match_step`, sedes | 30.7 G | 11.8 G |
| the other heavy declarations of the 16th of Init | 213.4, 282.1, 535.7, 72.0, 20.8 G | 213.5, 282.1, 535.8, 72.1, 20.7 G |
| Init.Prelude, check, GNU sed, one process | 1,654.0 G | 1,664.7 G (+0.65 %) |
| a 16th of Init, sedes, four workers | 4,391 accepted, one without a verdict | 4,392 accepted; check 603 s wall, 1,319 s CPU, peak 920 MB |

The loss on GNU sed is known and taken: on Init.Prelude the attempt is made
1,160 times and fails 564 times, and every step is two or three searches
with a backreference, half a million instructions each there.  Tried and
dropped for it: the comparison on a pattern space cut down to the two
texts (+2.0 %, the cutting costs more than the searches), and the attempt
only in declarations that have had a gc (the long descent then begins
before the first gc and is never caught; with a second hook at `eq`,
+1.0 %).

The credit at other sizes (as built it is the first text; the two texts
together a quarter and four times were measured):

| credit | `denote_toNormPoly` | `toArray_eq_match_step` | Init.Prelude, GNU sed | a 16th of Init, check CPU |
|---|---|---|---|---|
| half of it | 3.4 G | 11.8 G | 1,665.2 G | 1,331 s, 4,392 accepted |
| as it is | 3.4 G | 11.8 G | 1,664.7 G | 1,319 s, 4,392 accepted |
| eight times | 3.4 G | 12.4 G | 1,670.5 G | 1,333 s, 4,392 accepted |

The heaviest two of the slice do not gain: `Array.extract_append_extract`'s
`_proof_1_1` and `_proof_1_3` are about 530 s and 230 s as before.

### What the two heaviest do (sedes n28): the same values under new names, and half the names are a variable's closure

Measured, nothing built.  `Array.extract_append_extract`'s `_proof_1_1` and
`_proof_1_3` (425 s and 186 s of the slice's 1,319 s) on the counting build
of sedes, 250 s each; the two profiles have one shape:

| share of the time in regexes | `_proof_1_1` | `_proof_1_3` |
|---|---|---|
| the cut of a look-up, `s/{[vxT] [^}]*}//g` (a thousand million matches; 500 entries, 18 to 21 KB a look-up) | 27.2 % | 27.4 % |
| the gc: the two searches of the mark and the three commands that take the names apart (12,868 and 9,439 gcs in the 250 s, about one every 200 names) | 21.0 % | 21.1 % |
| everything else, no regex above 2 % | 52 % | 52 % |

Equality is not where the time goes.  A slice of every step in the middle
of `_proof_1_3` (18,834 steps while a thousand names are given): `wh` 31 %,
the scanner 17 %, `en` 9 %, `ex` and its return 9 %, the levels 3 %;
`ld` is 100 steps, `eQ` 24, and no `lF`.  The first 20 s (the types) do
compare much, and there one pair comes thousands of times
(`eq|[:12\:u\:0=$:14465 |$:14465` 3,097 times), but that is not the tail.
So the text rule at more equality points (`eq`, `eQ`) has nothing to gain
on these two, and was not built.

What the reduction does, from a trace of every naming and every look-up of
`_proof_1_3` (whole run).  A name's text is made canonical by writing each
name in it as the canonical text it stands for:

| | count |
|---|---|
| values named | 2,169,299 |
| different texts as written | 1,464,482 |
| different canonical texts | 28,752 (98.7 % of the names repeat an earlier one) |
| look-ups of a named value | 1,349,232, of 1,234,518 different names |
| different (canonical value, asker) | 16,547 |
| a canonical request asked 1,024 times or more | 68 % of the look-ups |

A new canonical text is 4.5 % of the names in the first tenth of the run
and under 1 % in the last five.  So the kernel reduces the same 16,500
terms eighty times over, each time under new names: every value is by
name, nothing a `wh` finds is kept, and Lean's kernel has its cache of
whnf by the term.  This is the factor that is missing, and it is the same
finding as `denote_toNormPoly`'s, in reduction instead of equality.

Two prototypes on the built kernel (`sedno-hunt/gc2/p9/proto.py`, sedes
only, gated on a declaration that has had a gc):

- one name for one text (at a naming the names are searched for the same
  text), and a name's value replaced by what `wh` found for it.  Unsound as
  it stands and slower: a value made while `-N` is reduced can have the
  text `-N` had and so take its name, and then `-N`'s new value mentions
  `-N`.  What `wh` found must be a second entry beside the value, never
  the value.  And the frame that waits to write it turns the chain of
  names (`-N` is `[:1=-M `, `-M` is `[:1=-K `, ...) from a loop into a
  stack: 18,000 frames deep in `Nat.two_pow_succ_sub_succ_div_two._proof_1_1`.
  One name for one text alone: 11.0 -> 6.8 G on `toArray_eq_match_step`,
  176.8 -> 223.5 G on `two_pow` (the search costs more than the names it
  saves; the gc drops a value between two uses and the name is made again).
- **a closure of a bound variable written as its value.**  A node that is a
  bound variable (`=B01`: 60 nodes of the 375,000 of the slice, one for
  each index) opens to its one value, so the token `[:1\:u\:0=X ` is `X`
  wherever it stands.  The kernel does not know that until it opens the
  token: it names the closure when it is an argument of a definition, looks
  the name up, opens it and looks up the next.  Of the 2,169,299 values
  named, 1,151,843 are such closures (800,189 of them of another name), and
  5 % of the steps of the slice are a `wh` whose head is one.  Prototype:
  one substitution over the line at four labels, the 60 nodes as an
  alternation (not POSIX; values that begin with `#` left alone):

| sedes n28, one process | main | prototype |
|---|---|---|
| `Array.extract_append_extract._proof_1_1` | 424.7 s, 4,586 G | 267.4 s, 2,688 G (-41 %) |
| `Array.extract_append_extract._proof_1_3` | 185.8 s, 1,995 G | 111.1 s, 1,120 G (-44 %) |
| `Array.extract_append_extract._proof_1_2` | 42 s | 25.7 s, 252.5 G |
| `BitVec.extractLsb'_append_eq_ite._proof_1_6` | 21.8 s, 227.8 G | 14.8 s, 141.5 G (-38 %) |
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 17.7 s, 176.8 G | 11.9 s, 113.0 G (-36 %) |
| `Std.Iter.toArray_eq_match_step` | 1.1 s, 11.0 G | 0.9 s, 9.0 G |

  The same verdicts, 143 to 167 MB as before.  The prototype pays a
  regex of 60 alternatives on every step and still gains; GNU sed and
  Init.Prelude were not measured with it (the alternation is the wrong form
  there).  The place for it is the page: a child that is a bound variable
  written so that the masks put the value there and no closure (a mask
  code that gives the value without `[:N`, for the run layout too), which
  costs a step nothing.  `gennodes.sed` sees a child only as `$:7{oi}`, so
  it needs to be told which nodes are bound variables (one pass over the
  nodes gives the 60 numbers; `lbr` has the children's lines when it
  writes a mask).  To settle before it is built: a value that is `#`
  (a variable still bound) is given by `ex` as it stands, so the scanner
  must take the bare `#` there as it takes the closure; and the memo of
  types is keyed by the token, so its keys change with it.

What follows for the factor of eight to nine.  The closures of variables
are a factor of 1.7.  The rest is the eighty-fold repetition, and it needs
both a name that is the same for the same value and an answer of `wh` kept
beside it, with a gc that keeps the answers of live names: every look-up
passes over all the names, so 28,752 entries kept for the whole run
(2 MB) would cost more than they save, and what a gc drops is asked
again.  With the closures of variables gone the texts of values are nearer
to canonical (the commonest repeated texts are those closures), which is
the first thing to measure again.

### A child that is a bound variable is written as its value

Built from the finding above.  A node that is a bound variable opens to
its one value, so a closure of it says nothing its value does not.  Now
the page of the parent says so: `build` notes the nodes that are a bound
variable (one for each index met: 48 in Init.Prelude, 60 in the 16th of
Init; `sedno-export` writes one rule for each, read before `gennodes.sed`),
and a child that is one of them is written `[:7^Y^X02` in place of
`[:7^Q00^X02` (`^Y`: 0x19).  When the page is opened the rule of the place
(`^X02`, as before) puts the value there, and two rules that know no count
finish it: a value that is not `#` stands there by itself, token and all
(`[:7^Y=-55 ` becomes `-55 `); a value that is `#`, a variable still bound,
keeps its closure and gets the levels (`[:7\:u=#`), which is what was
there before.  So the scanner and the lifting of loose variables (`^F`)
see what they saw: only a value that needs neither is written bare, and
the body of a binder that is a variable from outside (`fun _ => y`) is
folded the same way, `^F` going with it.  A body that is its own variable
(`^R01`), a mask of a hundred places or more and the general loop of the
run layout are as they were.  Both layouts have the two rules (the run
layout for `pre`), there is no new rule by count, and no threshold.

What it is not: no value is looked at, no definition is named, and nothing
is decided by it.  The kernel wrote the same value in the same place one
step later, when it opened the closure; 21,096 children in the pages of
Init.Prelude are folded so (643 of them bodies).  The
verdicts are the same line for line (Init.Prelude, md5 of the sorted
verdicts as before; the 16th of Init, 4,392 accepted).

| one process | main (dad9da6) | this | the prototype |
|---|---|---|---|
| Init.Prelude, check, GNU sed | 1,664.0 G, 129 to 134 s | 1,095.6 G (-34.2 %), 85 to 88 s | |
| `Array.extract_append_extract._proof_1_1`, sedes n28 | 4,586 G, 424.7 s, 163 MB | 2,516 G (-45 %), 243.7 s, 164 MB | 2,688 G |
| `Array.extract_append_extract._proof_1_3` | 1,995 G, 185.8 s, 164 MB | 1,053 G (-47 %), 102.6 s, 169 MB | 1,120 G |
| `Array.extract_append_extract._proof_1_2` | 42 s | 236.9 G, 23.5 s, 166 MB | 252.5 G |
| `BitVec.extractLsb'_append_eq_ite._proof_1_6` | 227.8 G, 21.8 s | 131.2 G (-42 %), 13.6 s, 163 MB | 141.5 G |
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 176.8 G, 17.7 s | 105.7 G (-40 %), 11.3 s, 162 MB | 113.0 G |
| `Std.Iter.toArray_eq_match_step` | 11.0 G | 8.3 G, 145 MB | 9.0 G |
| `ExprCnstr.denote_toNormPoly` | 3.4 G | 2.9 G, 146 MB | |

| four workers | main | this |
|---|---|---|
| a 16th of Init, sedes n28, `check` (the same hour, load 4 to 7) | 418.7 s, 986.1 s of CPU, 1,069 MB at the peak of the four, 325 MB the largest | 255.9 s, 636.7 s of CPU (-35 %), 1,063 MB, 308 MB |
| `bin/arena-run` of Init.Prelude, GNU sed (three runs each, in turn, load 10) | 32.6, 33.5, 33.1 s; 110 to 113 s of CPU; 578 to 590 MB the largest process | 27.0, 26.9, 27.2 s; 88 s of CPU; 562 to 567 MB |

The cost in `build`: the pass of `gennodes.sed` over Init.Prelude's nodes
is 16.0 G with the 48 rules before it and 15.4 G without (GNU sed), of a
`build` of about 28 s of CPU; the pages are 0.4 % longer (`^Y^X01` for
`^Q01`).

Tried first and dropped: a rule for each place 01 to 99 that does the
place and the folding in one substitution.  1,092.5 G on Init.Prelude
against 1,095.6 G, for 800 lines more of kernel in every process.

Codex read the change before it was pushed: no way to a wrong verdict, and
one case where the set of exports taken had changed.  The body of a binder
with a mask of exactly a hundred places lost its first place before the
places were counted, and was folded where it had stayed in the general
form (which the fast layout declines).  Now a marked body of a hundred
places or more is given back to the old form before anything else.

One run of the 16th of Init stood still: a worker's sedes at 0 % of CPU on
`Std.IterM.toArray.go_eq` (0.2 s by itself), every other verdict written.
The same six lines given to one sedes from a file are accepted, the next
whole run was complete, and so was main's; it was not found again.

### A sed that stands still is started again; the gate only where it pays

**The run that stood still.**  The guess was the `D` of `:split`: on a
pattern space without a newline `D` is `d`, the next line is read and
nothing is printed, which is a sed at 0 % of CPU and a worker that waits.
It cannot be that.  The kernel has two `D`s.  The one of `:split` comes
after `H`, `G` and one `s/\n//`: `H` puts a newline into the hold space,
`G` brings it back behind another, one is taken away, one is left,
whatever the line holds.  The other is `/\n/D`.  Nothing else reads a
line or drops one (no `d`, `n`, `N`, `q`).  And the kernel starts every
line with the hold space written anew, so a verdict is a function of its
line: a line that stood still by the rules would stand still in every
run, and six whole runs after it were complete.  The worker's own
exchange (the turn, the two pipes, a line at a time) was run 500 times on
each of sedes n28, sedes n29, GNU sed and BSD sed with a kernel of one
rule, 4,194 lines a run, 8.4 million exchanges in all: every line got its
verdict, once.  So what stood was outside the rules and outside the
shell: one sedes process, once, not found again.

What the worker does about it now: a sed that owes a verdict and has used
no processor time at all for `STILL` seconds (20; read from `/proc`, else
from `ps`) is not working, it waits.  It is ended and its line is given
once more to a new sed, the same kernel on the same line; if that one
stands still too the line gets `TIMEOUT: the sed stood still`, which
`bin/arena-run` declines.  A sed that works, however long, uses time and
is never taken for one that stands (the Arena's `LIMIT` stays 100,000 s).
`bin/arena-run` says how many seds it started again, with any verdict.
`test-export.sh` has both cases, with a sed that swallows one line.
Before this the one line that stood would have cost the Arena test its
whole time limit.

**The gate.**  `gate.sed` puts the pattern of a rule with a back-reference
in front of it as an address, the back-reference read as any text.  That
was for a sed whose only matcher for such a pattern is the slow one.  GNU
sed (4.10) and sedes run a fast matcher over such a pattern first by
themselves, which is the same test, so the address is matched twice
there.  By rule (GNU sed with the profile of `dev/sedprof.patch`,
Init.Prelude): the 104 gated rules take 9.19 s of 46.9 s with the
addresses and 7.84 s without; no rule is faster with its address (the
best by 0.003 s).  Measured, one process, the same verdicts everywhere:

| | with the gate | without |
|---|---|---|
| GNU sed, Init.Prelude, `check` | 500.2 G, 48.1 s, 724 MB | 488.4 G (-2.4 %), 45.5 s, 716 MB |
| GNU sed, the 150 heaviest of it | 210.6 G | 205.9 G (-2.2 %) |
| GNU sed without the flag M, the same | 222.1 G | 217.0 G (-2.3 %) |
| BSD sed, the 150 heaviest | 1,221.6 G, 67.1 s, 100 MB | 1,250.5 G (+2.4 %), 68.6 s, 99 MB |
| BSD sed, the 500 lightest | 84.8 G | 87.8 G (+3.5 %) |
| BSD sed, `test.sh` (`./sedno`) | 49.4 s of CPU | 48.6 s |
| sedes n29, `Array.extract_append_extract._proof_1_1` | 2,515.1 G, 255.8 s, 164 MB | 2,417.3 G (-3.9 %), 250.4 s, 165 MB |
| sedes n29, `_proof_1_3` | 1,052.9 G, 109.4 s, 163 MB | 1,009.8 G (-4.1 %), 106.0 s, 163 MB |
| sedes n29, `_proof_1_2` | 236.9 G, 162 MB | 228.6 G (-3.5 %), 160 MB |
| sedes n29, three of the middle | 248.7 G, 170 MB | 240.9 G (-3.1 %), 170 MB |

(The 6.6 % that the sedes profile showed for `_proof_1_3` was on the
kernel before the closures were folded: 1,997.5 against 1,865.8 G.  Three
quarters of what is left is one address, that of the gc's rule for a
mention, which hardly ever fails: without it alone `_proof_1_3` is
1,018.7 G.)  So the gate pays on BSD sed only, 2 to 3.5 % of `check`, and
costs 2.4 % on GNU sed and 3 to 4 % on sedes.  A form that loses nowhere
was not found: an address that fails costs these two nothing, one that
passes is their own first step again, and which it will be is not in the
rule's text.  Now `sedno` and `sedno-export` leave the addresses out when
`$SED --version` names GNU sed or sedes, and keep them for every other
sed (BSD sed's kernel is byte for byte what it was); `GATE=yes` and
`GATE=no` choose by hand.  The rules are the same with and without: the
address can only be weaker than its rule.

| four workers, in turn | main (f5ca9a6) | this |
|---|---|---|
| `bin/arena-run` of Init.Prelude, GNU sed (three each) | 32.4, 33.2, 32.3 s; 106.8, 109.0, 106.5 s of CPU; 564 to 570 MB the largest process | 32.0, 32.5, 31.9 s; 105.5, 107.8, 105.4 s; 556 to 565 MB |
| the same, sedes n29 | 8.5, 8.5, 8.7 s; 23.1 to 23.6 s of CPU; 103 to 106 MB | 8.6, 8.5, 8.5 s; 23.2 to 23.6 s; 104 to 105 MB |
| a 16th of Init, sedes n29, `check` (the quiet pair) | 245.9 s, 621.6 s of CPU, 293 MB the largest | 236.7 s (-3.7 %), 603.4 s (-2.9 %), 293 MB |

**Which number is Init.Prelude's `check` on one GNU sed.**  The figures
of 1,653.0 to 1,843.8 G in the sections on the gc and 1,664.0 and
1,095.6 G in the section above were measured by a script that did not set
`LC_ALL`: GNU sed ran in the shell's locale, `pl_PL.UTF-8`, where its
matcher reads the line as multibyte text.  `sedno` and `sedno-export` set
`LC_ALL=C`, and so did the measurement of 499.3 G first written here.  The
same kernel and the same lines, both ways, measured again (one GNU sed
4.10, `-f kernelf par.tasks`, the same verdicts, md5 893027b0, in all
rows):

| the kernel | `LC_ALL=C` | `pl_PL.UTF-8` |
|---|---|---|
| f5ca9a6, with the gate (`kernelf` of the section above, md5 8738b0fd) | 526.1 to 527.1 G, 46 to 49 s, 737 MB (three runs) | 1,118.2 G, 85 s, 775 MB |
| this commit, without the gate | 487.6 G, 45 s, 715 MB (twice the same) | 1,003.1 G, 80 s, 752 MB |

So the 1,095.6 G was this locale, not the kernel; the ratios between the
columns of those tables stand, since both sides were measured the same
way, but every absolute GNU figure there is about twice what a run of
Sedno costs.  The baseline from here on: **487.6 G, 45 s, 715 MB** for
Init.Prelude's `check` on one GNU sed at 8acad29.  The 499.3 G (and the
500.2 G with the gate in the table) was not got again: the same file gives
526 to 527 G now, so with the gate GNU sed pays 8 %, not 2.4 %; the
decision above only gains by it.  sedes does not depend on the locale
(`Std.Iter.toArray_eq_match_step`: 8.15 and 8.16 G), so no sedes figure
moves.

Codex read the change twice: no way to a wrong verdict or to a verdict on
the wrong line.  What it found and what was done: with both limits at
their defaults the old limit came first (`STILL` is 20 now, under the
30 of `LIMIT`); a verdict that came as the sed was ended could leave the
mark for the next line (the watch now writes the number of verdicts it
saw, and the mark counts for the line the worker waits for only if the
worker has written as many); the test depended on which sed started
first (it asks whether one has been started again); the line that reads
`/proc` was not what every shell reads the same way (rewritten, tried
with a made-up `/proc` in sh, dash, bash and ksh).  One thing stays as a
rule: `$SED` is the sed itself or a script that ends in `exec` of it,
since the process the worker starts is the one it watches and ends.

### No gate for any sed; four steps the kernel stops taking

**The gate is gone.**  Every sed now gets the kernel as `dispatch` wrote
it: `sedno` and `sedno-export` no longer ask the engine for its name and
`gate.sed` is removed.  The gate paid on BSD sed only (see the section
above) and costs that sed 2.6 % alone; the four steps below give it back
there and more, and no engine needs a switch of its own.

**Four steps that were work for nothing** (chosen by the per-command
profile of sedes on `_proof_1_3`; tried first on the built kernel of a
16th of Init, then written into `fast.parts` and `dispatch`):

1. The gc's cut of the hold space (`s/^P\n[^^B]*\(^B[^^B]*\)\n{U .*$/^P\1/`,
   2.3 % of `_proof_1_3` on sedes) is two deletions without a group: what
   stands between `^P` and `^B`, then the line at the end
   (`\n{U ` with no `^B` or `^P` behind it).  The text after the cut was
   written out at every cut on three declarations, both ways: the same
   bytes (907, 6,820 and the cuts of `toArray_eq_match_step`).
2. The counter's step after a name (`:nci`) searched the whole line once
   for each digit it was not, 13 unanchored substitutions.  Now addresses
   that read only the head of the line (`/^[^~]*[0-7]i~/`, a tree of three
   levels) choose the one substitution that does it; a 9, or an 8 that
   makes the number longer, goes to the old routine.
3. `:top` no longer tests for too many frames (16).  A line with more
   frames than that goes on as it is; the rules that add frames still test
   for too many.  No rule reads more than four frames, and fewer frames than
   a rule looks at is the one thing that can change what the kernel does
   ("A rule goes straight to the list of the frame it leaves"); the test of
   `dev/window.sh` is that lower bound.
4. A node found on its page jumps past the test for an unknown node
   (`/^S[0-9]/`, 3.1 million times on `_proof_1_3`); only a line that went
   through the pages without a hit reaches it.

One process, the same verdicts in every row (each step alone in the
prototype: sedes `_proof_1_3` -2.6, -3.3, -1.2, -0.9 %):

| | main (a8d72e8) | this |
|---|---|---|
| sedes n35, `_proof_1_3` | 818.4 G, 79.2 s, 160 MB | 752.0 G (-8.1 %), 72.0 s, 161 MB |
| sedes n35, `Nat.two_pow_succ_sub_succ_div_two._proof_1_1` | 86.3 G, 8.6 s, 156 MB | 80.3 G (-6.9 %), 8.0 s, 156 MB |
| sedes n35, `Std.Iter.toArray_eq_match_step` | 7.29 G | 6.95 G (-4.6 %) |
| GNU sed, Init.Prelude `check` | 487.7 G, 43.8 s, 715 MB | 484.5 G (-0.7 %), 42.7 s, 716 MB |
| GNU sed without the flag M, the same | 514.8 G, 47.7 s | 511.1 G (-0.7 %), 47.4 s |
| BSD sed, Init.Prelude `check` (main with the gate; without it 2,888.1 G) | 2,813.6 G, 152.5 s, 100 MB | 2,773.5 G (-1.4 %), 148.2 s, 99 MB |
| BSD sed, the 150 heaviest (main with the gate; without it 1,250.3 G) | 1,221.4 G, 66.3 s | 1,209.7 G (-1.0 %), 63.9 s |
| a 16th of Init, sedes n35, `check`, 4 workers | 192.6 s, 494.3 s of CPU, 281 MB | 174.0 s (-9.7 %), 452.2 s (-8.5 %), 278 MB |

The gates: the Arena's small tests 191 right, one declined, one without a
verdict on GNU sed with and without `M` and on BSD sed; Init.Prelude 1,965
of 1,965 (md5 of the sorted verdicts 50a5208e); `test.sh` 375 and
`test-export.sh` 136 passed on both seds; the relative build the same
files.  Codex read the diff: no way to another verdict found.

GNU sed gains little: its matcher already fails an unanchored search fast,
and it has no group to pay for in the cut.  sedes paid for each of the
four.

### The environment trie splits its big blocks by the first character

The environment trie finds a name by its last three characters (the classes
of byte value mod 10).  Whole families of names end the same way (`.rec`,
`.casesOn`, `.match_1`, `.mk`), so a few blocks held hundreds of rules: on
`Nat.two_pow_succ_sub_succ_div_two._proof_1_1` a lookup met a block of 172
rules on average (weighted by the lookups) and its hit at rule 46.  Now
`mkenv` counts the rules of each block and splits a block that holds more
than sqrt R of them (R: all keyed rules) once more by the class of the
name's first character, `/^en|[class]/{` (`/^[^~]*~en|[class]/{` in
`check`, the first frame only).  No number is chosen by hand: sqrt R is
where a table of two levels has as many blocks as rules in a block; the
16th of Init splits 14 of 342 blocks, Init.Prelude 12 of 246, all of Init
67 of 639.  Two more cuts go with it, both of addresses that test nothing
their contents do not test: an address whose block holds one thing (one
rule, or one block) is left out, and so is the root `/^[^;]*;/{` (every
rule asks for the `;` behind the name).  An address that is left out goes
with its closing brace (`envaddr.sed` keeps a stack of k and d in the hold
space).  A trie with no block to split is then main's trie less the root
and the addresses over one thing.

Why not more: every address is a regex that each sed holds.  Splitting
every block by the first two characters (the prototype) cost GNU sed
+1.2 % memory and BSD sed +1.5 %, and sedes paid +0.05..0.13 % of
instructions; splitting by one character above sqrt R, with the addresses
over one thing gone, holds about as many regexes as main (479 against 438
on the 16th of Init) and loses nowhere.  An address with no regex (`{`) is
not free either: three of them per small block cost sedes 0.03 %, which is
why the levels that test nothing are dropped and not written as `{`.

Measured on the 16th of Init (`_proof_1_1` of `two_pow`, `_proof_1_3` of
`Array.extract_append_extract`, `Std.Iter.toArray_eq_match_step`) and on
Init.Prelude, one process each, load 3 to 5 (wall times are
approximate); the same verdicts in every row:

| | main (94ae656) | this |
|---|---|---|
| sedes n36, `_proof_1_3` | 721.8 G, 69.8 s, 160 MB | 719.0 G (-0.4 %), 69.0 s, 158 MB |
| sedes n36, `two_pow` | 77.28 G, 7.7 s, 156 MB | 77.01 G (-0.3 %), 7.5 s, 152 MB |
| sedes n36, `toArray` | 6.89 G, 139 MB | 6.84 G (-0.7 %), 138 MB |
| GNU sed, `_proof_1_3` | 31,455 G, 2,245 s, 812 MB | 30,900 G (-1.8 %), 2,117 s, 810 MB |
| GNU sed, `two_pow` | 2,303 G, 162 s, 754 MB | 2,242 G (-2.6 %), 156..162 s, 752 MB |
| GNU sed, `toArray` | 97.3 G, 7.9 s, 646 MB | 96.9 G (-0.4 %), 7.7 s, 643 MB |
| GNU sed, Init.Prelude `check` | 484.6 G, 43..48 s, 733 MB | 481.2 G (-0.7 %), 44..45 s, 728 MB |
| GNU sed without M, `_proof_1_3` | 31,856 G, 2,251 s, 826 MB | 31,299 G (-1.7 %), 2,157 s, 819 MB |
| GNU sed without M, `two_pow` | 2,348 G, 166 s, 764 MB | 2,287 G (-2.6 %), 159..166 s, 762 MB |
| GNU sed without M, Init.Prelude | 511.6 G, 46..49 s, 746 MB | 508.2 G (-0.7 %), 46..49 s, 741 MB |
| BSD sed, `two_pow` | 13,218 G, 675 s, 209.3 MB | 11,497 G (-13.0 %), 594 s, 209.2 MB |
| BSD sed, `toArray` | 647.6 G, 33 s, 208.9..209.0 MB | 640.9 G (-1.0 %), 32..33 s, 208.9..209.0 MB |
| BSD sed, the 150 heaviest of Init.Prelude | 1,209.7 G, 62..64 s, 101.6 MB | 1,174.2 G (-2.9 %), 62 s, 101.5..101.6 MB |
| a 16th of Init, sedes n36, `check`, 4 workers | 171.1 s, 435.9 s of CPU, 969 MB | 165.1 s, 429.3 s of CPU, 948 MB |

(BSD sed's peak memory moves by some 0.2 MB from run to run of the same
kernel: main 209.30 MB and this 209.10..209.49 MB on `two_pow`.)

The bound at sqrt R / 4 and 4 sqrt R (the same code, the bound changed):
at sqrt R / 4 a little more is gained (sedes `two_pow` -0.5 %, GNU sed
-2.8 %, BSD sed -13.4 %) but BSD sed holds 0.1..0.2 MB more; at 4 sqrt R
the 16th of Init splits one block, and of the gain on `two_pow` (GNU sed,
BSD sed) nearly nothing is left (-0.1 %).  So the gain is not flat in the
bound: sqrt R is the largest of the three that loses nowhere.

The gates: the Arena's small tests 191 right, one declined, one without a
verdict on GNU sed with and without `M` and on BSD sed; Init.Prelude 1,965
of 1,965 (md5 of the sorted verdicts 50a5208e) with and without `M`;
`test.sh` 375 and `test-export.sh` 136 passed on both seds; the relative
build the same files; GNU and BSD sed build the same trie for all of
Init.  Codex read the diff: with two `~en|` on one line an unanchored test
of the first character could enter the block of the second name first;
the test is anchored to the first frame now (the tests of the last
characters already were, by `^[^;]*`).  Of 2,279 lookups taken from the
runs, every one got the same answer.  (The row of the 16th of Init is the
run before that anchor; after it the gates and the 16th ran again: the same
verdicts, 4,392 accepted, at a load of 6 to 8.)

### build and pre start fewer processes

On macOS each process costs some 3.3 ms of wall time to start (a fork
alone 0.6 ms), and on Init.Prelude `build` started 1,624 processes (744 of
them sed) and `pre` 807: with sedes most of the wall time of the two was
starting processes.  Where the time went (a trace of every sed, sedes,
Init.Prelude): `build` the front ~1.0 s, the edges of lbr 0.35 s, the
shares of lbr 1.9 s, the pages 0.7 s, gendelta 0.6 s; `pre` setup and
mkenv 0.4 s, the rounds of shares 2.55 s (each share ended some 7
processes one after another), the end 0.85 s.  Nothing in the kernel
changed; the same files come out, cut and glued by fewer processes:

- lbr: a run's rules of its thousands, of its ten and of its own (own.sed, a
  sed for the thousands, a `case`) are one file written by one generated
  sed (mid.sed), for the runs of the shares in the same `xargs` pass that
  writes their edges (each `sh` of it a quarter of the runs: 4 groups were
  faster than 1, 16 or 64); the pages are `join -o` to a file and trie.sed
  on two files (no sed between); lbr.sed prints its records already with
  the eight digits in front, so `sed -n '/^[0-9]/p'` of the run's output is
  all recs needs (was `tee | sed`); each run of a share's own has a file of
  its own, and nodes.lbr is those files in order.
- the closure of a share's needs: a round is `join -o 2.2 | sort -u - need`
  and `comm -13` (was join, cut, sort, comm, sort -m and two mv).
- the tries written in pieces are glued by one sed (glue.sed, a marker line
  between files says how) instead of `sed 2q` and `sed 1,2d | sed '$!N..'`
  per piece.
- pre: a share writes "verdict, line" itself (was `paste`) and its own
  .rej, .e and .done (was appends to common files); the lines to try are
  cut into the shares by one sed, ranges with `w` (was wc, split and a mv
  per share), into runs of lines that follow one another as `split -l`
  cut them (dealing them round robin made some 70 shares instead of 50, and
  each share's sed reads the environment again: GNU sed +20 % on pre);
  the environment a share sees is copied once per generation, in the
  background, not once per share; the result sed pipes its entries straight
  into genenv.sed; the ids of the shares are shell variables (was a file
  each).

Two things that looked cheaper and were not.  A sed can write the records
itself with `w`, which saves the `tee`; but BSD sed writes every line of
`w` with write calls of its own: 200,000 lines take 7.1 s (5.2 s in the
system) against 0.01..0.04 s on GNU sed and sedes, and build on BSD sed
was 2..3 s slower.  So nothing writes many lines with `w`: the records are
printed.  And one sed with `w` cutting lbr.sed (or the kernel) at its marks
does not test the address of line 1 as `/MARK/q` does (Codex): those cuts
stay the separate seds they were.

Processes on Init.Prelude (sedes, the same with the other seds):

| | d89ae50 | this |
|---|---|---|
| `build` | 1,624 (sed 744) | 1,008 (sed 495) |
| `pre` | 807 (sed 289) | 473 (sed 307) |
| `check` | unchanged | |

Init.Prelude, 4 processes, pairs of d89ae50 and this run one after the
other (sedes 4 pairs, GNU and BSD sed 3), medians of wall, user and system
time and peak memory, at a load of 12 to 21 (another agent's benchmarks);
the same 1,949 verdicts in every run, `check` unchanged:

| | d89ae50 | this |
|---|---|---|
| sedes `build` | 5.49 s, 4.72 + 5.04 s CPU, 30 MB | 4.08 s (-26 %), 4.20 + 3.53 s, 30 MB |
| sedes `pre` | 3.34 s, 0.98 + 2.07 s, 7 MB | 2.34 s (-30 %), 0.80 + 1.52 s, 7 MB |
| GNU sed `build` | 9.98 s, 22.27 + 5.76 s, 174 MB | 9.54 s (-4 %), 22.66 + 4.09 s, 174 MB |
| GNU sed `pre` | 5.94 s, 2.57 + 2.30 s, 16 MB | 5.98 s, 2.76 + 1.73 s, 16 MB |
| BSD sed `build` | 13.20 s, 26.64 + 5.99 s, 22 MB | 11.88 s (-10 %), 26.93 + 4.44 s, 22 MB |
| BSD sed `pre` | 10.10 s, 2.22 + 2.32 s, 5 MB | 10.12 s, 2.23 + 1.75 s, 5 MB |

(Cycles: /usr/bin/time counts those of the first process only, here the
shell; user + system time stands for them.)

### Sedno 2.2.0

What is new since 2.1.0: a child that is a bound variable is written as
its value; a sed that stands still is started again (and `bin/arena-run`
says so); no address gate for any sed; four steps the kernel no longer
takes; the environment trie splits its big blocks by the first character;
`build` and `pre` start fewer processes; under dash (/bin/sh on Debian
and Ubuntu) the trie's last rule is written as it is (main since d89ae50
rejected Init.Prelude on Linux; 2.1.0 did not have the rule).  On the
Arena it runs on sedes 0.4.0 (was 0.3.0).

The Arena's `init-prelude` export through `bin/arena-run FILE 4`, as the
Arena runs it: 2.1.0 on sedes 0.3.0 and 2.2.0 on sedes 0.4.0 (834af2e:
on macOS the fix for dash leaves the same files), three pairs
one after the other, medians (`nice -n 19`, M2, load 3 to 8).  Cycles and
instructions are those of every sed process, summed (each sed run under a
wrapper that reads its rusage); CPU is user + system of the whole tree;
memory is the peak of the tree's summed footprint, sampled every 0.2 s.
The same 1,965 declarations accepted in every run:

| | 2.1.0, sedes 0.3.0 | 2.2.0, sedes 0.4.0 |
|---|---|---|
| wall | 12.5 s (12.3 to 13.5) | 9.6 s (9.4 to 9.7), -23 % |
| CPU | 30.5 s | 20.8 s, -32 % |
| cycles of the seds | 50.3 G | 32.3 G, -36 % |
| instructions of the seds | 132.3 G | 93.0 G, -30 % |
| peak memory, the tree | 467 MB | 376 MB, -19 % |
| the largest sed | 110 MB | 87 MB |
| sed processes | 1,026 | 828 |

The same, one run each, on the other seds (2.1.0's runs came second, at a
higher load: 8 and 12 to 24):

| | 2.1.0 | 2.2.0 |
|---|---|---|
| GNU sed 4.10 | 39.0 s, 128.0 s CPU, 358 G cycles, 2,316 MB | 32.7 s, 103.6 s CPU, 274 G cycles (-23 %), 2,217 MB |
| BSD sed | 83.6 s, 293.5 s CPU, 957 G cycles, 435 MB | 60.4 s, 194.4 s CPU, 649 G cycles (-32 %), 433 MB |

The Arena's tests outside `tests/perf` and the exports of
`test-export.sh` (232 exports, 4 processes each), 2.1.0 on sedes 0.3.0
against 2.2.0 on sedes 0.4.0: the same exit code for every one (116
accepted, 112 rejected, 4 declined: `orphan-ctor` and three of
`tests/bad` whose rejection `bin/arena-run` reports as a decline).
`tests/perf` (44, 60 s each): no exit code differs where both gave one;
`magma-list-pair-n7` and `shift-cascade` are accepted by 2.2.0 in 52 and
58 s and got no verdict from 2.1.0 in 60 s; 24 without a verdict in both.
On Linux (a Debian container, dash as /bin/sh): Init.Prelude accepted
(1,965) on sedes 0.4.0 in 4 s and on GNU sed 4.9 in 25 s, and the 232
small tests the same exit codes as on macOS (GNU sed: `str-lit-utf8-bad`
without a verdict in 120 s, as before).

### Failed pairs with named values are kept

`_private.Init.Data.String.Basic.0.ByteArray.utf8Decode?go_eq_utf8Decode?go_extract._unary`
had no verdict in 30 minutes (sedes 0.4.0, one process, its slice of 1,456
declarations); it was the one `TIMEOUT` of the first 640,000 lines of Init
(i640).  At the bottom of its stack, for the whole run, stood one pair:
`ByteArray.extract b (j + c.utf8Size) (min (i + (b.size - i)) b.size)`
against `ByteArray.extract b (j + c.utf8Size) b.size`, with `i` a variable.
The last arguments are not definitionally equal (that needs `i <= b.size`),
so the arguments fail, both sides unfold (`lF`), and the failure goes down
through `copySlice`, `Array.append`, `Array.extract.loop` to `Nat.sub` and
`Nat.rec` on a variable, where it is found.  It is found again and again:
in two minutes 19,196 `lF`, 98 % of them a pair seen before (335 distinct
pairs), `Nat.sub X k` against `Nat.sub Y k` alone 3,837 times.  Every one
of them mentions a named value, and such pairs were not kept.  Gruszka
checks the same slice in 0.07 s and unfolds `ByteArray.extract` 3 times,
`Nat.sub` 74 times, all declarations together: Lean's failure cache.

Now the pair is kept whatever it mentions.  A named value stands for one
text as long as it lives and its name is never given again, so a pair
that failed under those names fails again.  The gc drops the pairs with
named values (they are answers that can be found again, and they would
keep their values alive), as it drops the memo of types that mentions
one.

| | before | after |
|---|---|---|
| the utf8Decode? lemma, slice, one process (container, sedes 0.4.0) | no verdict in 30 min | 21.3 / 22.3 s, 118 MB |
| `Nat.two_pow_succ_sub_succ_div_two._proof_1_1`, slice, one process | 6.7 / 7.0 s, 59 MB | 6.7 / 6.9 s, 59 MB |
| Init.Prelude, `bin/arena-run 4`, container, sedes | 2.6 / 2.5 s, 8.3 / 7.9 s CPU, 80 MB | 2.4 / 2.4 s, 7.7 / 7.5 s CPU, 80 MB |
| i640 `check`, 4 workers, container, LIMIT 600 s | 456 s, 1,221 s CPU, 349 MB, 5,752 accepted, 1 `TIMEOUT` | 251 s (-45 %), 1,004 s CPU (-18 %), 335 MB, all 5,753 accepted |

(i640 before: the run of 2.2.0 in linux/i640.out; a run of main again was
stopped at 757 s with the same lemma still at work.)  The declarations of
i640 that took 60 s or more after it (seen every 30 s): `Array.extract_append._proof_1_1`
180 s, `Array.extract_append_extract._proof_1_1` 150 s,
`Array.extract_extract._proof_1_1`, `Array.extract_append_extract._proof_1_3`,
`Array.extract_append._proof_1_4` 60 s.

Measured with it and not built:

- reusing the name of a live value with the same text when a closure is
  named (`sc|in` and `:nam`, a search of the hold space bucketed by the
  node): on top of the kept pairs the lemma takes 10.2 s instead of 21.8
  (the same pairs come back under the same names, gc -85 %), but
  `two_pow` takes 9.0 s instead of 6.9 (+31 %), i640's `check` 332 s
  instead of 251 (+32 %, CPU +32 %), and memory grows 2 to 6 %.  The
  search is 15 to 23 % of the time in the profile of sedes (its regex
  searches over the hold space): kept for a sed that searches the hold
  space faster.
- an `eq` of two named values that first compares their texts (`sy`):
  nothing, alone or with the above.

### The fixed costs of build and pre on Init.Prelude

The 21 commits after 2.2.0 made Init.Prelude, the Arena's test, slower
(`bin/arena-run 4`, container, sedes: 3.70 against 4.42 s), while all of
Init got faster: the checks took as long as before, the rest was fixed
cost in `build` (+0.45 s) and `pre` (+0.29 s).  By commit: the packs of
10000 nodes (68bf7d4) +0.25 s in `build`, the constants written by name
(a32cf9d) +0.10 s in `build`, noproof (36a89c0) +0.28 s in `pre`.  Each
cost is now paid only where it is used, or beside other work:

- noproof is run twice: at the start of `pre` on the constants of `build`
  (env0), beside the check of the inductive types, and at the end on those
  of `pre` (env1) with the joins over all.  Each constant's rows are its
  own, so the facts are the same either way.  A step whose input is empty
  starts no process.  mkenv, noproof and noproofenv run as one job beside
  the other passes of the end of `pre`.
- lbr.sed copies the four last digits of a child to the front of the line,
  so the tests that pick its thousand, hundred, ten and unit are anchored
  (each reads one character, not the line and the table behind it), and a
  full ten is turned into table entries with s///g, not y on the whole
  hold space.
- The four shares of lbr are cut at thousands, not at whole packs: a share
  that begins inside a pack gets the pack's nodes before its start as
  lines E17=ooi with their sets (from the seed), and the pack before keeps
  only its own part.  So the four end closer together on a small export.
- The table of the leaves (inline.sed) and gennodes.sed with the bound
  variables are made from nodes.parsed while lbr runs (a leaf and a
  variable have no child, so their lines do not change).  The nodes are
  put through inline.sed part by part beside their pages, and the parts
  of the pages that lie wholly in the first share are made while the
  other shares still work.
- `bin/arena-run` says the names as in Lean in the one line it prints, and
  the table of those names is made by `sedno-export names` the first time
  it is asked, not in every `build`.

All files of `build` and `pre` and the 1,965 verdicts are the same as
before (Init.Prelude, sedes and GNU sed; the replay path of the shares
too).

| Init.Prelude, `bin/arena-run 4`, container, medians of 5 pairs | 2.2.0 | now |
|---|---|---|
| sedes 0.5 (2.2.0 on 0.4) | 3.24 s, 8.9 s CPU, 81 MB largest | 3.23 s, 9.0 s CPU, 61 MB largest |

GNU sed is still slower in `build` (7.2 against 10.1 s): in a pack of
10000 nodes the table that lbr.sed searches for a child is up to ten
times longer than in the packs of 1000 of 2.2.0, and glibc's regex reads
it at a few ns a byte for each lookup (3.2 s for one pack, 0.14 s for one
of 1000).  sedes does not see it.  This is a known cost of the packs of
10000, accepted for now (they took the mask loop of all of Init from
123.8 to 72.8 s on sedes); a layout of the table that GNU sed reads
faster is later work.

BSD sed pays the same cost, more: Init.Prelude on the Mac 61 s with
2.2.0, 82 to 110 s now (108 s before these changes), also accepted for
now; the same table layout is the fix for both.

### Not there yet (honest list)

- Nesting through a type of a mutual block, and a binder inside the
  parameters of the outer type (`List (Nat -> T)`): rejected, never accepted
  (neither occurs in the first 130,000 lines of Init).
- A memo of types only (it turns itself on, see above); none of normal forms or of equalities.
- A closure still carries its values in the token, and opening a node
  copies a child's share to it; an environment stored once under a name
  would make that one short entry.
- The fast layout rejects a node that uses more than 99 of the variables
  in scope (`bin/arena-run` declines such an export).
- A type of a mutual block is never structure-like here (Lean asks only
  for one constructor, no indices and no recursion): no projection, no
  eta for it.  A rejection, never an acceptance.
- Proof irrelevance asks whether a type's sort is written `0`; a sort
  written `imax 1 0` is not taken for one (again only a rejection).
- A bound variable's index, a projection's index and a count of parameters
  are written in unary: one of more than six digits is not read (the
  fuzzer exports of the Arena with indices near 2^64 took over 2 GB; now
  they are declined or rejected in a second,
  `tests/bad/index_of_twenty_digits.ndjson`).
- A record of the export that no rule reads rejects the whole export
  (`bin/arena-run` declines it): an inductive record outside its block
  is one.
- The lost-name bug of `t1` in the fast layout (fixed) has no small test of
  its own: it needs a slice of an export that shows it.  (Names that grow
  longer have one: `test-export.sh` runs every export with names of two
  digits too, `tests/export2/fin_eq_of_val_eq.ndjson` has two declarations
  that go past them, and the spoiled proof of
  `tests/bad/late_wrong_proof.ndjson` is rejected there.)
- `convert.sed` (the Sedno 1 path) still mangles names many to one; in
  `raw.sed` the mangling is one to one now (`_` before `q b k Q B x u d` is
  written `_x95`, a digit that starts a string component `_dN`;
  `tests/export2/names_one_to_one.ndjson`).
- A memo of `wh` for closed tokens (measured, see above) and one of `eq`
  (failures of pairs under one definition are kept until the next gc,
  nothing else).
- Init beyond Init.Prelude: see below; the size is the wall.

### Init beyond Init.Prelude

The first 130,000 lines of the export of Init (116,613 nodes, 107 blocks of
inductive types, 1,752 other declarations; the same 1,209 declarations as
Init.Prelude come first), 4 GNU processes: `build` 35 s, `pre` 31 s, all 107
accepted.  `check`:

| version | accepted | rejected | no verdict | time |
|---|---|---|---|---|
| as Init.Prelude was run (30 s a declaration) | 1,692 | 45 | 15 | 420 s |
| the four false rejections below fixed | 1,736 | 0 | 16 | 438 s |
| memo of types, 120 s a declaration | 1,748 | 0 | 4 | 705 s |

The 45 were four faults, none of them a wrong accept:

- a field of a proposition was a proof only when its sort was written `0`;
  `imax 0 0` and `imax u 0` are zero too (`az|LEVEL;`).  17 recursors
  (`Iff`, `Acc`, `WellFounded`, `Subsingleton`, ..) lacked their large
  elimination, 14 projections of proof fields were refused;
- fast layout: the binder opened for the type of a lambda had no mark in
  the hold space, and its gc cut back to an earlier binder's mark; named
  values still in use were lost (12 declarations, `unknown variable or
  named value`; the other layout accepted them);
- `raw.sed` and `convert.sed`: an `@` inside a name ended the name there
  (`u._@._hyg.2`, 2 declarations).

Without a limit the 16 are accepted, as far as they were run: 12 in 56 to
867 s each with names of seven digits and no memo, one was stopped at 900 s
and one was not finished.  With the memo four are left beyond 120 s:
`Std.Iter.toArray_eq_match_step`, `Array.foldlM_toList.aux._unary`,
`..instLawfulHasSizeNat._proof_2`, `..instFinitenessRelation._proof_1`.

What stands between this and all of Init (6,487,065 lines, about 6 million
nodes, 50 times this prefix):

- the heavy declarations.  Up to line 130,000 they are 1 % of the
  declarations and most of the time; they repeat the same `ty`, `wh` and
  `eq` requests, and only `ty` has a memo.
- `build` grew faster than the export: the loose ranges loaded the pages of
  all earlier runs for each run of 1000 nodes.  Since "The masks: a run is
  given the pages it refers to" a run loads only what it refers to; not
  measured on all of Init again.
- memory.  Loading the kernel takes 237 MB for Init.Prelude's 54,799
  nodes and 246 MB for 116,614 nodes in GNU sed (0.15 and 0.18 s): about
  140 bytes a node at load, so near 1 GB for 6 million; a page that is
  used grows (a worker on the 130,000 lines was seen at 270 to 530 MB).
  Four processes within the Arena's memory are not shown yet: it needs a
  run on a larger part.

The first 260,000 lines (234,757 nodes, 197 blocks of inductive types):
`build` 83 s (35 s for half of it: the loose ranges), `pre` 50 s, all 197
blocks accepted; `check` was not run on it.

`check` of the 260,000 lines, before closures held used variables only
(6 processes, 120 s a declaration, load average up to 45): 3,336 accepted,
5 rejected falsely, 17 without a verdict, of 3,358; 2,442 s; peak 983 MB.
The five: `Nat.Internal.Linear.Poly.denote_reverse`,
`Nat.Internal.Linear.ExprCnstr.denote_toNormPoly`,
`List.toList_data_toByteArray`, `String.toByteArray_push`,
`String.utf8ByteSize_empty`.  The last is a String literal as the major
premise of a recursor: it was expanded and not reduced further
(`String.ofList` is a definition).  The others are open.

### The small tests of the Lean Kernel Arena

`bin/arena-run FILE [JOBS]` is the Arena's entry: it builds, pre-checks and
checks one export in a temporary directory and exits 0 (accepted), 1
(rejected) or 2 (declined).  It declines what Sedno does not read or hold
(a record no rule reads, more than 99 values in a closure, `not supported`,
a missing verdict); a rejection next to a decline is a decline.

All tests of the Arena outside `tests/perf` and the libraries (193 exports;
GNU sed, 4 at a time, one process each, 120 s a test, load average 6 to 25):

| | good (103) | bad (90) |
|---|---|---|
| right verdict | 103 | 88 |
| declined | 0 | 1 |
| no verdict in 120 s | 0 | 1 |
| wrong verdict | 0 | 0 |

Declined: `other/orphan-ctor` (a record of an inductive type that is not
read).  No verdict: `bugs/str-lit-utf8-bad`.  On the way to this table the
tests found two wrong accepts, both fixed: `Nat.log2` of a literal was
computed by name whatever `Nat.log2` was declared as, and a literal had the
type `Nat` or `String` whatever those were (`def Nat : Prop := False`).  An
export with records no rule reads was accepted without them; it is
rejected as a whole now.

`tests/perf` (44 exports, each alone with 4 processes and the test's own
limit of 40 to 360 s, load average 5 to 20): 11 of 34 good ones accepted, 1
of 10 bad ones rejected, 32 without a verdict in the limit, no wrong
verdict.  `beta-ladder` and `let-ladder` (2,000 binders, a body that uses
all of them) do not get through `build` in 300 s: the masks of `lbr.sed`
are quadratic there, and the fast layout holds 99 values.

## Running

```
./sedno prelude.sk FILE.sk            # check declarations in order: ACCEPT/REJECT
make test                             # or ./test.sh: every tests/*.sk, PASS/FAIL
sed -n -f convert.sed X.ndjson > X.sk # a Lean export (lean4export 3.x) to Sedno
./sedno X.sk
```

This uses only macOS's BSD `/usr/bin/sed` and `/bin/sh`. GNU extensions are not
needed. `test.sh` runs each test file at `nice -n 19` under the kompost guard,
limited to 2 GB and 20 s. The whole suite takes about 40 s.

## Files

| file | role |
|---|---|
| `kernel.sed` | the kernel: scanner, control (attempts), universe levels, Nat arithmetic, whnf, definitional equality, type inference, inductive types, declarations |
| `gnum.sed` | GNU sed only, in `check`: the flag `M` on the addresses that are plain text (see the notes) |
| `strings.sed` | reader, first pass: String literals become code points |
| `parse.sed` | reader: one declaration in S-expression syntax to the kernel's input line |
| `unparse.sed` | prints the terms in error messages back as S-expressions |
| `convert.sed` | lean4export ndjson to Sedno declarations |
| `sedno` | shell glue: for each declaration it runs the reader and the kernel, and on ACCEPT adds the new entries to the environment |
| `prelude.sk` | `Nat`, `Nat.add`, `Eq`, `congrArg` |
| `tests/*.sk` | cases marked `--expect accept` or `--expect reject`, one or more per rule |
| `tests/export/*.ndjson` | small slices of Lean's Init.Prelude export; every declaration must be accepted |

The shell only moves text between sed runs; every decision is a sed rule.

## Surface format

One declaration per line. Lines starting with `--` are comments.

```
axiom NAME.{u v} : TYPE               -- .{...}: universe parameters, optional
def NAME.{u} : TYPE := VALUE
theorem NAME : TYPE := VALUE          -- TYPE must be a Prop
opaque NAME : TYPE := VALUE           -- checked like def, never unfolded
inductive NAME.{u} P : TYPE | C1 : T1 | C2 : T2 with NAME2 : TYPE2 | C3 : T3
                                      -- P parameters; 'with' for mutual types
quot                                  -- Lean's built-in quotient (needs Eq)
same NAME.{u} : TYPE                  -- NAME's type is TYPE (adds nothing)
```

Terms use de Bruijn indices, and `#0` is the nearest binder:

```
(sort L)  (const Name L...)  (app F A)  (lam T B)  (pi T B)  (let T V B)  #N  Name
(proj I N T)  (lit 123)  (str "text")
levels L:  N (a digit)  u  (succ L)  (max L L)  (imax L L)
```

## How it works

The kernel reads two lines: the global environment, which it keeps in the
hold space, and the task line `TASKS~@COUNTER~LOCAL`, on which every rule
works.

- **Terms** are in Polish notation, for example `(A (A Nat.add #i Nat.zero`.
  Every node has a fixed arity, so closing parentheses add nothing and are
  dropped. The head of an application spine is the first token after the
  leading `(A `. That lets β, δ and ι find their redex with an anchored
  regex. Indices are unary: `#ii` is index 2 and `#` is index 0.
- **Tasks** form a stack: `wh|t;` reduces to whnf, `eq|s|t;` checks
  definitional equality, and `ty|t;` infers a type. A task that finishes
  leaves `=VALUE;` for the task below it.
- **Attempts.** A failed check raises `X|reason;`. It drops the tasks above the
  nearest `!K|ALT;` frame and continues with `ALT`. With no such frame the
  check is final and the line becomes `REJECT: reason`. Definitional equality
  uses this to fall back, for example from comparing two applications part by
  part to structure η. ι uses it to try K-like reduction.
- **The scanner** (`sc|…`) is the only place that walks through a term, one
  token per rule. It keeps a stack of open slots, so it always knows the
  binder depth. The same walk splits off a subterm, instantiates `#depth`,
  abstracts a free variable, and checks the input.
- **Locally nameless**, as in Lean 4: a binder is opened with a fresh free
  variable `@i…`, whose type is recorded as `{x @i|T}`.

### Universe levels

A use of a constant names its levels, as in `(const Eq.refl 1)`. The kernel
instantiates all parameters at once. To decide `A <= B` for every value of
the parameters, each level becomes a list of atoms meaning their max. An atom
is a parameter or zero, with one `+` per succ. Where an `imax` might be zero,
the goal splits on a parameter: once with `u := 0`, once with `u := u+1`.
Then every atom of `A` must be bounded by an atom of `B`. This test is
complete. Two sorts are equal when `<=` holds both ways.

### Inductive types

An `inductive` block, mutual if it has `with`, is checked as Lean's kernel
checks it:

- every name is new;
- the types are types, all with the same parameters and in the same universe;
- every constructor takes the parameters, and returns its type applied to the
  parameters and to indices that do not mention the block;
- occurrences are strictly positive, through Π only;
- every field's universe fits under the type's, unless the type is a Prop.

Then large elimination is decided by Lean's rule. It is allowed if the
universe is never zero. A Prop allows it only with a single type and either
no constructor, or one constructor whose fields are all proofs or are among
its result indices. Then Sedno derives, for each type `I`, the recursor
`I.rec` (params, motives, minors, indices, major) and its ι rules. With large
elimination the recursor gets a universe of its own, in front. Sedno also
marks:

- **K-like**: one type in Prop, one constructor, no fields (such as `Eq`);
- **structure-like**: one type, one constructor, no indices, not recursive.

The converter checks each recursor Lean exported against the derived one with
`same`.

Nested inductives (a type of the block inside the parameters of an inductive
type declared before, as in `Array Syntax`) are eliminated the way Lean's
kernel does it. Each such occurrence `J As` (As without local variables
other than the block's parameters) becomes an auxiliary type of the block:
J's type and constructors with As in the place of J's parameters; the same
`J As` met again is the same auxiliary type, and the new constructors are
searched too. The enlarged block is then checked and its recursors derived
as for any mutual block. In what is declared the auxiliary types and
their constructors are not kept, the recursors of the auxiliary types take
the names `I.rec_1`, `I.rec_2`, ..., and every use of an auxiliary type or
constructor is put back to `J As` or to J's constructor at As. A declaration
is rejected if anything auxiliary is left after that. `Lean.Syntax` and its
three recursors are accepted, and with them all of Init.Prelude (`tests/nested.sk`).

### Reduction and definitional equality

- whnf does β, ζ, δ, ι, projections of constructors, `Quot.lift` / `Quot.ind`
  on `Quot.mk`, K-like ι on any proof whose type matches the constructor's,
  and Nat literal arithmetic.
- Definitional equality first compares the strings. Otherwise both sides go
  to whnf, then the structure is compared: sorts by `<=` both ways, binders
  under a fresh variable, applications part by part. Then:
  - η: a λ against a non-λ `t` is compared with `fun x => t x`.
  - When the parts do not match, proof irrelevance: two proofs of one Prop
    are equal.
  - Then structure η: `C params fields` against `t` compares each field with
    `(proj I i t)`.
  - Then unit-like types: two values of a structure with no fields are equal.
  - A Nat literal against a constructor term becomes `Nat.succ` of a literal
    (or `Nat.zero`). A String literal becomes `String.ofList` of `Char.ofNat`
    codes.

### Nat arithmetic in sed

Literals are decimal tokens `+123`. `Nat.succ`, `add`, `sub`, `mul`, `div`,
`mod`, `gcd`, `beq`, `ble`, `land`, `lor`, `xor`, `shiftLeft`, `shiftRight` and
`pow` compute when their arguments reduce to literals. This is
schoolbook decimal arithmetic, one digit at a time: a digit becomes that many
`i`s and a sum is counted off by tens. There is long multiplication and long
division. Bitwise operations convert to binary by halving, and back by
doubling. The arithmetic runs on its own frame with the rest of the line put
aside, so a step costs the length of the numbers.

### Speed

BSD sed tries a rule with a backreference with a slow backtracking matcher
at every position of the line, even when the rule is anchored. That costs
about 25× more than a failing rule without one. `gate.sed` puts an address
before every such rule: the same pattern with each backreference replaced by
`.*`. The fast matcher then rejects almost every line before the slow one
runs. The global environment stays in the hold space; `gate.sed` wraps each
rule that looks a constant up so that it appends the environment (`G`) for
that one rule and cuts it off again. This halved the test suite's time. (Removed since: the gate cost GNU sed and sedes more than it gave BSD sed, see "No gate for any sed".) The
scanner and the arithmetic also move the rest of the line into the hold
space while they work.

## Not supported (honest list)

- No lazy δ: definitions unfold eagerly to whnf. This is complete, but slow on
  real proofs.
- Speed. Every rewrite step rescans the task line, which carries the whole
  stack of pending tasks with their terms (often over 10 KB on real proofs).
  Small Lean slices check in seconds; a `match` compiled by Lean can take
  minutes. `convert.sed` keeps every name, level and expression of the export
  in the hold space and looks each one up with a backreference, so it slows
  down as the export grows. Init.Prelude is out of reach. Measured on an
  M2 at `nice -n 19`: converting it got through 473 of 1824 declarations in
  an hour; checking its first 260 converted declarations accepted 214 in
  50 minutes with no rejection, then stalled on one compiled `match`.
- Names in `convert.sed` are mangled to `[A-Za-z0-9_.]`. A collision would
  give a false rejection ("already declared"), never a false acceptance.
- String literals with `\u` escapes in the export are not read.
