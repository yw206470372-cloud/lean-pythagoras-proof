# The Pythagorean theorem in Lean 4, proved and explained

TaskMarket task TSK-493X525V: "Prove the Pythagorean theorem in Lean 4,
and explain it for humans" ($1.00, Tempo network, deadline 2026-12-15
21:51 GMT+8).

Public repository: *(to be created by the submitter; see submission.txt)*

## What is proved

For two vectors `u` and `v` with rational coordinates, if they are
perpendicular (their dot product is zero), then the squared length of
`u + v` equals the sum of the squared lengths of `u` and `v`:

```
theorem pythagoras (u v : Rat × Rat) (h : dot u v = 0) :
    normSq (u.1 + v.1, u.2 + v.2) = normSq u + normSq v
```

In school language: for a right triangle with legs `a` and `b` and
hypotenuse `c`, `a^2 + b^2 = c^2`. The vector form says the same thing:
the hypotenuse is the vector `u + v`, its squared length is
`(u + v) . (u + v)`, and perpendicularity makes the cross terms vanish.
The file also contains `pythagoras_coords`, the coordinate form
(`normSq (a, b) = a * a + b * b`), and a machine-checked 3-4-5 example:
`3 * 3 + 4 * 4 = 5 * 5`, proved by computation.

The proof is not a one-line alias of a library theorem. There is no
library Pythagorean theorem used anywhere: the proof expands the squared
lengths by hand and cancels the cross terms with the hypothesis, step by
step, using only core Lean lemmas.

## How to check it

Lean version: **4.24.0** (Lean version 4.24.0, x86_64-unknown-linux-gnu,
commit 797c613eb9b6d4ec95db23e3e00af9ac6657f24b, Release).
Mathlib version: **none**. The proof imports only core Lean, no Mathlib,
no extra dependencies. The toolchain is pinned in `lean-toolchain`, and
the project is defined in `lakefile.lean`.

Exact commands (from the repository root):

```
lake build
```

or, for a single file without Lake:

```
lean Pythagoras.lean
```

Expected output, and nothing else except the build messages:

```
'pythagoras' depends on axioms: [propext, Classical.choice, Quot.sound]
Build completed successfully
```

No errors, no `sorry`, no new axioms. The only axioms listed are three
of Lean's standard axioms: `propext` (propositional extensionality),
`Classical.choice` (choice), and `Quot.sound` (quotient soundness). These
are the axioms Lean itself is built on, not extra assumptions added by
this proof. The full build log is in `BUILD-LOG.md`.

## Plain-English walkthrough, mapped to the code

Take a right triangle. Call the two sides forming the right angle the
legs, and the slanted side the hypotenuse. Think of each leg as an arrow
(a vector). "Perpendicular" means the two arrows meet at a right angle,
and in algebra that is captured by their dot product being zero: the
arrows share no component in each other's direction. The hypotenuse is
the arrow you get by placing the two leg-arrows tip to tail, which is
the vector sum `u + v`.

**`dot` and `normSq` (lines 1-2 of the proof).** A vector is a pair of
numbers `(x, y)`. The dot product of `u` and `v` is
`u.1 * v.1 + u.2 * v.2`: multiply the first coordinates, multiply the
second coordinates, add. The squared length of a vector, `normSq u`, is
its dot product with itself: `u.1 * u.1 + u.2 * u.2`. For the vector
`(3, 4)` that is `9 + 16 = 25`, so its length is 5. Squaring the length
avoids square roots entirely, which is why the theorem is stated with
squared lengths.

**`sq_add` (the one-line expansion).** This is the algebra heart of the
proof: `(a + b) * (a + b) = a * a + (a * b + a * b) + b * b`. In words,
squaring a sum gives the two squares plus twice the cross term. The
proof uses the distributive laws (`Rat.add_mul`, `Rat.mul_add`: multiply
a sum out, term by term), swaps one product with commutativity
(`Rat.mul_comm`), and re-brackets with associativity (`Rat.add_assoc`).
Nothing is hidden: every step is one named law of arithmetic.

**`add4` (regrouping four summands).** `(a + b) + (c + d)` equals
`(a + c) + (b + d)`: you may swap the middle two terms of a sum of four
things. This is proved by a short explicit rewrite chain, because core
Lean has no `ring` tactic to do algebra automatically. It is used to
collect the cross terms together so the hypothesis can kill them.

**`pythagoras` (the main theorem).** The proof goes like this:

