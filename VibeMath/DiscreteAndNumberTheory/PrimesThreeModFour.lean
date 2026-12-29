module

public import Mathlib.Data.Nat.Prime.Defs
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Prime.Basic

/-!
# Infinitely many primes leave remainder 3 when divided by 4

The proof follows Euclid. For any `n`, the number `4 * n! - 1` leaves remainder 3 when divided
by 4, so one of its prime factors does too, and that factor cannot be `n` or smaller.
-/

public section

namespace VibeMath

/-- A number that leaves remainder 3 when divided by 4 has a prime factor that does too. -/
theorem exists_prime_dvd_mod_four_eq_three (m : ℕ) (hm : m % 4 = 3) :
    ∃ p : ℕ, Nat.Prime p ∧ p ∣ m ∧ p % 4 = 3 := by
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    obtain ⟨p, hp, k, rfl⟩ := Nat.exists_prime_and_dvd (n := m) (by omega)
    -- Only `3 * 1` and `1 * 3` give remainder 3, so `p` or the cofactor `k` has remainder 3.
    have hcases : p % 4 = 3 ∨ k % 4 = 3 := by
      rw [Nat.mul_mod] at hm
      have hp4 : p % 4 = 0 ∨ p % 4 = 1 ∨ p % 4 = 2 ∨ p % 4 = 3 := by omega
      rcases hp4 with h | h | h | h <;> rw [h] at hm <;> omega
    rcases hcases with hp3 | hk3
    · exact ⟨p, hp, Nat.dvd_mul_right p k, hp3⟩
    · have hlt : k < p * k := (Nat.lt_mul_iff_one_lt_left (by omega)).mpr hp.one_lt
      obtain ⟨q, hq, hqk, hq3⟩ := ih k hlt hk3
      exact ⟨q, hq, hqk.mul_left p, hq3⟩

/-- Above every natural number there is a prime that leaves remainder 3 when divided by 4. -/
theorem exists_prime_gt_mod_four_eq_three (n : ℕ) :
    ∃ p : ℕ, n < p ∧ Nat.Prime p ∧ p % 4 = 3 := by
  have hpos : 0 < n.factorial := n.factorial_pos
  -- `4 * (n! - 1) + 3` is `4 * n! - 1`, written so that its remainder is clear.
  obtain ⟨p, hp, hpN, hp3⟩ :=
    exists_prime_dvd_mod_four_eq_three (4 * (n.factorial - 1) + 3) (by omega)
  refine ⟨p, ?_, hp, hp3⟩
  by_contra hle
  -- If `p ≤ n`, then `p` divides both `4 * n! - 1` and `4 * n!`, so it divides 1.
  have hfact : p ∣ n.factorial := Nat.dvd_factorial hp.pos (by omega)
  have hsucc : p ∣ 4 * (n.factorial - 1) + 3 + 1 := by
    have heq : 4 * (n.factorial - 1) + 3 + 1 = 4 * n.factorial := by omega
    rw [heq]
    exact hfact.mul_left 4
  have hone : p ∣ 1 := (Nat.dvd_add_right hpN).mp hsucc
  exact hp.one_lt.ne' (Nat.dvd_one.mp hone)

end VibeMath
