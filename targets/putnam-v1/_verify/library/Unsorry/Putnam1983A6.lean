import Mathlib

section

open Filter Topology Real MeasureTheory intervalIntegral

private noncomputable def P83 (x : ℝ) := ∫ y in (0:ℝ)..x, exp (y^3)

private lemma dp83 (x : ℝ) : HasDerivAt P83 (exp (x^3)) x := by
  have h : Continuous (fun y : ℝ => exp (y^3)) := by fun_prop
  exact integral_hasDerivAt_right (h.intervalIntegrable _ _)
    h.aestronglyMeasurable.stronglyMeasurableAtFilter h.continuousAt

private lemma cp83 : Continuous P83 := continuous_iff_continuousAt.mpr
  (fun x => (dp83 x).continuousAt)

private lemma bp83 {x : ℝ} (hx : 0 ≤ x) : x ≤ P83 x ∧ P83 x ≤ x * exp (x^3) := by
  have h : Continuous (fun y : ℝ => exp (y^3)) := by fun_prop
  constructor
  · have hl := integral_mono_on (μ := volume) hx (f := fun _ => (1:ℝ)) intervalIntegral.intervalIntegrable_const
      (h.intervalIntegrable _ _) (fun y hy => one_le_exp_iff.mpr (pow_nonneg hy.1 _))
    simpa [P83] using hl
  · have hu := integral_mono_on (μ := volume) hx (h.intervalIntegrable _ _)
      (g := fun _ => exp (x^3)) intervalIntegral.intervalIntegrable_const
      (fun y hy => exp_le_exp.mpr (pow_le_pow_left₀ hy.1 hy.2 _))
    simpa [P83] using hu

private lemma split83 (a : ℝ) :
    (∫ x in (0:ℝ)..a, ∫ y in (0:ℝ)..(a-x), exp (x^3+y^3)) =
    P83 (a/2)^2 + 2 * ∫ y in (0:ℝ)..(a/2), exp ((a-y)^3)*P83 y := by
  let f (x : ℝ) := exp (x^3)*P83 (a-x)
  let g (x : ℝ) := exp ((a-x)^3)*P83 x
  have cf : Continuous f := by unfold f; have := cp83; fun_prop
  have cg : Continuous g := by unfold g; have := cp83; fun_prop
  have hd (x : ℝ) : HasDerivAt (fun t => P83 t * P83 (a-t)) (f x - g x) x := by
    have ha := (dp83 (a-x)).comp x ((hasDerivAt_id' x).const_sub a)
    convert (dp83 x).mul ha using 1
    dsimp [f,g]
    ring
  have hi := integral_eq_sub_of_hasDerivAt (a := 0) (b := a/2) (fun t _ => hd t)
    ((cf.sub cg).intervalIntegrable _ _)
  have h0 : P83 0 = 0 := by simp [P83]
  rw [integral_sub (cf.intervalIntegrable _ _) (cg.intervalIntegrable _ _),
    show a-a/2 = a/2 by ring,h0,zero_mul] at hi
  have hh : (∫ x in (0:ℝ)..a, ∫ y in (0:ℝ)..(a-x), exp (x^3+y^3)) =
      ∫ x in (0:ℝ)..a, f x := by
    simp_rw [exp_add,intervalIntegral.integral_const_mul]
    rfl
  have he : (∫ x in (0:ℝ)..(a/2), g x) = ∫ x in (a/2)..a, f x := by
    have h := integral_comp_sub_left (a := 0) (b := a/2) f a
    rw [show a-a/2 = a/2 by ring,sub_zero] at h
    simpa [f,g] using h
  rw [hh,← integral_add_adjacent_intervals (cf.intervalIntegrable 0 (a/2))
    (cf.intervalIntegrable (a/2) a),← he]
  change _ = _ + 2 * ∫ x in (0:ℝ)..(a/2), g x
  linarith

private noncomputable def L83 (a y : ℝ) := a^4*y*exp (-3*(a^2*y))
private noncomputable def J83 (a y : ℝ) := a^4 / exp (a^3) * (exp ((a-y)^3) * P83 y)
private noncomputable def E83 (a y : ℝ) := 18/a * exp (-(a^2*y)/2)

private lemma diff83 {s b : ℝ} (hb : 0 ≤ b) (h : b ≤ 3*s/2) :
    exp (-3*s+b) ≤ exp (-3*s) + b*exp (-3*s/2) := by
  have hl := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (-b)) (exp_pos (-3*s+b)).le
  rw [← exp_add,show -3*s+b + -b = -3*s by ring] at hl
  have hu := mul_le_mul_of_nonneg_left (exp_le_exp.mpr (show -3*s+b ≤ -3*s/2 by linarith)) hb
  linarith

private lemma err83 {a y : ℝ} (ha : 0 < a) (hy : 0 ≤ y) :
    a^4*y * ((3*a*y^2)*exp (-3*(a^2*y)/2)) ≤ E83 a y := by
  let s := a^2*y
  have h := Real.pow_div_factorial_le_exp _ (show 0 ≤ s by dsimp [s]; positivity) 3
  norm_num [Nat.factorial] at h
  have hm : s^3 * exp (-s) ≤ 6 := by
    rw [exp_neg,← div_eq_mul_inv,div_le_iff₀ (exp_pos s)]
    linarith
  calc
    _ = (3/a * exp (-s/2)) * (s^3 * exp (-s)) := by
      rw [mul_mul_mul_comm (3/a),← exp_add,show -s/2 + -s = -3*s/2 by ring]
      dsimp [s]
      field_simp
    _ ≤ (3/a * exp (-s/2)) * 6 := mul_le_mul_of_nonneg_left hm (by positivity)
    _ = E83 a y := by dsimp [s,E83]; ring

private lemma compare83 {a y : ℝ} (ha : 0 < a) (hy : y ∈ Set.Icc 0 (a/2)) :
    L83 a y ≤ J83 a y ∧ J83 a y ≤ L83 a y + E83 a y := by
  obtain ⟨hy,hya⟩ := hy
  have hl : -3*(a^2*y) ≤ (a-y)^3 - a^3 := by
    nlinarith [mul_nonneg (sq_nonneg y) (show 0 ≤ 3*a-y by linarith)]
  have hu : 3*a*y^2 ≤ 3*(a^2*y)/2 := by
    nlinarith [mul_nonneg (show 0 ≤ a*y by positivity) (show 0 ≤ a-2*y by linarith)]
  have he : J83 a y = a^4 * P83 y * exp ((a-y)^3 - a^3) := by
    rw [exp_sub,J83]
    ring
  rw [he]
  constructor
  · apply mul_le_mul (mul_le_mul_of_nonneg_left (bp83 hy).1 (by positivity))
      (exp_le_exp.mpr hl) (by positivity) (by exact mul_nonneg (by positivity) (hy.trans (bp83 hy).1))
  calc
    _ ≤ a^4 * (y*exp (y^3)) * exp ((a-y)^3 - a^3) :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (bp83 hy).2 (by positivity))
        (exp_pos _).le
    _ = a^4*y * exp (-3*(a^2*y)+3*a*y^2) := by
      rw [← mul_assoc, mul_assoc _ (exp _), ← exp_add]
      congr 2
      ring
    _ ≤ a^4*y * (exp (-3*(a^2*y)) + 3*a*y^2*exp (-3*(a^2*y)/2)) :=
      mul_le_mul_of_nonneg_left (diff83 (by positivity) hu) (by positivity)
    _ ≤ _ := by rw [mul_add]; exact add_le_add le_rfl (err83 ha hy)

