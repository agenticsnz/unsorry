import Mathlib

section

open Set MeasureTheory Real

private abbrev P89 := EuclideanSpace ℝ (Fin 2)
private noncomputable def t89 := (√2 - 1) / 2
private noncomputable def b89 (x : ℝ) := 1/4 - x^2
private def H89 := regionBetween (fun x => -b89 x) b89 (Ioo (-t89) t89)
private def V89 := Prod.swap ⁻¹' H89

private lemma tpos89 : 0 < t89 := by
  unfold t89
  nlinarith [sq_sqrt (by norm_num : (0:ℝ) ≤ 2), sqrt_nonneg 2]

private lemma tsq89 : t89 ^ 2 + t89 = 1/4 := by
  unfold t89
  linarith [sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]

private lemma mem89 (x y : ℝ) : (x,y) ∈ H89 ↔ |x| < t89 ∧ |y| < 1/4 - |x|^2 := by
  simp only [H89, regionBetween, b89, mem_setOf_eq, mem_Ioo, abs_lt, sq_abs]

private lemma small89 {x : ℝ} (hx : |x| < t89) : t89 < 1/4 - |x|^2 := by
  nlinarith [tsq89, abs_nonneg x]

private lemma aux89 {x y : ℝ} (h : (x,y) ∈ H89) :
    |x| + y^2 < 1/4 ∧ |y| + x^2 < 1/4 := by
  obtain ⟨hx,hy⟩ := (mem89 x y).mp h
  have ha : |x| ≤ 1/4 := by nlinarith [tsq89, sq_nonneg t89]
  have hb : |y| ≤ 1/4 := by nlinarith [sq_nonneg |x|]
  rw [← sq_abs x, ← sq_abs y]
  constructor
  · rcases le_total |x| |y| with hle|hle
    · nlinarith [mul_nonneg (sub_nonneg.mpr hle) (show 0 ≤ 1 - |x| - |y| by linarith)]
    · nlinarith [tsq89, abs_nonneg y]
  · linarith

private lemma shape89 (x y : ℝ) :
    (x,y) ∈ H89 ∪ V89 ↔ |x| + y^2 < 1/4 ∧ |y| + x^2 < 1/4 := by
  change (x,y) ∈ H89 ∨ (y,x) ∈ H89 ↔ _
  constructor
  · rintro (h|h)
    · exact aux89 h
    · exact (aux89 h).symm
  · rintro ⟨ha,hb⟩
    rw [mem89, mem89]
    rcases lt_or_ge |x| t89 with h|h
    · exact Or.inl ⟨h,by rw [sq_abs]; linarith⟩
    · exact Or.inr ⟨by nlinarith [tsq89, sq_abs x, tpos89], by rw [sq_abs]; linarith⟩

private lemma meas89 : MeasurableSet H89 :=
  measurableSet_regionBetween (by unfold b89; fun_prop) (by unfold b89; fun_prop) measurableSet_Ioo

private lemma area89 : volume H89 = ENNReal.ofReal (t89 - 4/3 * t89^3) := by
  have ht : -t89 ≤ t89 := by linarith [tpos89]
  have hb : Continuous b89 := by unfold b89; fun_prop
  have hh : ∀ x ∈ Ioo (-t89) t89, -b89 x ≤ b89 x := by
    intro x hx
    have h := small89 (abs_lt.mpr hx)
    rw [sq_abs] at h
    unfold b89
    linarith [tpos89]
  rw [H89, Measure.volume_eq_prod, volume_regionBetween_eq_integral
    (hb.neg.integrableOn_Icc.mono_set Ioo_subset_Icc_self)
    (hb.integrableOn_Icc.mono_set Ioo_subset_Icc_self) measurableSet_Ioo hh]
  congr 1
  rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le ht]
  simp only [Pi.sub_apply, sub_neg_eq_add]
  rw [intervalIntegral.integral_add (hb.intervalIntegrable _ _)
    (hb.intervalIntegrable _ _)]
  unfold b89
  rw [intervalIntegral.integral_sub intervalIntegrable_const
    ((show Continuous (fun x : ℝ => x^2) by fun_prop).intervalIntegrable _ _), intervalIntegral.integral_const,
    smul_eq_mul, integral_pow]
  norm_num
  ring

