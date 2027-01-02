import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_224 (S : Finset ℕ)
  (h₀ : ∀ n : ℕ, n ∈ S ↔ Real.sqrt n < 7 / 2 ∧ 2 < Real.sqrt n) : S.card = 8 := by
  have hs : S = Finset.Icc 5 12 := by
    ext n
    rw [h₀, Real.sqrt_lt' (by norm_num), Real.lt_sqrt (by norm_num), Finset.mem_Icc]
    constructor
    · rintro ⟨ha,hb⟩
      have hn : 4 < n := by exact_mod_cast (show (4 : ℝ) < n by linarith)
      have hm : n < 13 := by exact_mod_cast (show (n : ℝ) < 13 by linarith)
      omega
    · rintro ⟨ha,hb⟩
      have h₁ : (5 : ℝ) ≤ n := by exact_mod_cast ha
      have h₂ : (n : ℝ) ≤ 12 := by exact_mod_cast hb
      constructor <;> linarith
  rw [hs]
  decide
