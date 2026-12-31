import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem amc12b_2004_p3 (x y : ℕ) (h₀ : 2 ^ x * 3 ^ y = 1296) : x + y = 8 := by
  have hx : x < 11 := by
    by_contra! h
    have he : 2^11 ≤ 2^x := Nat.pow_le_pow_right (by decide) h
    have hpos : 0 < (3:ℕ)^y := by positivity
    have h' := Nat.mul_le_mul he (show 1 ≤ 3^y from hpos)
    norm_num [h₀] at h'
  have hy : y < 7 := by
    by_contra! h
    have he : 3^7 ≤ 3^y := Nat.pow_le_pow_right (by decide) h
    have hpos : 0 < (2:ℕ)^x := by positivity
    have h' := Nat.mul_le_mul (show 1 ≤ 2^x from hpos) he
    norm_num [h₀] at h'
  interval_cases x <;> interval_cases y <;> revert h₀ <;> decide
