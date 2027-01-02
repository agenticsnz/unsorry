import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1966_p5 (x a : ℕ → ℝ) (h₀ : a 1 ≠ a 2) (h₁ : a 1 ≠ a 3) (h₂ : a 1 ≠ a 4)
  (h₃ : a 2 ≠ a 3) (h₄ : a 2 ≠ a 4) (h₅ : a 3 ≠ a 4) (h₆ : a 1 > a 2) (h₇ : a 2 > a 3)
  (h₈ : a 3 > a 4)
  (h₉ : abs (a 1 - a 2) * x 2 + abs (a 1 - a 3) * x 3 + abs (a 1 - a 4) * x 4 = 1)
  (h₁₀ : abs (a 2 - a 1) * x 1 + abs (a 2 - a 3) * x 3 + abs (a 2 - a 4) * x 4 = 1)
  (h₁₁ : abs (a 3 - a 1) * x 1 + abs (a 3 - a 2) * x 2 + abs (a 3 - a 4) * x 4 = 1)
  (h₁₂ : abs (a 4 - a 1) * x 1 + abs (a 4 - a 2) * x 2 + abs (a 4 - a 3) * x 3 = 1) :
  x 2 = 0 ∧ x 3 = 0 ∧ x 1 = 1 / abs (a 1 - a 4) ∧ x 4 = 1 / abs (a 1 - a 4) := by
  have h13 : a 3 < a 1 := lt_of_le_of_ne (h₇.le.trans h₆.le) h₁.symm
  have h24 : a 4 < a 2 := lt_of_le_of_ne (h₈.le.trans h₇.le) h₄.symm
  have h14 := h₈.trans h13
  rw [abs_of_pos (sub_pos.mpr h₆), abs_of_pos (sub_pos.mpr h13),
    abs_of_pos (sub_pos.mpr h14)] at h₉
  rw [abs_sub_comm (a 2) (a 1), abs_of_pos (sub_pos.mpr h₆),
    abs_of_pos (sub_pos.mpr h₇), abs_of_pos (sub_pos.mpr h24)] at h₁₀
  rw [abs_sub_comm (a 3) (a 1), abs_sub_comm (a 3) (a 2),
    abs_of_pos (sub_pos.mpr h13), abs_of_pos (sub_pos.mpr h₇),
    abs_of_pos (sub_pos.mpr h₈)] at h₁₁
  rw [abs_sub_comm (a 4) (a 1), abs_sub_comm (a 4) (a 2), abs_sub_comm (a 4) (a 3),
    abs_of_pos (sub_pos.mpr h14), abs_of_pos (sub_pos.mpr h24),
    abs_of_pos (sub_pos.mpr h₈)] at h₁₂
  have d12 : x 1 = x 2 + x 3 + x 4 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr h₀)
    linarith only [h₉, h₁₀]
  have d23 : x 1 + x 2 = x 3 + x 4 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr h₃)
    linarith only [h₁₀, h₁₁]
  have d34 : x 1 + x 2 + x 3 = x 4 := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr h₅)
    linarith only [h₁₁, h₁₂]
  have hx2 : x 2 = 0 := by linarith only [d12, d23]
  have hx3 : x 3 = 0 := by linarith only [d23, d34]
  have he : x 1 = x 4 := by linarith only [d12, hx2, hx3]
  rw [hx2, hx3, mul_zero, mul_zero, zero_add, zero_add] at h₉
  have hx4 : x 4 = 1 / abs (a 1 - a 4) := by
    rw [abs_of_pos (sub_pos.mpr h14), eq_div_iff (sub_ne_zero.mpr h₂), mul_comm]
    exact h₉
  exact ⟨hx2, hx3, he.trans hx4, hx4⟩
