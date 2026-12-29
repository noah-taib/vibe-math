module

public import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.Ring

/-!
# Warmup: the Gauss sum

The usual statement `∑ i = n * (n + 1) / 2` hides a truncating division over `ℕ`. Multiplying both
sides by two gives an equivalent statement with no division and no subtraction.
-/

public section

namespace VibeMath

/-- Twice the sum `0 + 1 + ⋯ + n` equals `n * (n + 1)`. -/
theorem gauss_sum (n : ℕ) : 2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    -- Peel off the last term, then replace the remaining sum using the induction hypothesis.
    rw [Finset.sum_range_succ, Nat.mul_add, ih]
    ring

end VibeMath
