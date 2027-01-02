import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_48 (b : ℕ) (h₀ : 0 < b) (h₁ : 3 * b ^ 2 + 2 * b + 1 = 57) : b = 4 := by
  have he : (3 * b + 14) * b = (3 * b + 14) * 4 := by
    nlinarith only [h₁]
  have hp : 0 < 3 * b + 14 := Nat.add_pos_left (Nat.mul_pos (by decide) h₀) _
  exact mul_left_cancel₀ hp.ne' he