private lemma union89 :
    (volume (H89 ∪ V89)).toReal = (4 * √2 - 5) / 3 := by
  have hm : MeasurableSet V89 := meas89.preimage measurable_swap
  have hv : volume V89 = volume H89 :=
    Measure.measurePreserving_swap.measure_preimage meas89.nullMeasurableSet
  have hi : H89 ∩ V89 = Ioo (-t89) t89 ×ˢ Ioo (-t89) t89 := by
    ext ⟨x,y⟩
    change (x,y) ∈ H89 ∧ (y,x) ∈ H89 ↔ x ∈ Ioo _ _ ∧ y ∈ Ioo _ _
    rw [mem89, mem89]
    constructor
    · exact fun h => ⟨abs_lt.mp h.1.1,abs_lt.mp h.2.1⟩
    · rintro ⟨hx,hy⟩
      exact ⟨⟨abs_lt.mpr hx,(abs_lt.mpr hy).trans (small89 (abs_lt.mpr hx))⟩,
        abs_lt.mpr hy,(abs_lt.mpr hx).trans (small89 (abs_lt.mpr hy))⟩
  have hfin : volume (H89 ∪ V89) ≠ ⊤ :=
    ne_top_of_le_ne_top (by rw [hv, area89]; finiteness) (measure_union_le _ _)
  have hpos : 0 ≤ t89 - 4/3 * t89^3 := by
    have h : t89^2 ≤ 1/4 := by linarith [tsq89, tpos89]
    nlinarith [tpos89, mul_le_mul_of_nonneg_left h tpos89.le]
  have hvol : volume (H89 ∩ V89) = ENNReal.ofReal (2*t89) * ENNReal.ofReal (2*t89) := by
    rw [hi, Measure.volume_eq_prod, Measure.prod_prod, Real.volume_Ioo]
    ring_nf
  have he := congrArg ENNReal.toReal (measure_union_add_inter (μ := volume) H89 hm)
  rw [hv, area89, hvol, ENNReal.toReal_add hfin (by finiteness),
    ENNReal.toReal_add ENNReal.ofReal_ne_top ENNReal.ofReal_ne_top,
    ENNReal.toReal_mul, ENNReal.toReal_ofReal hpos,
    ENNReal.toReal_ofReal (by linarith [tpos89] : 0 ≤ 2*t89)] at he
  linarith [tsq89, congrArg (fun x => t89*x) tsq89, show 2*t89 = √2-1 by unfold t89; ring]

private lemma norm89 (p q : P89) :
    dist p q ^ 2 = (p 0 - q 0)^2 + (p 1 - q 1)^2 := by
  simp [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq]

private def box89 : Set P89 := {p | ∀ i, p i ∈ Icc (0:ℝ) 1}
private def edge89 : Set P89 :=
  {p ∈ box89 | p 0 = 0 ∨ p 0 = 1 ∨ p 1 = 0 ∨ p 1 = 1}
private noncomputable def mid89 : P89 := WithLp.toLp 2 (fun _ => 1/2)
private noncomputable def xy89 (p : P89) := (p 0, p 1)

private lemma prod89 : MeasurePreserving xy89 :=
  (volume_preserving_finTwoArrow ℝ).comp (PiLp.volume_preserving_ofLp (Fin 2))

private lemma boxArea89 : volume box89 = 1 := by
  have h : box89 = xy89 ⁻¹' (Icc 0 1 ×ˢ Icc 0 1) := by
    ext p
    exact Fin.forall_fin_two
  rw [h, prod89.measure_preimage (measurableSet_Icc.prod measurableSet_Icc).nullMeasurableSet,
    Measure.volume_eq_prod, Measure.prod_prod, Real.volume_Icc]
  norm_num

