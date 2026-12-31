import Mathlib

section

open MeasureTheory Set Real

private abbrev P98 := EuclideanSpace ℝ (Fin 2)
private noncomputable def g98 (x : ℝ) := √(1-x^2)
private def U98 (x y : ℝ) := 0 < x ∧ 0 < y ∧ x^2+y^2 = 1
private def arc98 (a b : ℝ) := regionBetween (fun _ => 0) g98 (Ioo a b)

private lemma val98 {x y : ℝ} (h : U98 x y) :
    x < 1 ∧ g98 x = y ∧ arcsin y = π/2 - arcsin x := by
  have he : g98 x = y := by
    rw [g98, show 1-x^2 = y^2 by linarith [h.2.2], sqrt_sq h.2.1.le]
  have hl : x < 1 := by nlinarith [h.2.2, sq_pos_of_pos h.2.1]
  refine ⟨hl, he, ?_⟩
  rw [← arccos_eq_pi_div_two_sub_arcsin, arccos_eq_arcsin h.1.le, ← he]
  rfl

private lemma sym98 {x y : ℝ} (h : U98 x y) : U98 y x :=
  ⟨h.2.1,h.1,by linarith [h.2.2]⟩

private lemma ord98 {x y z w : ℝ} (h : U98 x y) (k : U98 z w) : x < z ↔ w < y := by
  rw [← sq_lt_sq₀ h.1.le k.1.le, ← sq_lt_sq₀ k.2.1.le h.2.1.le]
  constructor <;> intro hh <;> linarith [h.2.2,k.2.2]

private lemma mv98 (a b : ℝ) : MeasurableSet (arc98 a b) :=
  measurableSet_regionBetween measurable_const (by unfold g98; fun_prop) measurableSet_Ioo

private lemma area98 {a b x y : ℝ} (ha : U98 a x) (hb : U98 b y) (hab : a < b) :
    (volume (arc98 a b)).toReal = (y*b - x*a + arcsin b - arcsin a) / 2 := by
  have hh : Continuous g98 := by unfold g98; fun_prop
  have hi : IntegrableOn g98 (Ioo a b) := hh.integrableOn_Icc.mono_set Ioo_subset_Icc_self
  have hv : (volume (arc98 a b)).toReal = ∫ t in a..b, g98 t := by
    rw [arc98, Measure.volume_eq_prod, volume_regionBetween_eq_integral
      (integrableOn_const measure_Ioo_lt_top.ne) hi measurableSet_Ioo (fun _ _ => sqrt_nonneg _)]
    simp only [Pi.sub_apply, sub_zero,
      ← integral_Ioc_eq_integral_Ioo, intervalIntegral.integral_of_le hab.le]
    exact ENNReal.toReal_ofReal (integral_nonneg (fun _ => sqrt_nonneg _))
  have sa := sin_arcsin (by linarith [ha.1] : -1 ≤ a) (val98 ha).1.le
  have sb := sin_arcsin (by linarith [hb.1] : -1 ≤ b) (val98 hb).1.le
  have ca : cos (arcsin a) = x := (cos_arcsin a).trans (val98 ha).2.1
  have cb : cos (arcsin b) = y := (cos_arcsin b).trans (val98 hb).2.1
  rw [hv]
  calc
    _ = ∫ t in sin (arcsin a)..sin (arcsin b), g98 t := by rw [sa,sb]
    _ = ∫ t in arcsin a..arcsin b, g98 (sin t) * cos t :=
      (intervalIntegral.integral_comp_mul_deriv (fun t _ => hasDerivAt_sin t)
        continuousOn_cos hh).symm
    _ = ∫ t in arcsin a..arcsin b, cos t ^ 2 := by
      apply intervalIntegral.integral_congr
      rw [uIcc_of_le (arcsin_le_arcsin hab.le)]
      intro t ht
      change g98 (sin t) * cos t = cos t ^ 2
      rw [g98, ← cos_eq_sqrt_one_sub_sin_sq ((neg_pi_div_two_le_arcsin _).trans ht.1)
        (ht.2.trans (arcsin_le_pi_div_two _)), sq]
    _ = _ := by rw [integral_cos_sq,sa,sb,ca,cb]

