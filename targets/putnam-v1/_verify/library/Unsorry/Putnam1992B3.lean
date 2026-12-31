import Mathlib

section

open Filter Topology Set MeasureTheory

private lemma conv92 (u : ℕ → ℝ) (x y : ℝ) (h0 : u 0 = x)
    (h : ∀ n, u (n+1) = (u n ^ 2 + y ^ 2) / 2) :
    (∃ L, Tendsto u atTop (𝓝 L)) ↔
      ∃ r : ℝ, |x| ≤ r ∧ (r-1)^2 + y^2 ≤ 1 := by
  let b (n : ℕ) := |u n|
  have hb (n : ℕ) : 0 ≤ b n := abs_nonneg _
  have he (n : ℕ) : b (n+1) = (b n ^ 2 + y ^ 2) / 2 := by
    unfold b
    rw [h, sq_abs, abs_of_nonneg (by positivity)]
  have hz : b 0 = |x| := by simp [b, h0]
  have hbu : b =ᶠ[atTop] u := by
    filter_upwards [eventually_gt_atTop (0 : ℕ)] with n hn
    obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
    unfold b
    rw [h, abs_of_nonneg (by positivity)]
  have hstep {i j : ℕ} (hij : b i ≤ b j) : b (i+1) ≤ b (j+1) := by
    rw [he, he]
    exact div_le_div_of_nonneg_right (add_le_add_left (pow_le_pow_left₀ (hb i) hij 2) _) (by norm_num)
  have hmono (hh : b 0 ≤ b 1) : Monotone b := by
    apply monotone_nat_of_le_succ
    intro i
    induction i with
    | zero => exact hh
    | succ i ih => exact hstep ih
  constructor
  · rintro ⟨L,hL⟩
    have hl := hL.congr' hbu.symm
    by_cases heq : (b 0 - 1)^2 + y^2 ≤ 1
    · exact ⟨b 0, hz.ge, heq⟩
    have hm := hmono (by rw [he 0]; linarith)
    have hfix : L = (L ^ 2 + y ^ 2) / 2 := by
      have hh := (tendsto_add_atTop_iff_nat 1).mpr hl
      simp_rw [he] at hh
      exact tendsto_nhds_unique hh (((hl.pow 2).add_const _).div_const _)
    exact ⟨L, hz.ge.trans (ge_of_tendsto hl (Eventually.of_forall (fun i => hm (Nat.zero_le i)))),
      by linarith⟩
  · rintro ⟨r,hx,hr⟩
    rcases le_total (b 0) (b 1) with hle | hle
    · have hbr (n : ℕ) : b n ≤ r := by
        induction n with
        | zero => exact hz.le.trans hx
        | succ n ih =>
          rw [he]
          linarith [pow_le_pow_left₀ (hb n) ih 2]
      exact ⟨_, (tendsto_atTop_ciSup (hmono hle)
        ⟨r, forall_mem_range.mpr hbr⟩).congr' hbu⟩
    · have hm : Antitone b := by
        apply antitone_nat_of_succ_le
        intro n
        induction n with
        | zero => exact hle
        | succ n ih => exact hstep ih
      exact ⟨_, (tendsto_atTop_ciInf hm ⟨0, forall_mem_range.mpr hb⟩).congr' hbu⟩

private abbrev Pt92 := Fin 2 → ℝ
private def D92 : Set Pt92 := {p | p 0 ^ 2 + p 1 ^ 2 ≤ 1}
private def L92 : Set Pt92 := {p | p 0 ≤ 0 ∧ p ∈ D92}
private def R92 : Set Pt92 := {p | 0 < p 0 ∧ p ∈ D92}
private def B92 : Set Pt92 := {p | p 0 ∈ Ioc (-1) 1 ∧ p 1 ∈ Icc (-1) 1}
private def U92 : Set Pt92 := (fun p : Pt92 => p + ![1,0]) ⁻¹' L92
private def V92 : Set Pt92 := (fun p : Pt92 => p + ![-1,0]) ⁻¹' R92

private lemma shape92 (p : Pt92) :
    (∃ r : ℝ, |p 0| ≤ r ∧ (r-1)^2 + p 1^2 ≤ 1) ↔ p ∈ (U92 ∪ V92) ∪ B92 := by
  simp only [U92, V92, B92, L92, R92, D92, mem_union, mem_preimage, mem_setOf_eq,
    Pi.add_apply, Matrix.cons_val_zero, Matrix.cons_val_one, add_zero, mem_Ioc, mem_Icc]
  constructor
  · rintro ⟨r,hr,hs⟩
    obtain ⟨h₁,h₂⟩ := abs_le.mp hr
    by_cases hl : p 0 ≤ -1
    · have hh := pow_le_pow_left₀ (by linarith : 0 ≤ -(p 0 + 1))
        (by linarith : -(p 0 + 1) ≤ r-1) 2
      exact Or.inl (Or.inl ⟨by linarith, by linarith⟩)
    by_cases hu : 1 < p 0
    · have hh := pow_le_pow_left₀ (by linarith : 0 ≤ p 0 + -1)
        (by linarith : p 0 + -1 ≤ r-1) 2
      exact Or.inl (Or.inr ⟨by linarith, by linarith⟩)
    exact Or.inr ⟨⟨by linarith,by linarith⟩,by nlinarith [sq_nonneg (r-1)],
      by nlinarith [sq_nonneg (r-1)]⟩
  · rintro ((⟨ha,hb⟩ | ⟨ha,hb⟩) | ⟨⟨ha,hb⟩,⟨hc,hd⟩⟩)
    · exact ⟨-p 0, abs_le.mpr ⟨by linarith, by linarith⟩, by linarith⟩
    · exact ⟨p 0, abs_le.mpr ⟨by linarith, by linarith⟩, by linarith⟩
    · exact ⟨1, abs_le.mpr ⟨ha.le,hb⟩, by nlinarith⟩

