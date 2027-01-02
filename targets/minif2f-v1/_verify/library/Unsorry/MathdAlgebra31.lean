import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_31 (x : NNReal) (u : ℕ → NNReal) (h₀ : ∀ n, u (n + 1) = NNReal.sqrt (x + u n))
  (h₁ : Filter.Tendsto u Filter.atTop (𝓝 9)) : 9 = NNReal.sqrt (x + 9) := by
  have h := (Filter.tendsto_add_atTop_iff_nat 1).mpr h₁
  simp_rw [h₀] at h
  exact tendsto_nhds_unique h ((NNReal.continuous_sqrt.tendsto _).comp (h₁.const_add x))
