import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_234 (d : ℝ) (h₀ : 27 / 125 * d = 9 / 25) : 3 / 5 * d ^ 3 = 25 / 9 := by
  have hd : d = 5 / 3 := by linarith
  rw [hd]
  norm_num
