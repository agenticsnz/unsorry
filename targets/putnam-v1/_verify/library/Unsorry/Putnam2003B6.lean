import Mathlib

section

open MeasureTheory

private noncomputable def signBit (u : ℝ) : ℝ := if 0 ≤ u then 1 else -1

private lemma signBit_mul (u : ℝ) : signBit u * u = |u| := by
  by_cases h : 0 ≤ u
  · simp [signBit, h, abs_of_nonneg h]
  · simp [signBit, h, abs_of_neg (lt_of_not_ge h)]

private lemma signIntegrable {f : ℝ → ℝ} (hf : Continuous f) :
    IntervalIntegrable (fun x => signBit (f x)) volume 0 1 := by
  have h : Measurable (fun x => signBit (f x)) :=
    Measurable.ite (measurableSet_le measurable_const hf.measurable)
      measurable_const measurable_const
  refine (intervalIntegrable_const (c := (1 : ℝ))).mono_fun h.aestronglyMeasurable ?_
  exact Filter.Eventually.of_forall fun x => by
    simp only [Real.norm_eq_abs, signBit]
    split <;> norm_num

private noncomputable def slopeWeight (m a : ℝ) := 1 + m / (1 + |m|) ^ 2 * (a - m)

private lemma weightBound (m u v : ℝ) :
    |signBit u + slopeWeight m (signBit u) * (signBit v - m)| ≤ 2 := by
  unfold signBit slopeWeight
  rw [abs_le]
  rcases le_total 0 m with hm | hm
  · rw [abs_of_nonneg hm]
    have hd : 0 < 1 + m := by linarith
    split_ifs <;> constructor <;> field_simp <;> nlinarith
  · rw [abs_of_nonpos hm]
    have hd : 0 < 1 + -m := by linarith
    split_ifs <;> constructor <;> field_simp <;> nlinarith

private lemma innerEstimate {f : ℝ → ℝ} (hf : Continuous f) (u : ℝ)
    (m : ℝ) (hm : (∫ y in (0 : ℝ)..1, signBit (f y)) = m) :
    |u| + signBit u * (∫ y in (0 : ℝ)..1, f y) + slopeWeight m (signBit u) *
      ((∫ y in (0 : ℝ)..1, |f y|) - m * ∫ y in (0 : ℝ)..1, f y) ≤
        2 * ∫ y in (0 : ℝ)..1, |u + f y| := by
  let w := slopeWeight m (signBit u)
  have hi := hf.intervalIntegrable (0 : ℝ) 1 (μ := volume)
  have ha := signIntegrable hf
  have hb : IntervalIntegrable (fun _ : ℝ => |u|) volume 0 1 := intervalIntegrable_const
  have hc := hi.const_mul (signBit u)
  have hd : IntervalIntegrable (fun y => signBit (f y) - m) volume 0 1 :=
    ha.sub intervalIntegrable_const
  have he := hd.const_mul (w * u)
  have hj : IntervalIntegrable (fun y => |f y| - m * f y) volume 0 1 :=
    hi.abs.sub (hi.const_mul m)
  have hk := hj.const_mul w
  have hsum : Continuous (fun y => |u + f y|) := by fun_prop
  have hr := (hsum.intervalIntegrable 0 1 (μ := volume)).const_mul 2
  have h := intervalIntegral.integral_mono zero_le_one (((hb.add hc).add he).add hk) hr
    (by
      intro y
      change |u| + signBit u * f y + w * u * (signBit (f y) - m) +
        w * (|f y| - m * f y) ≤ 2 * |u + f y|
      calc
        _ = (signBit u + w * (signBit (f y) - m)) * (u + f y) := by
          rw [← signBit_mul u, ← signBit_mul (f y)]
          ring
        _ ≤ _ := by
          apply le_trans (le_abs_self _)
          rw [abs_mul]
          exact mul_le_mul_of_nonneg_right (weightBound m u (f y)) (abs_nonneg _))
  rw [intervalIntegral.integral_add ((hb.add hc).add he) hk,
    intervalIntegral.integral_add (hb.add hc) he, intervalIntegral.integral_add hb hc,
    intervalIntegral.integral_const, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_sub ha intervalIntegrable_const, hm, intervalIntegral.integral_const,
    intervalIntegral.integral_sub hi.abs (hi.const_mul m), intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul] at h
  simpa only [sub_zero, one_smul, sub_self, mul_zero, add_zero] using h

end

open MvPolynomial Set Nat

theorem putnam_2003_b6 (f : ℝ → ℝ)
(hf : Continuous f)
: (∫ x in (0 : ℝ)..1, (∫ y in (0 : ℝ)..1, |f x + f y|)) ≥ (∫ x in (0 : ℝ)..1, |f x|) := by
  let s (x : ℝ) := signBit (f x)
  let m := ∫ x in (0 : ℝ)..1, s x
  let A := ∫ x in (0 : ℝ)..1, |f x|
  let B := ∫ x in (0 : ℝ)..1, f x
  let c (x : ℝ) := slopeWeight m (s x)
  let G (x : ℝ) := ∫ y in (0 : ℝ)..1, |f x + f y|
  have hG : Continuous G := by
    have h := continuous_parametric_integral_of_continuous (μ := MeasureTheory.volume)
      (f := fun x y => |f x + f y|) (by unfold Function.uncurry; fun_prop)
      (isCompact_Icc (a := (0 : ℝ)) (b := 1))
    simpa only [G, intervalIntegral.integral_of_le zero_le_one,
      MeasureTheory.integral_Icc_eq_integral_Ioc] using h
  have hs : IntervalIntegrable s MeasureTheory.volume 0 1 := signIntegrable hf
  have hone : IntervalIntegrable (fun _ : ℝ => (1 : ℝ)) MeasureTheory.volume 0 1 :=
    intervalIntegrable_const
  have hd : IntervalIntegrable (fun x => s x - m) MeasureTheory.volume 0 1 :=
    hs.sub intervalIntegrable_const
  have hc : IntervalIntegrable c MeasureTheory.volume 0 1 :=
    hone.add (hd.const_mul (m / (1 + |m|) ^ 2))
  have hc' : (∫ x in (0 : ℝ)..1, c x) = 1 := by
    unfold c slopeWeight
    rw [intervalIntegral.integral_add hone (hd.const_mul _), intervalIntegral.integral_const,
      intervalIntegral.integral_const_mul, intervalIntegral.integral_sub hs intervalIntegrable_const,
      intervalIntegral.integral_const]
    simp [m]
  have ha := hf.abs.intervalIntegrable (0 : ℝ) 1 (μ := MeasureTheory.volume)
  have hb := hs.mul_const B
  have hw := hc.mul_const (A - m * B)
  have h := intervalIntegral.integral_mono zero_le_one ((ha.add hb).add hw)
    ((hG.intervalIntegrable 0 1).const_mul 2) (fun x => innerEstimate hf (f x) m rfl)
  rw [intervalIntegral.integral_add (ha.add hb) hw, intervalIntegral.integral_add ha hb,
    intervalIntegral.integral_mul_const, intervalIntegral.integral_mul_const, hc',
    intervalIntegral.integral_const_mul] at h
  change A + m * B + 1 * (A - m * B) ≤ 2 * ∫ x in (0 : ℝ)..1, G x at h
  change A ≤ ∫ x in (0 : ℝ)..1, G x
  linarith
