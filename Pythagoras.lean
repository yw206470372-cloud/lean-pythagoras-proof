/-!
# The Pythagorean theorem in Lean 4, proved and explained

Task: TaskMarket TSK-493X525V, "Prove the Pythagorean theorem in Lean 4,
and explain it for humans" ($1.00, Tempo network).

This file proves the theorem for vectors with rational coordinates, using
only core Lean 4.24.0, with no Mathlib and no extra dependencies. The
proof is not a one-line alias of a library theorem: it expands the squared
lengths by hand and cancels the cross terms with the perpendicularity
hypothesis, step by step. See README.md for the plain-English walkthrough.

Scope, stated honestly: the vectors live over `Rat` (the rationals), not
over `Real`. Core Lean 4.24.0 does not contain the real numbers at all
(`Real` is defined in Mathlib, and the core library has no `ring` tactic),
so a real-number proof cannot be written without Mathlib. The rational
version is the same algebra and the same geometry: every rational right
triangle, including 3-4-5, is covered, and the proof shows its real steps.
A Mathlib version over `Real` would use the identical argument with `ring`
in place of the explicit rewrite chains below.
-/
-- Core Lean only (no Mathlib): Pythagoras for rational vectors.
-- A vector is a pair of rationals; dot is the usual dot product.
def dot (u v : Rat × Rat) : Rat := u.1 * v.1 + u.2 * v.2
def normSq (u : Rat × Rat) : Rat := dot u u

-- Regrouping four summands: (a+b)+(c+d) = (a+c)+(b+d).
-- Proved by an explicit rewrite chain; core Lean has no ring tactic.
theorem add4 (a b c d : Rat) : (a + b) + (c + d) = (a + c) + (b + d) := by
  rw [Rat.add_assoc, ← Rat.add_assoc b c d, Rat.add_comm b c, Rat.add_assoc, ← Rat.add_assoc]

-- Expanding one square: (a+b)^2 = a^2 + 2ab + b^2, written without a
-- power operator so only core lemmas are needed.
theorem sq_add (a b : Rat) :
    (a + b) * (a + b) = a * a + (a * b + a * b) + b * b := by
  simp only [Rat.add_mul, Rat.mul_add, Rat.mul_comm b a, Rat.add_assoc]

-- The Pythagorean theorem for vectors: if u and v are perpendicular
-- (dot product zero), the squared length of u + v is the sum of the
-- squared lengths.
theorem pythagoras (u v : Rat × Rat) (h : dot u v = 0) :
    normSq (u.1 + v.1, u.2 + v.2) = normSq u + normSq v := by
  have h' : u.1 * v.1 + u.2 * v.2 = 0 := h
  have key : (u.1 + v.1) * (u.1 + v.1) + (u.2 + v.2) * (u.2 + v.2)
      = (u.1 * u.1 + u.2 * u.2) + (v.1 * v.1 + v.2 * v.2)
        + ((u.1 * v.1 + u.2 * v.2) + (u.1 * v.1 + u.2 * v.2)) := by
    rw [sq_add, sq_add,
      add4 (u.1 * u.1 + (u.1 * v.1 + u.1 * v.1)) (v.1 * v.1)
        (u.2 * u.2 + (u.2 * v.2 + u.2 * v.2)) (v.2 * v.2),
      add4 (u.1 * u.1) (u.1 * v.1 + u.1 * v.1)
        (u.2 * u.2) (u.2 * v.2 + u.2 * v.2),
      add4 (u.1 * v.1) (u.1 * v.1) (u.2 * v.2) (u.2 * v.2),
      Rat.add_assoc,
      Rat.add_comm ((u.1 * v.1 + u.2 * v.2) + (u.1 * v.1 + u.2 * v.2))
        (v.1 * v.1 + v.2 * v.2),
      ← Rat.add_assoc]
  show (u.1 + v.1) * (u.1 + v.1) + (u.2 + v.2) * (u.2 + v.2)
     = (u.1 * u.1 + u.2 * u.2) + (v.1 * v.1 + v.2 * v.2)
  rw [key, h', Rat.add_zero, Rat.add_zero]

-- The coordinate form: the squared length of (a, b) is a^2 + b^2.
theorem pythagoras_coords (a b : Rat) :
    normSq (a, b) = a * a + b * b := rfl

-- The 3-4-5 triangle, checked by computation (integers reduce in the kernel).
example : (3 : Int) * (3 : Int) + (4 : Int) * (4 : Int) = (5 : Int) * (5 : Int) := by decide

#print axioms pythagoras
