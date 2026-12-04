import Mathlib

theorem putnam_1966_a1_quad_div (x y : ℤ) : (x + y) ^ 2 / 4 - (x - y) ^ 2 / 4 = x * y := by
  have h : (x + y) ^ 2 = (x - y) ^ 2 + x * y * 4 := by ring
  rw [h, Int.add_mul_ediv_right _ _ (by norm_num : (4 : ℤ) ≠ 0)]
  ring
