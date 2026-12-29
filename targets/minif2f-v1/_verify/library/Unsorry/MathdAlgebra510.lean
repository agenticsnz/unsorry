import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_510 (x y : ℝ) (h₀ : x + y = 13) (h₁ : x * y = 24) :
  Real.sqrt (x ^ 2 + y ^ 2) = 11 := by
  have he : x ^ 2 + y ^ 2 = (11 : ℝ) ^ 2 := by
    nlinarith only [congrArg (fun t : ℝ => t ^ 2) h₀, h₁]
  rw [he, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 11)]
