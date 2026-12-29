import Mathlib

open Filter Topology Metric

theorem putnam_1999_a5 : ∃ C : ℝ, ∀ p : Polynomial ℝ, p.degree = 1999 → ‖p.eval 0‖ ≤ C * ∫ x in (-1)..1, ‖p.eval x‖ := by
  let V := Polynomial.degreeLT ℝ 2000
  letI : FiniteDimensional ℝ V := (Polynomial.degreeLTEquiv ℝ 2000).symm.finiteDimensional
  let f (p : V) (x : ℝ) := ‖p.val.eval x‖
  have cont (p : V) : Continuous (f p) := p.val.continuous.norm
  letI : Norm V := ⟨fun p => ∫ x in (-1 : ℝ)..1, f p x⟩
  have core : NormedSpace.Core ℝ V := by
    constructor
    · constructor
      · intro p
        exact intervalIntegral.integral_nonneg (by norm_num : (-1:ℝ) ≤ 1)
          (f := f p) (fun _ _ => norm_nonneg _)
      · intro c p
        change (∫ x in (-1 : ℝ)..1, f (c • p) x) = ‖c‖ * ∫ x in (-1 : ℝ)..1, f p x
        rw [← intervalIntegral.integral_const_mul]
        apply intervalIntegral.integral_congr
        intro x _
        change ‖Polynomial.eval x (c • p.val)‖ = ‖c‖ * ‖Polynomial.eval x p.val‖
        rw [Polynomial.eval_smul, norm_smul]
      · intro p q
        change (∫ x in (-1 : ℝ)..1, f (p+q) x) ≤
          (∫ x in (-1 : ℝ)..1, f p x) + ∫ x in (-1 : ℝ)..1, f q x
        have hp := (cont p).intervalIntegrable (μ := MeasureTheory.volume) (-1) 1
        have hq := (cont q).intervalIntegrable (μ := MeasureTheory.volume) (-1) 1
        rw [← intervalIntegral.integral_add hp hq]
        apply intervalIntegral.integral_mono_on (by norm_num)
          ((cont (p+q)).intervalIntegrable _ _) (hp.add hq)
        intro x _
        change ‖Polynomial.eval x (p.val + q.val)‖ ≤ ‖p.val.eval x‖ + ‖q.val.eval x‖
        rw [Polynomial.eval_add]
        exact norm_add_le _ _
    · intro p
      constructor
      · intro hz
        by_contra hn
        have hne : p.val ≠ 0 := fun h => hn (Subtype.ext h)
        have hab : (-1:ℝ) < 1 := by norm_num
        obtain ⟨x,hx,hp⟩ := (Set.Icc_infinite hab).exists_notMem_finite
          (Polynomial.finite_setOf_isRoot hne)
        have hpos : 0 < ‖p‖ := intervalIntegral.integral_pos hab (cont p).continuousOn
          (fun _ _ => norm_nonneg _) ⟨x,hx,norm_pos_iff.mpr hp⟩
        exact hpos.ne' hz
      · rintro rfl
        change (∫ x in (-1 : ℝ)..1, ‖Polynomial.eval x (0 : Polynomial ℝ)‖) = 0
        simp
  letI := NormedAddCommGroup.ofCore core
  letI := NormedSpace.ofCore core
  let L : V →L[ℝ] ℝ := LinearMap.toContinuousLinearMap ((Polynomial.leval 0).comp V.subtype)
  refine ⟨‖L‖, fun p hp => ?_⟩
  have hv : p ∈ V := Polynomial.mem_degreeLT.mpr (by rw [hp]; norm_num)
  exact L.le_opNorm ⟨p,hv⟩
