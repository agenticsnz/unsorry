import Mathlib

/-!
Goal `algebra-amgm-sumasqdivbsqgeqsumbdiva`:
For positive reals `a, b, c`, substituting `x = a / b`, `y = b / c`, `z = c / a`
turns `b / a + c / b + a / c` into `y * z + z * x + x * y`, and the inequality
reduces to `((x - y)^2 + (y - z)^2 + (z - x)^2) / 2 ≥ 0`.
-/

theorem algebra_amgm_sumasqdivbsqgeqsumbdiva (a b c : ℝ) (h₀ : 0 < a ∧ 0 < b ∧ 0 < c) :
    a ^ 2 / b ^ 2 + b ^ 2 / c ^ 2 + c ^ 2 / a ^ 2 ≥ b / a + c / b + a / c := by
  have ha : a ≠ 0 := h₀.1.ne'
  have hb : b ≠ 0 := h₀.2.1.ne'
  have hc : c ≠ 0 := h₀.2.2.ne'
  set x : ℝ := a / b
  set y : ℝ := b / c
  set z : ℝ := c / a
  have hba : b / a = y * z := by dsimp [y, z]; field_simp
  have hcb : c / b = z * x := by dsimp [z, x]; field_simp
  have hac : a / c = x * y := by dsimp [x, y]; field_simp
  have hx2 : a ^ 2 / b ^ 2 = x ^ 2 := by dsimp [x]; field_simp
  have hy2 : b ^ 2 / c ^ 2 = y ^ 2 := by dsimp [y]; field_simp
  have hz2 : c ^ 2 / a ^ 2 = z ^ 2 := by dsimp [z]; field_simp
  rw [hba, hcb, hac, hx2, hy2, hz2]
  nlinarith [sq_nonneg (x - y), sq_nonneg (y - z), sq_nonneg (z - x)]
