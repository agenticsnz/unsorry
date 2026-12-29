import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2016_p2 (x : ℝ) (h₀ : (10 : ℝ) ^ x * 100 ^ (2 * x) = 1000 ^ 5) : x = 3 := by
  have he : (10 : ℝ) ^ (x + (↑(2 : ℕ) : ℝ) * (2 * x)) = 10 ^ (↑(15 : ℕ) : ℝ) := by
    rw [Real.rpow_add (by norm_num : (0 : ℝ) < 10),
      Real.rpow_natCast_mul (by norm_num : (0 : ℝ) ≤ 10), Real.rpow_natCast]
    norm_num at h₀ ⊢
    exact h₀
  have h := (Real.rpow_right_inj (by norm_num : (0 : ℝ) < 10) (by norm_num)).mp he
  norm_num at h
  linarith
