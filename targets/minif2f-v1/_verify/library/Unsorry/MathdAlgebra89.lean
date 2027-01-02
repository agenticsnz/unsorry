import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_89 (b : ℝ) (h₀ : b ≠ 0) :
  (7 * b ^ 3) ^ 2 * (4 * b ^ 2) ^ (-(3 : ℤ)) = 49 / 64 := by
  rw [zpow_neg, show (4 * b ^ 2) ^ (3 : ℤ) = (4 * b ^ 2) ^ (3 : ℕ) from zpow_natCast _ 3]
  field_simp
  ring
