import Mathlib

section

open MeasureTheory

private lemma circleArea (r : ℝ) (hr : 0 ≤ r) :
    volume (Metric.closedBall (0 : ℂ) r) = ENNReal.ofReal (r ^ 2 * Real.pi) ∧
    volume (Metric.ball (0 : ℂ) r) = ENNReal.ofReal (r ^ 2 * Real.pi) := by
  rw [Complex.volume_closedBall, Complex.volume_ball, ENNReal.ofReal_mul (sq_nonneg r),
    ENNReal.ofReal_pow hr, ← NNReal.coe_real_pi, ENNReal.ofReal_coe_nnreal]
  exact ⟨rfl, rfl⟩

-- At height z the annulus area is 6π times the chord of the unit disk.
private lemma torusSlice (z : ℝ) :
    volume {w : ℂ | (‖w‖ - 3) ^ 2 + z ^ 2 ≤ 1} =
      ENNReal.ofReal (6 * Real.pi) * volume {x : ℝ | x ^ 2 + z ^ 2 ≤ 1} := by
  by_cases hz : z ^ 2 ≤ 1
  · let r := Real.sqrt (1 - z ^ 2)
    have hr : 0 ≤ r := Real.sqrt_nonneg _
    have hsq : r ^ 2 = 1 - z ^ 2 := Real.sq_sqrt (sub_nonneg.mpr hz)
    have hle : r ≤ 1 := by nlinarith [sq_nonneg z]
    have test (x : ℝ) : x ^ 2 + z ^ 2 ≤ 1 ↔ |x| ≤ r := by
      rw [← abs_of_nonneg hr, ← sq_le_sq, hsq]
      exact le_sub_iff_add_le.symm
    have chord : {x : ℝ | x ^ 2 + z ^ 2 ≤ 1} = Metric.closedBall (0 : ℝ) r := by
      ext x
      simp only [Set.mem_setOf_eq, test, Metric.mem_closedBall, Real.dist_eq, sub_zero]
    have ringSet : {w : ℂ | (‖w‖ - 3) ^ 2 + z ^ 2 ≤ 1} =
        Metric.closedBall (0 : ℂ) (3 + r) \ Metric.ball 0 (3 - r) := by
      ext w
      simp only [Set.mem_setOf_eq, test, abs_le, Set.mem_diff, Metric.mem_closedBall,
        Metric.mem_ball, dist_zero_right, not_lt]
      constructor <;> rintro ⟨h₁, h₂⟩ <;> constructor <;> linarith
    have hsub : Metric.ball (0 : ℂ) (3 - r) ⊆ Metric.closedBall 0 (3 + r) :=
      Metric.ball_subset_closedBall.trans (Metric.closedBall_subset_closedBall (by linarith))
    have hi := (circleArea (3 - r) (by linarith)).2
    rw [ringSet, chord, measure_diff hsub measurableSet_ball.nullMeasurableSet
        (by rw [hi]; exact ENNReal.ofReal_ne_top),
      (circleArea (3 + r) (by linarith)).1, hi, Real.volume_closedBall,
      ← ENNReal.ofReal_sub _ (by positivity), ← ENNReal.ofReal_mul (by positivity)]
    congr 1
    ring
  · have e₁ : {w : ℂ | (‖w‖ - 3) ^ 2 + z ^ 2 ≤ 1} = ∅ := by
      ext w
      simp only [Set.mem_setOf_eq, Set.notMem_empty, iff_false]
      nlinarith [sq_nonneg (‖w‖ - 3)]
    have e₂ : {x : ℝ | x ^ 2 + z ^ 2 ≤ 1} = ∅ := by
      ext x
      simp only [Set.mem_setOf_eq, Set.notMem_empty, iff_false]
      nlinarith [sq_nonneg x]
    rw [e₁, e₂, measure_empty, measure_empty, mul_zero]

