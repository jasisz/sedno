<p align="center"><img src="logo.svg" width="420" alt="s/ed/no/"></p>

# Sedno

A Lean 4 kernel written in sed. *Sedno* is Polish for "the heart of the matter".

Someone said a string rewriter can't tell `0 + n = n` from `n + 0 = n`. A type checker is a string rewriter with the right rules, so here is one. Every decision is an `s///` rule; the shell only starts sed and hands it lines.

```
PASS  add_zero        accept
PASS  zero_add_rfl    reject   x3 and (Nat.rec … x3) are not definitionally equal
PASS  zero_add        accept   (the same statement, by induction)
```

## What it checks

All of `Init.Prelude`: 1,822 of 1,822 declarations and 127 of 127 inductive blocks accepted, from the lean4export file to the verdict in about 34 s on 4 GNU sed processes. The first 1,752 declarations of `Init` after it: 1,748 accepted, none rejected, 4 out of time. The Arena's `init-prelude` export, by Lean 4.38 (2,137 declarations): all accepted, in about 10 s with [sedes](https://github.com/jasisz/sedes).

It reads the export formats 3.1 and 3.2 of lean4export and follows the kernel of Lean 4.38: the flags of an inductive type (impredicative, K, projections, η, large elimination) are checked and then used, levels are compared completely, and an export without the flags is checked by the older rules.

It is a whole kernel: universe polymorphism, inductive types with their recursors derived and checked, mutual and nested inductives, definitional η, proof irrelevance, projections and structure η, unit-like and K-like reduction, Nat and String literals, quotients. Broken exports (wrong proofs, wrong recursors, names used before they are declared) are rejected; `tests/bad` has them.

Not checked: that a file's own `Nat.add` and the other Nat operations are Lean's. They are computed by name, so a file that brings a forged prelude can be accepted; take the prelude from Lean. Byte array literals are declined.

## Run it

```
./sedno-export build Init.ndjson out     # the export becomes sed rules
./sedno-export pre out 4                 # inductive types, as their needs are met
./sedno-export check out 4               # everything else, 4 processes
```

`SED=gsed` picks GNU sed, which is about 3× faster; the scripts are POSIX and BSD sed gives the same verdicts. `./test.sh` and `./test-export.sh` run the tests. They use a memory and time guard if `GUARD` points at one, and plain `nice` otherwise.

## How

- The export is a graph of shared terms. Each node becomes a sed rule that rewrites its token into the node, so terms are opened only as far as the kernel looks.
- Every definition becomes one rule that puts the arguments in place of the variables, and so does every recursor rule.
- The environment is a trie of generated rules, keyed by the end of a name.
- The whole state of one check is one line: the task, its frames and a stack.
- No Python, no `e` command, no helper binaries: from the export to the verdict it is sed and a little `sh`.

The long story, with every measured step, is in [docs/notes.md](docs/notes.md).

Sedno 1, which spelled terms out as trees and checked hand-written files, is on branch `v1`.

## License

Apache License 2.0, see [LICENSE](LICENSE). `dev/sedprof.patch` changes GNU sed and is under its licence, GPL-3.0-or-later.