private lemma disk92 : volume D92 = ENNReal.ofReal Real.pi := by
  have h : D92 = (WithLp.toLp 2 : Pt92 → EuclideanSpace ℝ (Fin 2)) ⁻¹'
      Metric.closedBall 0 1 := by
    ext p
    simp only [D92, mem_setOf_eq, mem_preimage, Metric.mem_closedBall, dist_zero_right,
      ← sq_le_sq₀ (norm_nonneg _) (zero_le_one : (0:ℝ) ≤ 1),
      EuclideanSpace.norm_sq_eq, Fin.sum_univ_two, Real.norm_eq_abs,
      sq_abs, one_pow]
  rw [h, (PiLp.volume_preserving_toLp (Fin 2)).measure_preimage
    measurableSet_closedBall.nullMeasurableSet]
  simp

private lemma area92 :
    volume ((U92 ∪ V92) ∪ B92) = ENNReal.ofReal Real.pi + 4 := by
  have hD : MeasurableSet D92 := measurableSet_le (by fun_prop) measurable_const
  have hR : MeasurableSet R92 :=
    (measurableSet_lt measurable_const (measurable_pi_apply 0)).inter hD
  have hV : MeasurableSet V92 := hR.preimage (by fun_prop)
  have hB : MeasurableSet B92 := (measurableSet_Ioc.preimage (measurable_pi_apply 0)).inter
    (measurableSet_Icc.preimage (measurable_pi_apply 1))
  have hdis : Disjoint U92 V92 := by
    refine Set.disjoint_left.mpr (fun p hl hr => ?_)
    have h₁ : p 0 + 1 ≤ 0 := hl.1
    have h₂ : 0 < p 0 + -1 := hr.1
    linarith
  have hdB : Disjoint (U92 ∪ V92) B92 := by
    apply Set.disjoint_left.mpr
    intro p hp hb
    have h₁ : -1 < p 0 := hb.1.1
    have h₂ : p 0 ≤ 1 := hb.1.2
    rcases hp with h|h
    · linarith [show p 0 + 1 ≤ 0 from h.1]
    · linarith [show 0 < p 0 + -1 from h.1]
  have hd : Disjoint L92 R92 :=
    Set.disjoint_left.mpr (fun _ hl hr => not_lt.mpr hl.1 hr.1)
  have hu : L92 ∪ R92 = D92 := by
    ext p
    simp only [L92, R92, mem_union, mem_setOf_eq, ← or_and_right, le_or_gt, true_and]
  have hbox : volume B92 = 4 := by
    have he : B92 = (MeasurableEquiv.finTwoArrow : Pt92 ≃ᵐ ℝ × ℝ) ⁻¹'
        (Ioc (-1) 1 ×ˢ Icc (-1) 1) := rfl
    rw [he, (volume_preserving_finTwoArrow ℝ).measure_preimage
      (measurableSet_Ioc.prod measurableSet_Icc).nullMeasurableSet, Measure.volume_eq_prod,
      Measure.prod_prod, Real.volume_Ioc, Real.volume_Icc]
    norm_num
  rw [measure_union hdB hB, hbox, measure_union hdis hV]
  unfold U92 V92
  rw [measure_preimage_add_right, measure_preimage_add_right, ← measure_union hd hR, hu, disk92]

end

open Topology Filter Nat Function Polynomial
noncomputable abbrev putnam_1992_b3_solution : ℝ := 4 + Real.pi

theorem putnam_1992_b3 (a : (Fin 2 → ℝ) → (ℕ → ℝ))
  (ha : ∀ p, (a p) 0 = p 0 ∧ (∀ n, (a p) (n + 1) = (((a p) n) ^ 2 + (p 1) ^ 2) / 2)) :
  putnam_1992_b3_solution = (MeasureTheory.volume {p | ∃ L, Tendsto (a p) atTop (𝓝 L)}).toReal := by
  have hs : {p | ∃ L, Tendsto (a p) atTop (𝓝 L)} = (U92 ∪ V92) ∪ B92 := by
    ext p
    exact (conv92 _ _ _ (ha p).1 (ha p).2).trans (shape92 p)
  rw [hs, area92, ENNReal.toReal_add ENNReal.ofReal_ne_top (by norm_num),
    ENNReal.toReal_ofReal Real.pi_pos.le]
  unfold putnam_1992_b3_solution
  norm_num
  ring
