module

public import Mathlib.Data.Nat.Notation

/-!
# The binary search midpoint

With fixed-width integers, `(lo + hi) / 2` can overflow even when the midpoint itself fits, so
implementations use `lo + (hi - lo) / 2`. These theorems show that the rewritten formula stays
inside `[lo, hi]` and computes the same value.

The statements are over `ℕ`, which is unbounded. They prove that the two formulas agree
mathematically. They do not model machine integers.
-/

public section

namespace VibeMath

/-- The midpoint is never below `lo`. This holds even without `lo ≤ hi`. -/
theorem lo_le_midpoint (lo hi : ℕ) : lo ≤ lo + (hi - lo) / 2 :=
  Nat.le_add_right _ _

/-- The midpoint is never above `hi`. -/
theorem midpoint_le_hi {lo hi : ℕ} (h : lo ≤ hi) : lo + (hi - lo) / 2 ≤ hi := by
  omega

/-- The overflow-safe midpoint equals the textbook midpoint. -/
theorem midpoint_eq_average {lo hi : ℕ} (h : lo ≤ hi) : lo + (hi - lo) / 2 = (lo + hi) / 2 := by
  omega

/-- The full specification of the overflow-safe midpoint. -/
theorem midpoint_spec {lo hi : ℕ} (h : lo ≤ hi) :
    lo ≤ lo + (hi - lo) / 2 ∧
      lo + (hi - lo) / 2 ≤ hi ∧
      lo + (hi - lo) / 2 = (lo + hi) / 2 :=
  ⟨lo_le_midpoint lo hi, midpoint_le_hi h, midpoint_eq_average h⟩

end VibeMath
