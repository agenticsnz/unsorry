import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_668 (l r : ZMod 7) (h₀ : l = (2 + 3)⁻¹) (h₁ : r = 2⁻¹ + 3⁻¹) :
  l - r = 1 := by
  have hinv (a b : ZMod 7) (hn : a ≠ 0) (hm : a * b = 1) : a⁻¹ = b := by
    haveI : Fact (Nat.Prime 7) := ⟨by decide⟩
    exact (mul_eq_one_iff_inv_eq₀ hn).mp hm
  have h₅ := hinv (2+3) 3 (by decide) (by decide)
  have h₂ := hinv 2 4 (by decide) (by decide)
  have h₃ := hinv 3 5 (by decide) (by decide)
  rw [h₀,h₁,h₅,h₂,h₃]
  decide