private lemma near89 (p : P89) :
    (p ∈ box89 ∧ ∀ q ∈ edge89, dist p mid89 < dist p q) ↔
      (p 0 - 1/2, p 1 - 1/2) ∈ H89 ∪ V89 := by
  rw [shape89]
  have h (q : P89) : dist p mid89 < dist p q ↔
      (p 0 - 1/2)^2 + (p 1 - 1/2)^2 < (p 0 - q 0)^2 + (p 1 - q 1)^2 := by
    rw [← sq_lt_sq₀ dist_nonneg dist_nonneg, norm89, norm89]
    rfl
  simp_rw [h]
  constructor
  · rintro ⟨hp,he⟩
    have hx := hp 0
    have hy := hp 1
    have h₁ := he (WithLp.toLp 2 ![0,p 1]) ⟨Fin.forall_fin_two.mpr ⟨⟨le_rfl,zero_le_one⟩,hy⟩,Or.inl rfl⟩
    have h₂ := he (WithLp.toLp 2 ![1,p 1]) ⟨Fin.forall_fin_two.mpr ⟨⟨zero_le_one,le_rfl⟩,hy⟩,
      Or.inr (Or.inl rfl)⟩
    have h₃ := he (WithLp.toLp 2 ![p 0,0]) ⟨Fin.forall_fin_two.mpr ⟨hx,⟨le_rfl,zero_le_one⟩⟩,
      Or.inr (Or.inr (Or.inl rfl))⟩
    have h₄ := he (WithLp.toLp 2 ![p 0,1]) ⟨Fin.forall_fin_two.mpr ⟨hx,⟨zero_le_one,le_rfl⟩⟩,
      Or.inr (Or.inr (Or.inr rfl))⟩
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at h₁ h₂ h₃ h₄
    rw [← lt_sub_iff_add_lt, ← lt_sub_iff_add_lt, abs_lt, abs_lt]
    constructor <;> constructor <;> linarith
  · rintro ⟨h₁,h₂⟩
    have hx := abs_lt.mp (lt_sub_iff_add_lt.mpr h₁)
    have hy := abs_lt.mp (lt_sub_iff_add_lt.mpr h₂)
    constructor
    · change ∀ i, p i ∈ Icc (0:ℝ) 1
      rw [Fin.forall_fin_two]
      simp only [mem_Icc]
      constructor <;> constructor <;> nlinarith [sq_nonneg (p 1-1/2),sq_nonneg (p 0-1/2)]
    · rintro q ⟨_,h₀|h₀|h₀|h₀⟩ <;> rw [h₀] <;>
        nlinarith [sq_nonneg (p 1-q 1),sq_nonneg (p 0-q 0)]

end

open Nat MeasureTheory
abbrev putnam_1989_b1_solution : ℤ × ℤ × ℤ × ℤ := (4, 2, -5, 3)

-- Preserve the named coordinate in the constant center supplied by the benchmark.
set_option linter.unusedVariables false in
theorem putnam_1989_b1 (square Scloser perimeter: Set (EuclideanSpace ℝ (Fin 2)))
    (center : EuclideanSpace ℝ (Fin 2))
    (square_def : square = {p | ∀ i : Fin 2, p i ∈ Set.Icc 0 1})
    (perimeter_def : perimeter = {p ∈ square | p 0 = 0 ∨ p 0 = 1 ∨ p 1 = 0 ∨ p 1 = 1})
    (center_def : center =  WithLp.toLp 2 (fun i : Fin 2 => 1 / 2))
    (hScloser : Scloser = {p ∈ square | ∀ q ∈ perimeter, dist p center < dist p q}) :
    let (a, b, c, d) := putnam_1989_b1_solution;
    b > 0 ∧ d > 0 ∧ (¬∃ n : ℤ, n^2 = b) ∧
    (volume Scloser).toReal / (volume square).toReal = (a * Real.sqrt b + c) / d := by
  have he : Scloser = xy89 ⁻¹' ((fun z : ℝ × ℝ => z + (-1/2,-1/2)) ⁻¹' (H89 ∪ V89)) := by
    rw [hScloser, perimeter_def, square_def, center_def]
    ext p
    simpa only [Set.mem_preimage, Prod.mk_add_mk, xy89, neg_div, sub_eq_add_neg] using near89 p
  have hm : MeasurableSet (H89 ∪ V89) := meas89.union (meas89.preimage measurable_swap)
  have hv : volume Scloser = volume (H89 ∪ V89) := by
    rw [he, prod89.measure_preimage (hm.preimage (by fun_prop)).nullMeasurableSet,
      measure_preimage_add_right]
  have hs : volume square = 1 := by rw [square_def]; exact boxArea89
  refine ⟨by decide, by decide, ?_, ?_⟩
  · rintro ⟨n,hn⟩
    change n ^ 2 = (2:ℤ) at hn
    rcases le_or_gt n 0 with h|h
    · have : n ≤ -2 ∨ n = -1 ∨ n = 0 := by omega
      rcases this with h|h|h <;> nlinarith
    · have : n ≥ 2 ∨ n = 1 := by omega
      rcases this with h|h <;> nlinarith
  · rw [hv,hs,union89]
    norm_num [sub_eq_add_neg]
