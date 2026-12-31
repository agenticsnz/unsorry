import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_509 :
  Real.sqrt ((5 / Real.sqrt 80 + Real.sqrt 845 / 9 + Real.sqrt 45) / Real.sqrt 5) = 13 / 6 := by
  have h : ∀ x y : ℝ, 0 ≤ y → x = y ^ 2 * 5 → Real.sqrt x = y * Real.sqrt 5 := by
    intro x y hy hx
    rw [hx, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hy]
  rw [h 80 4 (by norm_num) (by norm_num), h 845 13 (by norm_num) (by norm_num),
    h 45 3 (by norm_num) (by norm_num)]
  apply (Real.sqrt_eq_iff_eq_sq (by positivity) (by positivity)).2
  have h₅ : (Real.sqrt 5) ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have hp : 0 < Real.sqrt 5 := by positivity
  field_simp
  nlinarith
