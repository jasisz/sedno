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
`same`. Nested inductives (an inductive under another type, as in
`Array Syntax`) are not supported.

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

- Nested inductive types.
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
