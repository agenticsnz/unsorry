import Mathlib.Analysis.Convex.PathConnected
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.Order.IntermediateValue

/-- The distance from `A` takes every intermediate value on the convex set. -/
theorem putnam_1967_a5_ivt_dist_one (R : Set (EuclideanSpace ℝ (Fin 2))) (hR : Convex ℝ R)
    (A B : EuclideanSpace ℝ (Fin 2)) (hA : A ∈ R) (hB : B ∈ R) (hAB : 1 ≤ dist A B) :
    ∃ Q ∈ R, dist A Q = 1 := by
  have hc : Continuous (dist A) := continuous_const.dist continuous_id
  exact hR.isPreconnected.intermediate_value hA hB hc.continuousOn ⟨by simp, hAB⟩
