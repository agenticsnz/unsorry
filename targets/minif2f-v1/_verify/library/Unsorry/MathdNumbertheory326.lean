import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_326 (n : ℤ) (h₀ : (n - 1) * n * (n + 1) = 720 ) : n + 1 = 10 := by
  have h : (n - 9) * (n ^ 2 + 9 * n + 80) = 0 := by
    linarith only [h₀]
  have hp : 0 < n ^ 2 + 9 * n + 80 := by
    linarith only [sq_nonneg (2 * n + 9)]
  have hn := (mul_eq_zero.mp h).resolve_right hp.ne'
  omega
