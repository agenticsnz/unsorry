import Mathlib

theorem putnam_1967_a5_volume_closedBall_half_eq :
    (MeasureTheory.volume (Metric.closedBall (0 : EuclideanSpace ℝ (Fin 2)) (1 / 2))).toReal =
      Real.pi / 4 := by
  rw [EuclideanSpace.volume_closedBall]
  simp only [Fintype.card_fin, Nat.cast_ofNat, ENNReal.toReal_mul, ENNReal.toReal_pow]
  have hpi : 0 ≤ Real.pi := Real.pi_nonneg
  have hg : Real.Gamma (2 / 2 + 1) = 1 := by norm_num
  rw [hg, Real.sq_sqrt hpi, div_one,
    ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 1 / 2), ENNReal.toReal_ofReal hpi]
  ring
