import Mathlib

open Set Polynomial
abbrev putnam_1978_a3_solution : ℕ := 2

private lemma quotient_bound {x : ℝ} (hx : 0 < x) {k : ℕ} (hk : k ≤ 4) :
    x^k * (1 + x^2) ≤ 2 * (x^6 + 1) := by
  rw [mul_add, mul_one, ← pow_add]
  rcases le_total x 1 with h | h
  · have h₁ : x^k ≤ 1 := pow_le_one₀ hx.le h
    have h₂ : x^(k+2) ≤ 1 := pow_le_one₀ hx.le h
    linarith [show 0 ≤ x^6 by positivity]
  · have h₁ : x^k ≤ x^6 := pow_le_pow_right₀ h (by omega)
    have h₂ : x^(k+2) ≤ x^6 := pow_le_pow_right₀ h (by omega)
    linarith

private lemma flip_power {x y : ℝ} (hx : 0 < x) (hy : 0 < y) (k : ℕ) (hk : k ≤ 4) :
    (x^2)⁻¹ * ((x⁻¹)^k / (y / x^6)) = x^(4-k) / y := by
  rw [inv_pow]
  have he : x^6 = x^2 * x^k * x^(4-k) := by
    rw [← pow_add, ← pow_add, show 2 + k + (4-k) = 6 by omega]
  rw [he]
  field_simp

theorem putnam_1978_a3 (p : Polynomial ℝ)
    (hp : p = 2 * (X ^ 6 + 1) + 4 * (X ^ 5 + X) + 3 * (X ^ 4 + X ^ 2) + 5 * X ^ 3)
    (I : ℕ → ℝ)
    (hI : I = fun k ↦ ∫ x in Ioi 0, x ^ k / p.eval x) :
    IsLeast {y | ∃ k ∈ Ioo 0 5, I k = y} (I putnam_1978_a3_solution) := by
  let F (k : ℕ) (x : ℝ) := x^k / p.eval x
  have pos {x : ℝ} (hx : 0 < x) : 0 < p.eval x := by
    simp [hp]
    positivity
  have integr (k : ℕ) (hk : k ≤ 4) : MeasureTheory.IntegrableOn (F k) (Ioi 0) := by
    refine integrable_inv_one_add_sq.integrableOn.mono' ?_ ?_
    · unfold F
      exact ((measurable_id.pow_const k).div p.continuous.measurable).aestronglyMeasurable
    · filter_upwards [MeasureTheory.ae_restrict_mem measurableSet_Ioi] with x hx
      change 0 < x at hx
      have ph := pos hx
      change ‖x^k / p.eval x‖ ≤ (1 + x^2)⁻¹
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), inv_eq_one_div,
        div_le_div_iff₀ ph (by positivity), one_mul]
      refine (quotient_bound hx hk).trans ?_
      simp only [hp, eval_add, eval_mul, eval_pow, eval_X, eval_ofNat, eval_one]
      exact ((le_add_of_nonneg_right (by positivity)).trans
        (le_add_of_nonneg_right (by positivity))).trans (le_add_of_nonneg_right (by positivity))
  have eqI (k : ℕ) : I k = ∫ x in Ioi 0, F k x := by rw [hI]
  have flip (k : ℕ) (hk : k ≤ 4) : I k = I (4-k) := by
    rw [eqI, eqI, ← MeasureTheory.integral_comp_rpow_Ioi (F k) (by norm_num : (-1 : ℝ) ≠ 0)]
    apply MeasureTheory.setIntegral_congr_fun measurableSet_Ioi
    intro x hx
    change 0 < x at hx
    have he : p.eval x⁻¹ = p.eval x / x^6 := by
      simp only [hp, eval_add, eval_mul, eval_pow, eval_X, eval_ofNat, eval_one]
      field_simp
      ring
    simp only [smul_eq_mul, abs_neg, abs_one, one_mul,
      show (-1 : ℝ)-1 = -(2 : ℝ) by norm_num, Real.rpow_one,
      Real.rpow_neg hx.le, Real.rpow_two, F, he]
    exact flip_power hx (pos hx) k hk
  refine ⟨⟨2, by constructor <;> decide, rfl⟩, ?_⟩
  rintro _ ⟨k, hk, rfl⟩
  obtain ⟨lo, hi⟩ := hk
  have hk : k ≤ 4 := by omega
  have cmp : I 2 + I 2 ≤ I k + I (4-k) := by
    simp only [eqI]
    rw [← MeasureTheory.integral_add (integr 2 (by decide)) (integr 2 (by decide)),
      ← MeasureTheory.integral_add (integr k hk) (integr (4-k) (by omega))]
    apply MeasureTheory.setIntegral_mono_on
      ((integr 2 (by decide)).add (integr 2 (by decide)))
      ((integr k hk).add (integr (4-k) (by omega))) measurableSet_Ioi
    intro x hx
    change 0 < x at hx
    dsimp only [F, Pi.add_apply]
    rw [← add_div, ← add_div]
    apply div_le_div_of_nonneg_right _ (pos hx).le
    interval_cases k <;> norm_num <;>
      nlinarith [mul_nonneg hx.le (sq_nonneg (x-1)), sq_nonneg (x^2-1)]
  rw [← flip k hk] at cmp
  change I 2 ≤ I k
  linarith
