import Mathlib

theorem putnam_1993_a5 : ¬Irrational ((∫ x in Set.Ioo (-100) (-10), (((x ^ 2 - x) / (x ^ 3 - 3 * x + 1)) ^ 2)) + (∫ x in Set.Ioo (1 / 101) (1 / 11), (((x ^ 2 - x) / (x ^ 3 - 3 * x + 1)) ^ 2)) + (∫ x in Set.Ioo (101 / 100) (11 / 10), (((x ^ 2 - x) / (x ^ 3 - 3 * x + 1)) ^ 2))) := by
  let I := Set.uIcc (-100 : ℝ) (-10)
  let D (x : ℝ) := x^3-3*x+1
  let F (x : ℝ) := ((x^2-x)/D x)^2
  let u (x : ℝ) := 1/(1-x)
  let v (x : ℝ) := 1-1/x
  let du (x : ℝ) := 1/(1-x)^2
  let dv (x : ℝ) := 1/x^2
  have xn (x : ℝ) (hx : x ∈ I) : x ≤ -10 := by
    rw [show I = Set.Icc (-100 : ℝ) (-10) from Set.uIcc_of_le (by norm_num)] at hx
    exact hx.2
  have h0 (x : ℝ) (hx : x ∈ I) : x ≠ 0 := by linarith [xn x hx]
  have h1 (x : ℝ) (hx : x ∈ I) : 1-x ≠ 0 := by linarith [xn x hx]
  have hd (x : ℝ) (hx : x ∈ I) : D x ≠ 0 := by
    have ho := xn x hx
    have hsq : 100 ≤ x^2 := by nlinarith
    unfold D
    nlinarith [mul_nonpos_of_nonpos_of_nonneg (show x ≤ 0 by linarith) (sub_nonneg.mpr hsq)]
  have U (x : ℝ) (hx : x ∈ I) : D (u x) = -D x / (1-x)^3 := by
    have := h1 x hx
    unfold D u
    field_simp
    ring
  have V (x : ℝ) (hx : x ∈ I) : D (v x) = -D x / x^3 := by
    have := h0 x hx
    unfold D v
    field_simp
    ring
  have cont (x : ℝ) (hx : D x ≠ 0) : ContinuousAt F x := by
    unfold F
    have hc : Continuous D := by unfold D; fun_prop
    exact ((show ContinuousAt (fun x : ℝ => x^2-x) x by fun_prop).div hc.continuousAt hx).pow 2
  have hu (x : ℝ) (hx : x ∈ I) : HasDerivAt u (du x) x := by
    simpa [u,du,one_div] using (((hasDerivAt_id' x).const_sub 1).inv (h1 x hx))
  have hv (x : ℝ) (hx : x ∈ I) : HasDerivAt v (dv x) x := by
    simpa [v,dv,one_div,neg_div] using (((hasDerivAt_id' x).inv (h0 x hx)).const_sub 1)
  have cu : ContinuousOn du I := by
    unfold du
    exact continuousOn_const.div (by fun_prop) (fun x hx => pow_ne_zero _ (h1 x hx))
  have cv : ContinuousOn dv I := by
    unfold dv
    exact continuousOn_const.div (by fun_prop) (fun x hx => pow_ne_zero _ (h0 x hx))
  have fu : ContinuousOn F (u '' I) := by
    rintro _ ⟨x,hx,rfl⟩
    exact (cont _ (by rw [U x hx]; exact div_ne_zero (neg_ne_zero.mpr (hd x hx)) (pow_ne_zero _ (h1 x hx)))).continuousWithinAt
  have fv : ContinuousOn F (v '' I) := by
    rintro _ ⟨x,hx,rfl⟩
    exact (cont _ (by rw [V x hx]; exact div_ne_zero (neg_ne_zero.mpr (hd x hx)) (pow_ne_zero _ (h0 x hx)))).continuousWithinAt
  have c0 : ContinuousOn F I := fun x hx => (cont _ (hd x hx)).continuousWithinAt
  have c1 := (fu.comp (HasDerivAt.continuousOn hu) (Set.mapsTo_image u I)).mul cu
  have c2 := (fv.comp (HasDerivAt.continuousOn hv) (Set.mapsTo_image v I)).mul cv
  -- The two substitutions make the combined integrand a rational derivative.
  let H (x : ℝ) := (x-x^2)/D x
  let W (x : ℝ) := F x + (F ∘ u) x * du x + (F ∘ v) x * dv x
  have derivH (x : ℝ) (hx : x ∈ I) : HasDerivAt H (W x) x := by
    have ha := h0 x hx
    have hb := h1 x hx
    have hc := hd x hx
    have hh := hasDerivAt_id' x
    have hD := (((hh.pow 3).sub (hh.const_mul 3)).add_const 1)
    convert ((hh.sub (hh.pow 2)).div hD hc) using 1
    simp only [W,Function.comp_apply,F,U x hx,V x hx,du,dv,Pi.sub_apply,Pi.pow_apply]
    unfold u v
    have e : x^3 - 3*x + 1 ≠ 0 := hc
    unfold D
    push_cast
    field_simp
    ring
  have A := intervalIntegral.integral_comp_mul_deriv' hu cu fu
  have B := intervalIntegral.integral_comp_mul_deriv' hv cv fv
  rw [show u (-100) = 1/101 by norm_num [u], show u (-10) = 1/11 by norm_num [u]] at A
  rw [show v (-100) = 101/100 by norm_num [v], show v (-10) = 11/10 by norm_num [v]] at B
  have cvt (a b : ℝ) (h : a ≤ b) :
      (∫ x in Set.Ioo a b, F x) = ∫ x in a..b, F x := by
    rw [intervalIntegral.integral_of_le h, MeasureTheory.integral_Ioc_eq_integral_Ioo]
  change ¬Irrational ((∫ x in Set.Ioo (-100) (-10), F x) +
    (∫ x in Set.Ioo (1/101) (1/11), F x) + (∫ x in Set.Ioo (101/100) (11/10), F x))
  rw [cvt _ _ (by norm_num),cvt _ _ (by norm_num),cvt _ _ (by norm_num),← A,← B,
    ← intervalIntegral.integral_add c0.intervalIntegrable c1.intervalIntegrable,
    ← intervalIntegral.integral_add (c0.add c1).intervalIntegrable c2.intervalIntegrable,
    intervalIntegral.integral_eq_sub_of_hasDerivAt derivH
      ((c0.add c1).add c2).intervalIntegrable]
  intro he
  exact he.ne_rat (11131110/107634259) (by norm_num [H,D])
