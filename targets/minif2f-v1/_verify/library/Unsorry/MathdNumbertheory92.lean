import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_92 (n : ℕ) (h₀ : 5 * n % 17 = 8) : n % 17 = 5 := by
  have h : 5 * n ≡ 8 [MOD 17] := h₀
  have hs : 7 * 5 ≡ 1 [MOD 17] := by decide
  have he := h.mul_left 7
  rw [← mul_assoc] at he
  have ha := (hs.mul_right n).symm.trans he
  rw [one_mul] at ha
  exact ha