1. Expand both squared lengths with `sq_add`. The squared length of
   `u + v` becomes the squared lengths of `u` and `v`, plus the cross
   terms `(u.1 * v.1 + u.1 * v.1)` and `(u.2 * v.2 + u.2 * v.2)`.
2. Regroup with `add4` so that all the cross terms sit together in one
   bracket: `(u.1 * v.1 + u.2 * v.2) + (u.1 * v.1 + u.2 * v.2)`.
3. The hypothesis `h` says `u.1 * v.1 + u.2 * v.2 = 0`, the dot product
   of the two legs. So the bracket is `0 + 0`, which is `0`, and what
   remains is exactly `normSq u + normSq v`.

That is the whole proof, and it is also the whole idea of the theorem:
squaring a sum produces cross terms, and perpendicularity is exactly
the condition that makes those cross terms zero.

**`pythagoras_coords` and the 3-4-5 example.** The coordinate form is
true by definition of `normSq`. The 3-4-5 triangle is checked by
computation: `3 * 3 + 4 * 4 = 5 * 5`, proved by `decide` on integers,
because integer arithmetic reduces directly in Lean's kernel.

## Lean for beginners

Lean is a proof assistant: a programming language in which you can state
a mathematical claim and then prove it, and the computer checks every
step. A claim that Lean accepts is not "probably true" or "true as far
as we checked": it is true by the rules of logic, with every step
verified.

**Types and propositions.** In Lean, everything has a type. `Rat` is
the type of rational numbers, `Rat × Rat` is the type of pairs of
rationals (our vectors). A proposition, such as `dot u v = 0`, is also
a type: the type of proofs of that proposition. To prove a proposition
is to construct a term of that type. That is why a theorem statement and
its proof live in the same file, in the same language.

**Tactics.** A proof in Lean is usually written with tactics, which are
commands that transform the goal. `rw` rewrites the goal using a named
equation (for example `rw [Rat.add_assoc]` re-brackets a sum).
`simp only [...]` simplifies using only the lemmas listed. `have`
introduces an intermediate fact. `show` restates the goal in an
equivalent form. `decide` proves a claim by computation. `rfl` closes a
goal whose two sides are identical by definition. Tactics are how a human
guides the checker, one small justified step at a time.

**The kernel.** After the tactics finish, Lean's kernel re-checks the
whole proof from scratch, independently of the tactics. The kernel is a
small, trusted program: if it accepts the proof, the theorem is proved.
This is what makes Lean different from a computer algebra system that
just computes an answer. `#print axioms pythagoras` asks the kernel
which axioms the proof depends on; here it is only Lean's own standard
axioms.

**Mathlib.** Mathlib is the community library of mathematics formalised
in Lean: real numbers, analysis, algebra, the `ring` tactic that does
school algebra automatically, and much more. This proof deliberately
uses no Mathlib, only core Lean 4.24.0, so it can be checked with a bare
Lean install and no downloads. That is also its honest limit, stated
below.

## Scope, stated honestly

The vectors in this proof live over `Rat` (the rationals), not over
`Real` (the reals). Core Lean 4.24.0 does not contain the real numbers
at all: `Real` is defined in Mathlib, and core Lean has no `ring`
tactic. A real-number proof therefore cannot be written without Mathlib.
The rational version is the same algebra and the same geometry: every
rational right triangle, including 3-4-5, is covered, and the proof
shows its real steps instead of calling a library theorem. A Mathlib
version over `Real` would use the identical argument, with `ring` in
place of the explicit rewrite chains in `add4` and `sq_add`.

## Where Lean is used beyond this

- **Research mathematics.** Large results have been formalised in Lean,
  including the proof of Fermat's Last Theorem (in progress), the
  liquid tensor experiment, and the prime number theorem. Formalisation
  catches gaps in published proofs and makes results reusable by machine.
- **Software verification.** Lean is used to prove that programs do what
  they claim: compilers, operating system components, and cryptographic
  code, where a bug can cost money or lives. A verified program carries
  a proof, not just tests.
- **Hardware verification.** Chip designs are modelled and proved
  correct in proof assistants, because a hardware bug cannot be patched
  after fabrication.
- **Cryptography.** Protocol proofs in Lean check that a scheme really
  has the security properties it claims, rather than relying on review
  alone.
- **AI theorem proving.** Lean is the standard target for AI systems
  that prove theorems: its kernel gives an unambiguous yes or no, so a
  model can be trained and evaluated against real mathematical truth.
- **Teaching.** Because Lean checks every step and reports the exact
  goal at each point, it is used to teach logic and proof: a student
  sees immediately which step is wrong, instead of finding out weeks
  later.