private lemma make98 {t b : ℝ} (ht : 0 < t) (hu : t < b) (hb : b < 1) : U98 t (g98 t) := by
  have hs : 0 < 1-t^2 := by nlinarith
  exact ⟨ht, sqrt_pos.mpr hs, by rw [g98, sq_sqrt hs.le]; ring⟩

private lemma unit98 (p : P98) : 0 < p 0 ∧ 0 < p 1 ∧ dist 0 p = 1 ↔ U98 (p 0) (p 1) := by
  rw [dist_zero_left, ← sq_eq_sq₀ (norm_nonneg _) (zero_le_one : (0:ℝ) ≤ 1),
    EuclideanSpace.norm_sq_eq]
  simp [U98, Fin.sum_univ_two]

private lemma angle98 (P Q : P98) (hp : U98 (P 0) (P 1)) (hq : U98 (Q 0) (Q 1))
    (hlt : Q 0 < P 0) : InnerProductGeometry.angle P Q = arcsin (P 0) - arcsin (Q 0) := by
  have hn (p : P98) (h : U98 (p 0) (p 1)) : ‖p‖ = 1 := by
    simpa using ((unit98 p).mpr h).2.2
  have hl : 0 ≤ arcsin (P 0) - arcsin (Q 0) := sub_nonneg.mpr (arcsin_le_arcsin hlt.le)
  have hu : arcsin (P 0) - arcsin (Q 0) ≤ π := by
    linarith [arcsin_le_pi_div_two (P 0), arcsin_nonneg.mpr hq.1.le, pi_pos]
  unfold InnerProductGeometry.angle
  rw [hn P hp, hn Q hq, one_mul, div_one]
  conv_rhs => rw [← arccos_cos hl hu, cos_sub,
    sin_arcsin (by linarith [hp.1]) (val98 hp).1.le, sin_arcsin (by linarith [hq.1]) (val98 hq).1.le,
    cos_arcsin, cos_arcsin]
  change _ = arccos (g98 (P 0) * g98 (Q 0) + _)
  rw [(val98 hp).2.1, (val98 hq).2.1]
  congr 1
  simp [PiLp.inner_apply, Fin.sum_univ_two]
  ring

end

