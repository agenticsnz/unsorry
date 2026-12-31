import Mathlib

section

open Set Real MeasureTheory

-- The substitution x ↦ c (x - 1/x) takes the positive axis onto the whole line.
private lemma gaussianChange (c : ℝ) (hc : 0 < c) (G : ℝ → ℝ) :
    (∫ y in univ, G y) =
      ∫ x in Ioi 0, c * (1 + (x ^ 2)⁻¹) * G (c * (x - x⁻¹)) := by
  let u (x : ℝ) := c * (x - x⁻¹)
  have hder : ∀ x ∈ Ioi (0 : ℝ), HasDerivWithinAt u
      (c * (1 + (x ^ 2)⁻¹)) (Ioi 0) x := by
    intro x hx
    have hd := hasDerivAt_id' x
    have hi := hd.inv (show x ≠ 0 from (mem_Ioi.mp hx).ne')
    convert ((hd.sub hi).const_mul c).hasDerivWithinAt using 1
    simp [div_eq_mul_inv]
  have hmono : MonotoneOn u (Ioi 0) := by
    intro x hx y _ h
    exact mul_le_mul_of_nonneg_left (sub_le_sub h (inv_anti₀ (mem_Ioi.mp hx) h)) hc.le
  have him : u '' Ioi 0 = univ := by
    refine Set.eq_univ_of_forall fun y => ?_
    let a := y / c
    let x := (a + √(a ^ 2 + 4)) / 2
    have hs : √(a ^ 2 + 4) ^ 2 = a ^ 2 + 4 := Real.sq_sqrt (by positivity)
    have hx : 0 < x := by
      have h := Real.sqrt_pos.mpr (by positivity : 0 < a ^ 2 + 4)
      unfold x
      nlinarith
    refine ⟨x, hx, ?_⟩
    have he : x - x⁻¹ = a := by
      field_simp
      unfold x
      nlinarith
    rw [show u x = c * (x - x⁻¹) by rfl, he]
    exact mul_div_cancel₀ y hc.ne'
  rw [← him]
  exact integral_image_eq_integral_deriv_smul_of_monotoneOn measurableSet_Ioi hder hmono G

private lemma gaussianIntegral85 (fact : ∫ x in univ, exp (-x ^ 2) = √π) :
    (∫ t in Ioi 0, t ^ (-(1 : ℝ) / 2) * exp (-1985 * (t + t ^ (-(1 : ℝ))))) =
      √(π / 1985) * exp (-3970) := by
  let c := √(1985 : ℝ)
  have hc : 0 < c := by unfold c; positivity
  have hc2 : c ^ 2 = 1985 := Real.sq_sqrt (by norm_num)
  let f (x : ℝ) := exp (-1985 * (x ^ 2 + (x⁻¹) ^ 2))
  let g (x : ℝ) := (x ^ 2)⁻¹ * f x
  have hs : c * (∫ x in Ioi 0, f x + g x) = √π * exp (-3970) := by
    rw [← fact, ← integral_mul_const, ← integral_const_mul,
      gaussianChange c hc (fun x => exp (-x ^ 2) * exp (-3970))]
    refine setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    have hx' := mem_Ioi.mp hx
    rw [← Real.exp_add, mul_pow, hc2,
      show -((1985 : ℝ) * (x - x⁻¹) ^ 2) + -3970 =
        -1985 * (x ^ 2 + (x⁻¹) ^ 2) by field_simp; ring]
    unfold g f
    ring
  have hi : IntegrableOn (fun x => f x + g x) (Ioi 0) := by
    apply Integrable.of_integral_ne_zero
    intro h
    rw [h, mul_zero] at hs
    exact (by positivity : 0 < √π * exp (-3970)).ne hs
  have hf : IntegrableOn f (Ioi 0) := by
    refine hi.mono' (by unfold f; fun_prop) ?_
    filter_upwards with x
    have h : 0 ≤ f x := (Real.exp_pos _).le
    rw [Real.norm_eq_abs, abs_of_nonneg h]
    exact le_add_of_nonneg_right (mul_nonneg (by positivity) h)
  have hg : IntegrableOn g (Ioi 0) := by
    simpa [Pi.sub_def] using hi.sub hf
  have inv : (∫ x in Ioi 0, g x) = ∫ x in Ioi 0, f x := by
    rw [← integral_comp_rpow_Ioi f (by norm_num : (-1 : ℝ) ≠ 0)]
    refine setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    have hx' := mem_Ioi.mp hx
    rw [show (-1 : ℝ) - 1 = -2 by norm_num, Real.rpow_neg hx'.le, Real.rpow_two,
      Real.rpow_neg_one, abs_neg, abs_one, one_mul, smul_eq_mul]
    simp [g, f, add_comm]
  have sq : (∫ t in Ioi 0, t ^ (-(1 : ℝ) / 2) * exp (-1985 * (t + t ^ (-(1 : ℝ))))) =
      ∫ x in Ioi 0, 2 * f x := by
    rw [← integral_comp_rpow_Ioi _ (by norm_num : (2 : ℝ) ≠ 0)]
    refine setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    have hx' := mem_Ioi.mp hx
    rw [show (2 : ℝ) - 1 = 1 by norm_num, Real.rpow_one, Real.rpow_two,
      Real.rpow_neg_one, Real.rpow_div_two_eq_sqrt _ (sq_nonneg x), Real.sqrt_sq hx'.le,
      Real.rpow_neg_one, abs_of_pos (by norm_num : (0 : ℝ) < 2), smul_eq_mul, ← inv_pow]
    unfold f
    field_simp
  rw [integral_add hf hg, inv] at hs
  rw [sq, integral_const_mul, Real.sqrt_div Real.pi_pos.le]
  change 2 * _ = √π / c * exp (-3970)
  field_simp
  linarith

end

open Set Filter Topology Real Polynomial Function
noncomputable abbrev putnam_1985_b5_solution : ℝ := sqrt (Real.pi / 1985) * exp (-3970)

theorem putnam_1985_b5 (fact : ∫ x in univ, exp (- x ^ 2) = sqrt (Real.pi))
: (∫ t in Set.Ioi 0, t ^ (- (1 : ℝ) / 2) * exp (-1985 * (t + t ^ (-(1 : ℝ)))) = putnam_1985_b5_solution) := by
  exact gaussianIntegral85 fact
