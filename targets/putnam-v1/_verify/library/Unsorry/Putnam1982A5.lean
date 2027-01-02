import Mathlib

theorem putnam_1982_a5 (a b c d : ℤ)
(hpos : a > 0 ∧ b > 0 ∧ c > 0 ∧ d > 0)
(hac : a + c ≤ 1982)
(hfrac : (a : ℝ) / b + (c : ℝ) / d < 1)
: (1 - (a : ℝ) / b - (c : ℝ) / d > 1 / 1983 ^ 3) := by
  wlog hbd : b ≤ d generalizing a b c d
  · have h := this c d a b ⟨hpos.2.2.1, hpos.2.2.2, hpos.1, hpos.2.1⟩
      (by omega) (by linarith) (by omega)
    linarith
  obtain ⟨ha, hb, hc, hd⟩ := hpos
  by_cases h : 1983 ≤ b
  · -- Both denominators are large.
    have h1 : (a : ℝ) / b ≤ a / 1983 :=
      div_le_div_of_nonneg_left (by positivity) (by norm_num) (by exact_mod_cast h)
    have h2 : (c : ℝ) / d ≤ c / 1983 :=
      div_le_div_of_nonneg_left (by positivity) (by norm_num) (by exact_mod_cast h.trans hbd)
    have h3 : (a : ℝ) + c ≤ 1982 := by exact_mod_cast hac
    linarith
  -- Otherwise control the larger denominator by the positive integer gap.
  have hi : a * d + c * b < b * d := by
    field_simp at hfrac
    rw [mul_comm c b]
    exact_mod_cast hfrac
  let N := b * d - a * d - c * b
  have hn : 1 ≤ N := by unfold N; omega
  have hab : 1 ≤ b - a := by
    by_contra! hh
    nlinarith [mul_le_mul_of_nonneg_right (show b ≤ a by omega) hd.le]
  have hcd : c * b ≤ 1982 * 1982 :=
    mul_le_mul (by omega) (by omega) hb.le (by norm_num)
  have hdn : d ≤ (1982 * 1982 + 1) * N := by
    have hdn' : d ≤ N + c * b := by
      unfold N
      nlinarith [mul_le_mul_of_nonneg_right hab hd.le]
    linarith
  have hprod : b * d < 1983 ^ 3 * N := by
    linarith [mul_le_mul_of_nonneg_right (show b ≤ 1982 by omega) hd.le]
  unfold N at hprod
  rify at hprod
  field_simp
  linarith