private lemma evalL83 (a : ℝ) :
    (∫ y in (0:ℝ)..a/2, L83 a y) = 1/9 - (3*a^3/2+1)/9 * exp (-(3*a^3/2)) := by
  let f (y : ℝ) := -(3*(a^2*y)+1)/9 * exp (-3*(a^2*y))
  have h (y : ℝ) : HasDerivAt f (L83 a y) y := by
    have hd := (hasDerivAt_id' y).const_mul (a^2)
    convert ((((hd.const_mul 3).add_const 1).neg).div_const 9).mul
      ((hd.const_mul (-3)).exp) using 1
    dsimp only [L83,Pi.neg_apply]
    ring
  have hc : Continuous (L83 a) := by unfold L83; fun_prop
  rw [integral_eq_sub_of_hasDerivAt (fun y _ => h y) (hc.intervalIntegrable _ _)]
  dsimp [f]
  rw [show -3*(a^2*(a/2)) = -(3*a^3/2) by ring]
  simp only [mul_zero,exp_zero]
  ring

private lemma evalE83 {a : ℝ} (ha : 0 < a) :
    (∫ y in (0:ℝ)..a/2, E83 a y) ≤ 36/a^3 := by
  let f (y : ℝ) := -(36/a^3) * exp (-(a^2*y)/2)
  have h (y : ℝ) : HasDerivAt f (E83 a y) y := by
    have hd := (hasDerivAt_id' y).const_mul (a^2)
    convert ((hd.neg.div_const 2).exp.const_mul (-(36/a^3))) using 1
    dsimp only [E83,Pi.neg_apply]
    field_simp
    ring
  have hc : Continuous (E83 a) := by unfold E83; fun_prop
  rw [integral_eq_sub_of_hasDerivAt (fun y _ => h y) (hc.intervalIntegrable _ _)]
  simp only [f,mul_zero,neg_zero,zero_div,exp_zero,mul_one]
  have : 0 ≤ 36/a^3 * exp (-(a^2*(a/2))/2) := by positivity
  linarith

private lemma small83 {a : ℝ} (ha : 1 ≤ a) :
    (3*a^3/2+1)/9 * exp (-(3*a^3/2)) ≤ 1/a^3 := by
  have hp : 0 < a := by linarith
  have hc : 1 ≤ a^3 := one_le_pow₀ ha
  have h := Real.pow_div_factorial_le_exp _ (show 0 ≤ 3*a^3/2 by positivity) 2
  norm_num [Nat.factorial] at h
  rw [exp_neg,← div_eq_mul_inv,div_le_div_iff₀ (exp_pos _) (by positivity)]
  nlinarith [mul_le_mul_of_nonneg_left hc (show 0 ≤ a^3 by positivity)]

private lemma box83 {a : ℝ} (ha : 0 < a) :
    a^4 / exp (a^3) * (P83 (a/2))^2 ≤ 4/a^3 := by
  have hp : 0 ≤ a/2 := by positivity
  have h := Real.pow_div_factorial_le_exp _ (show 0 ≤ 3*a^3/4 by positivity) 3
  norm_num [Nat.factorial] at h
  calc
    _ ≤ a^4 / exp (a^3) * ((a/2)*exp ((a/2)^3))^2 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hp.trans (bp83 hp).1) (bp83 hp).2 _)
        (by positivity)
    _ = (a^6/4) / exp (3*a^3/4) := by
      rw [mul_pow,sq (exp _),← exp_add, show (a/2)^3+(a/2)^3 = a^3-3*a^3/4 by ring,
        exp_sub]
      field_simp
      ring
    _ ≤ _ := by
      rw [div_le_div_iff₀ (exp_pos _) (by positivity)]
      nlinarith [show 0 ≤ a^9 by positivity]

