import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem imo_1973_p3 (a b : ℝ) (h₀ : ∃ x, x ^ 4 + a * x ^ 3 + b * x ^ 2 + a * x + 1 = 0) :
  4 / 5 ≤ a ^ 2 + b ^ 2 := by
  rcases h₀ with ⟨x, hx⟩
  have hx0 : x ≠ 0 := by
    rintro rfl
    norm_num at hx
  have h1 : a * x * (x ^ 2 + 1) + b * x ^ 2 = -(x ^ 4 + 1) := by
    linear_combination hx
  have hkey : (5 * (a ^ 2 + b ^ 2) - 4) * (((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2) =
      5 * (a * x ^ 2 - b * x * (x ^ 2 + 1)) ^ 2 +
        (x ^ 2 - 1) ^ 2 * (5 * x ^ 4 + 6 * x ^ 2 + 5) := by
    calc (5 * (a ^ 2 + b ^ 2) - 4) * (((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2)
        = 5 * (a * x * (x ^ 2 + 1) + b * x ^ 2) ^ 2 +
            5 * (a * x ^ 2 - b * x * (x ^ 2 + 1)) ^ 2 -
            4 * (((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2) := by ring
      _ = 5 * (-(x ^ 4 + 1)) ^ 2 +
            5 * (a * x ^ 2 - b * x * (x ^ 2 + 1)) ^ 2 -
            4 * (((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2) := by rw [h1]
      _ = 5 * (a * x ^ 2 - b * x * (x ^ 2 + 1)) ^ 2 +
            (x ^ 2 - 1) ^ 2 * (5 * x ^ 4 + 6 * x ^ 2 + 5) := by ring
  have hpos : 0 < ((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2 :=
    mul_pos (by positivity) (sq_pos_of_ne_zero hx0)
  have hnn : 0 ≤ (5 * (a ^ 2 + b ^ 2) - 4) * (((x ^ 2 + 1) ^ 2 + x ^ 2) * x ^ 2) := by
    rw [hkey]
    positivity
  have h5 : 0 ≤ 5 * (a ^ 2 + b ^ 2) - 4 := nonneg_of_mul_nonneg_left hnn hpos
  linarith