theorem putnam_1998_a2 (quadrant : (EuclideanSpace ℝ (Fin 2)) → Prop)
(isarc : (EuclideanSpace ℝ (Fin 2)) → (EuclideanSpace ℝ (Fin 2)) → Prop)
(hquadrant : ∀ P, quadrant P ↔ P 0 > 0 ∧ P 1 > 0 ∧ dist 0 P = 1)
(hisarc : ∀ P Q, isarc P Q ↔ quadrant P ∧ quadrant Q ∧ P 0 > Q 0)
(arc : (EuclideanSpace ℝ (Fin 2)) → (EuclideanSpace ℝ (Fin 2)) → Set (EuclideanSpace ℝ (Fin 2)))
(harc : arc = fun P Q ↦ {R : EuclideanSpace ℝ (Fin 2) | quadrant R ∧ P 0 > R 0 ∧ R 0 > Q 0})
(A B : (EuclideanSpace ℝ (Fin 2)) → (EuclideanSpace ℝ (Fin 2)) → ℝ)
(hA : A = fun P Q ↦ (MeasureTheory.volume {S : EuclideanSpace ℝ (Fin 2) | ∃ R ∈ arc P Q, R 0 = S 0 ∧ R 1 > S 1 ∧ S 1 > 0}).toReal)
(hB : B = fun P Q ↦ (MeasureTheory.volume {S : EuclideanSpace ℝ (Fin 2) | ∃ R ∈ arc P Q, R 1 = S 1 ∧ R 0 > S 0 ∧ S 0 > 0}).toReal)
: (∃ f : ℝ → ℝ, ∀ P Q : EuclideanSpace ℝ (Fin 2), isarc P Q → A P Q + B P Q = f (InnerProductGeometry.angle P Q)) := by
  have hq (p : P98) : quadrant p ↔ U98 (p 0) (p 1) := (hquadrant p).trans (unit98 p)
  refine ⟨id, ?_⟩
  intro P Q h
  obtain ⟨hp,hq',hlt⟩ := (hisarc P Q).mp h
  have hP := (hq P).mp hp
  have hQ := (hq Q).mp hq'
  have hlt' := (ord98 hQ hP).mp hlt
  let e (p : P98) := (p 0,p 1)
  have he : MeasureTheory.MeasurePreserving e :=
    (MeasureTheory.volume_preserving_finTwoArrow ℝ).comp
      (PiLp.volume_preserving_ofLp (Fin 2))
  have he' : MeasureTheory.MeasurePreserving (fun p : P98 => (p 1,p 0)) :=
    MeasureTheory.Measure.measurePreserving_swap.comp he
  have hA' : A P Q = (MeasureTheory.volume (arc98 (Q 0) (P 0))).toReal := by
    rw [hA, harc, ← he.measure_preimage (mv98 (Q 0) (P 0)).nullMeasurableSet]
    refine congrArg (fun s : Set P98 => (MeasureTheory.volume s).toReal) ?_
    ext S
    change (∃ R : P98, (quadrant R ∧ P 0 > R 0 ∧ R 0 > Q 0) ∧ R 0 = S 0 ∧
      R 1 > S 1 ∧ S 1 > 0) ↔ (S 0 ∈ Set.Ioo (Q 0) (P 0) ∧ S 1 ∈ Set.Ioo 0 (g98 (S 0)))
    constructor
    · rintro ⟨R,⟨hr,hu,hl⟩,heq,hv,hw⟩
      rw [← heq,(val98 ((hq R).mp hr)).2.1]
      exact ⟨⟨hl,hu⟩,hw,hv⟩
    · rintro ⟨⟨hl,hu⟩,hv,hw⟩
      let R : P98 := WithLp.toLp 2 ![S 0,g98 (S 0)]
      exact ⟨R,⟨(hq R).mpr (make98 (hQ.1.trans hl) hu (val98 hP).1),hu,hl⟩,rfl,hw,hv⟩
  have hB' : B P Q = (MeasureTheory.volume (arc98 (P 1) (Q 1))).toReal := by
    rw [hB, harc, ← he'.measure_preimage (mv98 (P 1) (Q 1)).nullMeasurableSet]
    refine congrArg (fun s : Set P98 => (MeasureTheory.volume s).toReal) ?_
    ext S
    change (∃ R : P98, (quadrant R ∧ P 0 > R 0 ∧ R 0 > Q 0) ∧ R 1 = S 1 ∧
      R 0 > S 0 ∧ S 0 > 0) ↔ (S 1 ∈ Set.Ioo (P 1) (Q 1) ∧ S 0 ∈ Set.Ioo 0 (g98 (S 1)))
    constructor
    · rintro ⟨R,⟨hr,hu,hl⟩,heq,hv,hw⟩
      have hR := (hq R).mp hr
      rw [← heq,(val98 (sym98 hR)).2.1]
      exact ⟨⟨(ord98 hR hP).mp hu,(ord98 hQ hR).mp hl⟩,hw,hv⟩
    · rintro ⟨⟨hl,hu⟩,hv,hw⟩
      let R : P98 := WithLp.toLp 2 ![g98 (S 1),S 1]
      have hR : U98 (R 0) (R 1) := sym98 (make98 (hP.2.1.trans hl) hu (val98 (sym98 hQ)).1)
      exact ⟨R,⟨(hq R).mpr hR,(ord98 hR hP).mpr hl,(ord98 hQ hR).mpr hu⟩,rfl,hw,hv⟩
  rw [hA', hB', area98 hQ hP hlt, area98 (sym98 hP) (sym98 hQ) hlt', id_eq,
    angle98 P Q hP hQ hlt, (val98 hP).2.2,(val98 hQ).2.2]
  ring