end

open Nat Filter Topology Real
noncomputable abbrev putnam_1983_a6_solution : ℝ := 2 / 9

theorem putnam_1983_a6 (F : ℝ → ℝ)
(hF : F = fun a ↦ (a ^ 4 / exp (a ^ 3)) * ∫ x in (0)..a, ∫ y in (0)..(a - x), exp (x ^ 3 + y ^ 3))
: (Tendsto F atTop (𝓝 putnam_1983_a6_solution)) := by
  have hb : ∀ᶠ a : ℝ in atTop, ‖F a - 2/9‖ ≤ 80/a^3 := by
    filter_upwards [eventually_ge_atTop (1:ℝ)] with a ha
    have hp : 0 < a := by linarith
    have hl : Continuous (L83 a) := by unfold L83; fun_prop
    have hj : Continuous (J83 a) := by unfold J83; have := cp83; fun_prop
    have he : Continuous (E83 a) := by unfold E83; fun_prop
    have ht : (0:ℝ) ≤ a/2 := by positivity
    have hb := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
      (hl.intervalIntegrable _ _) (hj.intervalIntegrable _ _)
      (fun _ hy => (compare83 hp hy).1)
    have hu := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) ht
      (hj.intervalIntegrable _ _) ((hl.add he).intervalIntegrable _ _)
      (fun _ hy => (compare83 hp hy).2)
    rw [intervalIntegral.integral_add (hl.intervalIntegrable _ _) (he.intervalIntegrable _ _),
      evalL83] at hu
    rw [evalL83] at hb
    have hF' : F a = a^4/exp (a^3)*P83 (a/2)^2 + 2 * ∫ x in (0:ℝ)..a/2, J83 a x := by
      rw [hF]
      dsimp only
      rw [split83]
      unfold J83
      rw [intervalIntegral.integral_const_mul]
      ring
    have hn : 0 ≤ a^4/exp (a^3)*P83 (a/2)^2 := by positivity
    have hm : 0 ≤ (3*a^3/2+1)/9 * exp (-(3*a^3/2)) := by positivity
    have hpos : 0 < 1/a^3 := by positivity
    rw [hF', Real.norm_eq_abs,abs_le]
    have h₁ := small83 ha
    have h₂ := box83 hp
    have h₃ := evalE83 hp
    rw [show 4/a^3 = 4*(1/a^3) by ring] at h₂
    rw [show 36/a^3 = 36*(1/a^3) by ring] at h₃
    rw [show 80/a^3 = 80*(1/a^3) by ring]
    constructor
    · linarith only [hb,h₁,hpos,hn]
    · linarith only [hu,h₂,h₃,hpos,hm]
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  exact squeeze_zero' (Eventually.of_forall (fun _ => norm_nonneg _)) hb
    (tendsto_const_nhds.div_atTop (tendsto_pow_atTop (by decide : 3 ≠ 0)))
