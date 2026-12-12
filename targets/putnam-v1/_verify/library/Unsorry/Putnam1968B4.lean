import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Tactic.Linarith

open MeasureTheory Set Metric Topology Filter

-- Move the negative interval onto the positive one by u = -1/x.
-- The two resulting weights add up to the derivative of x - 1/x.
private theorem annulus_identity {f : ℝ → ℝ} (hf : Continuous f) {y : ℝ} (hy : 1 < y) :
    (∫ x in ball 0 y \ ball 0 (1 / y), f (x - 1 / x)) =
      ∫ x in ball (0 : ℝ) (y - 1 / y), f x := by
  simp only [one_div, Real.ball_eq_Ioo, zero_sub, zero_add]
  have hy0 : 0 < y := zero_lt_one.trans hy
  have ha : 0 < y⁻¹ := inv_pos.mpr hy0
  have hab : y⁻¹ < y := (inv_lt_one_of_one_lt₀ hy).trans hy
  have hs : Ioo (-y) y \ Ioo (-y⁻¹) y⁻¹ = Ioc (-y) (-y⁻¹) ∪ Ico y⁻¹ y := by
    ext x
    simp only [mem_diff, mem_Ioo, mem_union, mem_Ioc, mem_Ico]
    constructor
    · rintro ⟨⟨hx, hx'⟩, hn⟩
      rcases le_or_gt x (-y⁻¹) with h | h
      · exact Or.inl ⟨hx, h⟩
      · exact Or.inr ⟨le_of_not_gt (fun h' => hn ⟨h, h'⟩), hx'⟩
    · rintro (⟨h, h'⟩ | ⟨h, h'⟩)
      · exact ⟨⟨h, by linarith⟩, fun k => h'.not_gt k.1⟩
      · exact ⟨⟨by linarith, h'⟩, fun k => h.not_gt k.2⟩
  let F (x : ℝ) := f (x - x⁻¹)
  have hcont {s : Set ℝ} (h : ∀ x ∈ s, x ≠ 0) : ContinuousOn F s :=
    hf.comp_continuousOn (continuousOn_id.sub (continuousOn_id.inv₀ h))
  have hp : ContinuousOn F (Icc y⁻¹ y) := hcont fun _ hx => (ha.trans_le hx.1).ne'
  have hn : ContinuousOn F (Icc (-y) (-y⁻¹)) :=
    hcont fun _ hx => (hx.2.trans_lt (neg_neg_of_pos ha)).ne
  have hdis : Disjoint (Ioc (-y) (-y⁻¹)) (Ico y⁻¹ y) :=
    disjoint_left.mpr fun _ hx hx' => (not_le.mpr (neg_lt_self ha)) (hx'.1.trans hx.2)
  have hpos (x : ℝ) (hx : x ∈ uIcc y⁻¹ y) : 0 < x :=
    ha.trans_le ((uIcc_of_le hab.le ▸ hx : x ∈ Icc y⁻¹ y).1)
  have hd : ContinuousOn (fun x : ℝ => (x ^ 2)⁻¹) (uIcc y⁻¹ y) :=
    (continuousOn_id.pow 2).inv₀ fun x hx => pow_ne_zero 2 (hpos x hx).ne'
  have hinv : (∫ x in y⁻¹..y, F x * (x ^ 2)⁻¹) = ∫ x in -y..-y⁻¹, F x := by
    have h := intervalIntegral.integral_comp_mul_deriv'
      (f := fun x : ℝ => -x⁻¹) (g := F) (a := y⁻¹) (b := y)
      (fun x hx => by simpa using (hasDerivAt_inv (hpos x hx).ne').neg)
      hd (hcont (by
        rintro _ ⟨x, hx, rfl⟩
        exact neg_ne_zero.mpr (inv_ne_zero (hpos x hx).ne')))
    have he (x : ℝ) : F (-x⁻¹) = F x := by
      unfold F
      rw [inv_neg, inv_inv, sub_neg_eq_add, add_comm, sub_eq_add_neg]
    simpa only [Function.comp_apply, he, inv_inv] using h
  have hmain := intervalIntegral.integral_comp_mul_deriv
    (f := fun x : ℝ => x - x⁻¹) (g := f) (a := y⁻¹) (b := y)
    (fun x hx => by simpa using (hasDerivAt_id' x).sub (hasDerivAt_inv (hpos x hx).ne'))
    (continuousOn_const.add hd) hf
  have hint := hp.intervalIntegrable_of_Icc (μ := volume) hab.le
  have hprod := hint.mul_continuousOn hd
  rw [hs, setIntegral_union hdis measurableSet_Ico
    ((hn.integrableOn_compact isCompact_Icc).mono_set Ioc_subset_Icc_self)
    ((hp.integrableOn_compact isCompact_Icc).mono_set Ico_subset_Icc_self),
    ← integral_Icc_eq_integral_Ico, integral_Icc_eq_integral_Ioc,
    ← intervalIntegral.integral_of_le (neg_le_neg hab.le),
    ← intervalIntegral.integral_of_le hab.le,
    ← integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le (neg_le_self (sub_nonneg.mpr hab.le))]
  change (∫ x in -y..-y⁻¹, F x) + (∫ x in y⁻¹..y, F x) = _
  rw [← hinv, add_comm, ← intervalIntegral.integral_add hint hprod]
  simpa only [Function.comp_apply, inv_inv, neg_sub, mul_add, mul_one, F] using hmain

theorem putnam_1968_b4 (f : ℝ → ℝ)
    (hf : Continuous f ∧ ∃ r : ℝ, Tendsto (fun y => ∫ x in ball 0 y, f x) atTop (𝓝 r)) :
    ∃ r : ℝ, Tendsto (fun y => ∫ x in ball 0 y \ ball 0 (1 / y), f (x - 1 / x)) atTop (𝓝 r) ∧
      Tendsto (fun y => ∫ x in ball 0 y, f x) atTop (𝓝 r) := by
  obtain ⟨hc, r, hr⟩ := hf
  refine ⟨r, ?_, hr⟩
  have ht : Tendsto (fun y : ℝ => y - 1 / y) atTop atTop := by
    apply Filter.tendsto_atTop.2
    intro b
    filter_upwards [eventually_ge_atTop (b + 1), eventually_gt_atTop (1 : ℝ)] with y hb hy
    rw [one_div]
    linarith [inv_lt_one_of_one_lt₀ hy]
  refine (hr.comp ht).congr' ?_
  filter_upwards [eventually_gt_atTop (1 : ℝ)] with y hy
  exact (annulus_identity hc hy).symm