private lemma torusVolume :
    volume {(x, y, z) : ℝ × ℝ × ℝ | (x ^ 2 + y ^ 2 + z ^ 2 + 8) ^ 2 ≤ 36 * (x ^ 2 + y ^ 2)} =
    ENNReal.ofReal (6 * Real.pi) * ENNReal.ofReal Real.pi := by
  have norm (w : ℂ) : w.re ^ 2 + w.im ^ 2 = ‖w‖ ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply, sq, sq]
  let E := {p : ℝ × ℝ | p.1 ^ 2 + p.2 ^ 2 ≤ 1}
  have disk : volume E = ENNReal.ofReal Real.pi := by
    rw [← Complex.volume_preserving_equiv_real_prod.measure_preimage_emb
      Complex.measurableEquivRealProd.measurableEmbedding]
    have eq : Complex.measurableEquivRealProd ⁻¹' E = Metric.closedBall (0 : ℂ) 1 := by
      ext w
      change w.re ^ 2 + w.im ^ 2 ≤ 1 ↔ _
      rw [norm, Metric.mem_closedBall, dist_zero_right]
      simp
    rw [eq, (circleArea 1 zero_le_one).1, one_pow, one_mul]
  let S := {p : (ℝ × ℝ) × ℝ | (p.1.1 ^ 2 + p.1.2 ^ 2 + p.2 ^ 2 + 8) ^ 2 ≤
    36 * (p.1.1 ^ 2 + p.1.2 ^ 2)}
  have hs : MeasurableSet S := by unfold S; exact measurableSet_le (by fun_prop) (by fun_prop)
  have he : MeasurableSet E := by unfold E; exact measurableSet_le (by fun_prop) measurable_const
  have slice (z : ℝ) : volume ((fun p => (p, z)) ⁻¹' S) =
      ENNReal.ofReal (6 * Real.pi) * volume ((fun x => (x, z)) ⁻¹' E) := by
    rw [← Complex.volume_preserving_equiv_real_prod.measure_preimage_emb
      Complex.measurableEquivRealProd.measurableEmbedding]
    have eq : Complex.measurableEquivRealProd ⁻¹' ((fun p => (p, z)) ⁻¹' S) =
        {w : ℂ | (‖w‖ - 3) ^ 2 + z ^ 2 ≤ 1} := by
      ext w
      change (w.re ^ 2 + w.im ^ 2 + z ^ 2 + 8) ^ 2 ≤ 36 * (w.re ^ 2 + w.im ^ 2) ↔ _
      rw [norm, show 36 * ‖w‖ ^ 2 = (6 * ‖w‖) ^ 2 by ring,
        sq_le_sq₀ (by positivity) (by positivity), Set.mem_setOf_eq]
      constructor <;> intro h <;> linarith
    rw [eq, torusSlice]
    rfl
  rw [← (volume_preserving_prodAssoc (α₁ := ℝ) (β₁ := ℝ) (γ₁ := ℝ)).measure_preimage_emb
    MeasurableEquiv.prodAssoc.measurableEmbedding, ← disk]
  change (volume.prod volume) S = _ * (volume.prod volume) E
  rw [Measure.prod_apply_symm hs, Measure.prod_apply_symm he]
  simp_rw [slice]
  exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top

end

noncomputable abbrev putnam_2006_a1_solution : ℝ := 6 * Real.pi ^ 2

theorem putnam_2006_a1 : ((MeasureTheory.volume {(x, y, z) : ℝ × ℝ × ℝ | (x ^ 2 + y ^ 2 + z ^ 2 + 8) ^ 2 ≤ 36 * (x ^ 2 + y ^ 2)}).toReal = putnam_2006_a1_solution) := by
  rw [torusVolume, ENNReal.toReal_mul, ENNReal.toReal_ofReal (by positivity),
    ENNReal.toReal_ofReal Real.pi_pos.le]
  unfold putnam_2006_a1_solution
  ring
