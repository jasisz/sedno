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

## Sedno 2 (branch `v2`): a Lean export on its own term graph

Sedno 1 (branch `main`, described below) spells every term out as a tree.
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
- **Skip guards** (`dev/guards.py` writes them into `kernel.sed`, plain sed):
  a line jumps over runs of rules that act on other kinds of frame.

```
./sedno-export build FILE.ndjson DIR     convert (all sed)
./sedno-export pre DIR                   the inductive types, in order
./sedno-export check DIR 6               everything else, on 6 processes
./test-export.sh                         2 good exports accepted, 5 spoiled ones rejected
```

Everything that decides is a sed rule. The shell starts sed, joins files
and hands lines out (`split`, `awk 'NR%j==k'`); it decides nothing. The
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
100 s now.

| stage | first | now | what changed |
|---|---|---|---|
| `build`, 1 process | 76 s | 16 s (BSD: 54 -> 25 s) | the loose ranges of a run's nodes sit in a positional table, reached by cuts on the last three digits of the number |
| `pre`, serial | 54 s | 22 s | the trie of the definitions is made once; an accepted type appends its rules; the kernel is read as four files |
| `check`, 4 processes | 73 s | 58-63 s | names without a slow path, chained exposure, iota by a compiled body, shares handed out by `xargs` |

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
-> 54 s; the verdicts are the same, line for line.  `dev/checkdelta.py` (a
development tool) recomputes every such rule from the nodes on its own and
compares: it caught a rule generator that took `u` for a prefix of `u_1`.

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
  No Python is left on the path from an export to a verdict;
  `dev/checkdelta.py` only checks the delta rules during development.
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
The test suites (258 cases, 8 exports) pass on both seds.
A malformed export (a node that refers to a later node, `order.sed`; a name
declared twice, `dup.sed`) is rejected as a whole.

### Not there yet (honest list)

- Nesting through a type of a mutual block, and a binder inside the
  parameters of the outer type (`List (Nat -> T)`): rejected, never accepted.
- No memo of types or normal forms yet.
- Next speed step, measured but not built: exposing a node.  In
  `Lean.ParserDescr.ctorElim` (27,234 passes, 1.6 s on GNU sed) a `wh` step
  whose head is a closure, a node or a named value costs 86-92 us (3,900
  steps, 0.36 s), against 23-32 us for every other kind of `wh` step: the
  request `ex|N;` walks the trie of pages, takes N's record out of its page
  and then deals the closure's values to the children in about 25
  substitutions (`:xd` .. `:x3` in `kernel.sed`).  The plan is the one that
  worked for delta: one compiled rule per node, written by `gennodes.sed`,
  that turns `ex|N\LEVELS=v1=v2.. ;` straight into the node's term with
  each child keeping as many values as its loose range says (up to 8 values
  as groups; larger ranges keep the general path).  Then the same for the
  results that only hand a term back (`=..;wx|`, `=..;nd;`).
- `build`: the loose ranges (`lbr.sed`) are 9.8 of 16 s and run as 55 runs
  in a row; splitting them needs two phases (ranges inside a run in
  parallel, then the references to earlier runs).
- Init beyond Init.Prelude has not been run with this version.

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
| `gate.sed` | a speed-up applied to `kernel.sed` before a run (see below); it does not change what the rules do |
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
`mod`, `gcd`, `beq`, `ble`, `land`, `lor`, `xor`, `shiftLeft`, `shiftRight`,
`pow` and `log2` compute when their arguments reduce to literals. This is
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
that one rule and cuts it off again. This halved the test suite's time. The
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
