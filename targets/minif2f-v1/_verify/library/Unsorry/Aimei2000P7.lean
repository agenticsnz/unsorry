import Mathlib

/-!
Goal `aimei-2000-p7` (AIME I 2000, Problem 7):
For positive reals `x, y, z` with `x * y * z = 1`, `x + 1 / z = 5`, `y + 1 / x = 29`,
and `z + 1 / y = m` (`m : ℚ`, `0 < m`), we have `m = 1 / 4`, so `m.den + m.num = 5`.
-/

theorem aimei_2000_p7 (x y z : ℝ) (m : ℚ) (h₀ : 0 < x ∧ 0 < y ∧ 0 < z) (h₁ : x * y * z = 1)
    (h₂ : x + 1 / z = 5) (h₃ : y + 1 / x = 29) (h₄ : z + 1 / y = m) (_h₅ : 0 < m) :
    ↑m.den + m.num = 5 := by
  have hx : x ≠ 0 := h₀.1.ne'
  have hy : y ≠ 0 := h₀.2.1.ne'
  have hz : z ≠ 0 := h₀.2.2.ne'
  have hprod : (x + 1 / z) * (y + 1 / x) * (z + 1 / y) =
      x * y * z + 1 / (x * y * z) + (x + 1 / z) + (y + 1 / x) + (z + 1 / y) := by
    field_simp
    ring
  rw [h₁, h₂, h₃, h₄] at hprod
  have hm_real : (m : ℝ) = ((1 / 4 : ℚ) : ℝ) := by
    norm_num at hprod ⊢
    linarith
  have hm : m = 1 / 4 := Rat.cast_injective hm_real
  subst hm
  norm_num
