import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic.Linarith

/-- Each point and its antipode are at distance twice the norm of the point. -/
theorem putnam_1967_a5_centsymm_subset_closedBall (K : Set (EuclideanSpace ℝ (Fin 2)))
    (hsymm : ∀ x ∈ K, -x ∈ K) (hd : ∀ P ∈ K, ∀ Q ∈ K, dist P Q ≤ 1) :
    K ⊆ Metric.closedBall 0 (1/2) := by
  intro x hx
  have h := hd x hx (-x) (hsymm x hx)
  rw [dist_eq_norm, sub_neg_eq_add, ← two_smul ℝ x, norm_smul,
    Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at h
  rw [Metric.mem_closedBall, dist_zero_right]
  linarith
