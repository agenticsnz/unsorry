import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Real.Basic

/-- Twice the sum of the positive parts minus the signed sum is the total absolute sum. -/
theorem putnam_1966_b1_proj_y_abs_split (n : ℕ) (f : Fin n → ℝ) :
    ∑ i : Fin n, |f i| = 2 * (∑ i : Fin n, max (f i) 0) - (∑ i : Fin n, f i) := by
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  rcases le_total 0 (f i) with h | h
  · rw [abs_of_nonneg h, max_eq_left h, two_mul, add_sub_cancel_right]
  · rw [abs_of_nonpos h, max_eq_right h, mul_zero, zero_sub]
