import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.Divisors

open Nat

/-- Complementary divisors of an integer congruent to `-1` cancel in pairs modulo 24. -/
theorem putnam_1969_b1 (n : ℕ) (hnpos : n > 0) (hn : 24 ∣ n + 1) :
    24 ∣ ∑ d ∈ divisors n, d := by
  have residues : ∀ a b : ZMod 24, a * b + 1 = 0 → a + b = 0 ∧ a ≠ b := by
    decide
  have complementary (d : ℕ) (hd : d ∈ divisors n) :
      (d : ZMod 24) + ↑(n / d) = 0 ∧ (d : ZMod 24) ≠ ↑(n / d) := by
    apply residues
    rw [← Nat.cast_mul, Nat.mul_div_cancel' (Nat.dvd_of_mem_divisors hd)]
    simpa only [Nat.cast_add, Nat.cast_one] using (ZMod.natCast_eq_zero_iff _ 24).mpr hn
  apply (ZMod.natCast_eq_zero_iff _ 24).mp
  rw [Nat.cast_sum]
  refine Finset.sum_involution (fun d _ => n / d) ?_ ?_ ?_ ?_
  · intro d hd
    exact (complementary d hd).1
  · intro d hd _ heq
    exact (complementary d hd).2 (congrArg (fun x : ℕ => (x : ZMod 24)) heq.symm)
  · intro d hd
    exact Nat.mem_divisors.mpr ⟨Nat.div_dvd_of_dvd (Nat.dvd_of_mem_divisors hd), hnpos.ne'⟩
  · intro d hd
    exact Nat.div_div_self (Nat.dvd_of_mem_divisors hd) hnpos.ne'
