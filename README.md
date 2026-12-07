# Sedno

A small Lean-style type-checking kernel written in sed. *Sedno* is Polish for
"the heart of the matter".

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
REJECT zero_add_rfl: not definitionally equal: x3 =?= (app (app (app (app Nat.rec (lam Nat Nat)) Nat.zero) (lam Nat (lam Nat (app Nat.succ #0)))) x3)
```

`n + 0` unfolds to `Nat.rec … n` applied to `Nat.zero`, and the ι rule fires.
`0 + n` unfolds to `Nat.rec … n` applied to the variable `n`. No rule applies
to that term, so it stays stuck and is not `n`. The rewriter tells the two
statements apart because it has the same rules as Lean.

## Running

```
./sedno prelude.sk FILE.sk   # check declarations in order, print ACCEPT/REJECT
make test                    # or ./test.sh: prelude + tests/cases.sk, PASS/FAIL
```

This uses only macOS's BSD `/usr/bin/sed` and `/bin/sh`. GNU extensions are not
needed. `test.sh` runs at `nice -n 19` under the kompost guard, limited to 2 GB
and 20 s. The whole suite takes about 3 s.

## Files

| file | role |
|---|---|
| `kernel.sed` | the kernel: scanner (split / instantiate / abstract / input check), whnf (β, ζ, δ, ι), definitional equality, type inference, declarations |
| `parse.sed` | reads one declaration in S-expression syntax, checks the grammar, and writes the kernel's input line |
| `unparse.sed` | prints the terms in error messages back as S-expressions |
| `sedno` | shell glue: for each declaration it runs `parse.sed` and then `kernel.sed`, and on ACCEPT adds the new entry to the environment |
| `prelude.sk` | `Nat`, `Nat.rec`, `Nat.ind`, `Nat.add`, `Eq`, `Eq.refl`, `congrArg` |
| `tests/cases.sk` | the cases. Each one is marked `--expect accept` or `--expect reject` |

## Surface format

One declaration per line. Lines starting with `--` are comments.

```
axiom NAME : TYPE
def NAME : TYPE := VALUE
theorem NAME : TYPE := VALUE          -- TYPE must be a Prop
recursor NAME K : TYPE                -- K arguments come before the major premise
iota RECURSOR CTOR := RHS             -- RHS takes those K arguments, then the fields
```

Terms use de Bruijn indices, and `#0` is the nearest binder:

```
(sort N)  (app F A)  (lam T B)  (pi T B)  (let T V B)  #N  Name
```

## How it works

The kernel works on one line, `TASKS~@COUNTER~ENVIRONMENT`.

- **Terms** are in Polish notation, for example `(A (A Nat.add #i Nat.zero`.
  Every node has a fixed arity, so closing parentheses add nothing and are
  dropped. The head of an application spine is the first token after the
  leading `(A `. That lets β, δ and ι find their redex with an anchored
  regex. Numbers are unary: `#ii` is index 2 and `!+` is `Sort 1`. Lowering
  an index removes one `i`. Comparing an index with the binder depth is a
  backreference match. No decimal arithmetic happens anywhere.
- **Tasks** form a stack: `wh|t;` reduces to whnf, `eq|s|t;` checks
  definitional equality, and `ty|t;` infers a type. A task that finishes
  leaves `=VALUE;` for the task below it. A task that fails replaces the
  whole line with `REJECT: …`.
- **The scanner** (`sc|…`) is the only place that walks through a term. It
  moves one token per rule and keeps a stack of open slots (`n` plain, `b`
  under a binder, `u` leave the binder), so it always knows the binder depth.
  The same walk does four jobs: split off the first subterm, instantiate
  `#depth` with a value, abstract a free variable, and check the input.
- **Locally nameless**, as in Lean 4: going under a binder replaces the bound
  variable with a fresh free variable `@i…` and records its type in the
  environment as `{x @i|T}`. The values the kernel substitutes are therefore
  closed, and instantiation only has to lower the looser indices.
- **Reduction**: β, ζ (let), δ (definitions unfold at the head), and ι. For ι,
  the recursor's major premise is reduced to whnf first. If its head is a
  constructor with an `iota` rule, the rule's RHS is applied to the arguments
  before the major and then to the constructor's fields.
- **Definitional equality**: the terms are equal if they are the same
  string. Otherwise both go to whnf and are compared again. Binders of the
  same kind compare domains, then bodies at a fresh variable. Stuck
  applications compare function and argument.
- **Type inference** covers Sort (`Sort u : Sort u+1`), constants, free
  variables, application (the argument's type must be defeq to the domain),
  λ, Π (with `imax`), and let.

## What is not supported (honest list)

- **Trusted base**: `recursor` and `iota` declarations are taken on trust.
  Their types are only checked to be types. Lean's kernel derives them from an
  `inductive` declaration, but Sedno has no inductive declarations. The
  `Nat.rec` and `Nat.ind` rules in the prelude are written by hand.
- No universe polymorphism and no level parameters. Levels are numerals, so
  the prelude has two copies of the Nat recursor: `Nat.rec` into `Type` and
  `Nat.ind` into `Prop`. `congrArg` is an axiom.
- No η, no proof irrelevance, no lazy δ (definitions unfold eagerly), no
  structures or projections, no literals, no quotients, and no checks for
  positivity or universe constraints on inductives.
- Constructors with parameters are not handled by ι. The fields are taken to
  be all of the constructor's arguments, which is right for `Nat`.
- Surface indices and sort levels are a single digit (0–9).
- Speed is quadratic or worse. Each rewrite step rescans the whole line. That
  is fine for these examples and useless for real Lean exports.
