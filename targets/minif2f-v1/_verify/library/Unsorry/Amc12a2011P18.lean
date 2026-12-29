import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2011_p18 (x y : ℝ) (h₀ : abs (x + y) + abs (x - y) = 2) :
  x ^ 2 - 6 * x + y ^ 2 ≤ 8 := by
  have h₁ := le_abs_self (x + y)
  have h₂ := neg_le_abs (x + y)
  have h₃ := le_abs_self (x - y)
  have h₄ := neg_le_abs (x - y)
  have hx : -1 ≤ x ∧ x ≤ 1 := by constructor <;> linarith
  have hy : -1 ≤ y ∧ y ≤ 1 := by constructor <;> linarith
  have hs (t : ℝ) (ht : -1 ≤ t ∧ t ≤ 1) : t ^ 2 ≤ 1 := by
    nlinarith only [mul_nonneg (sub_nonneg.mpr ht.1) (sub_nonneg.mpr ht.2)]
  linarith only [hs x hx, hs y hy, hx.1]
