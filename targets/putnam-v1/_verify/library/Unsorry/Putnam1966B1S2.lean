import Mathlib

theorem sq_sub_le_abs_sub (a b : ℝ) (ha : a ∈ Set.Icc (0:ℝ) 1) (hb : b ∈ Set.Icc (0:ℝ) 1) : (a - b) ^ 2 ≤ |a - b| := by
  rcases Set.mem_Icc.mp ha with ⟨ha1, ha2⟩
  rcases Set.mem_Icc.mp hb with ⟨hb1, hb2⟩
  have h1 : |a - b| ≤ 1 := by
    rw [abs_le]
    constructor <;> linarith
  have h2 : (a - b) ^ 2 = |a - b| ^ 2 := by rw [sq_abs, pow_two]
  rw [h2, pow_two]
  have h3 : |a - b| * |a - b| ≤ 1 * |a - b| := mul_le_mul_of_nonneg_right h1 (abs_nonneg (a - b))
  rw [one_mul] at h3
  exact h3
