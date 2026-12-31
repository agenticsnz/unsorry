import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_412 (x y : ℤ) (h₀ : x % 19 = 4) (h₁ : y % 19 = 7) :
  (x + 1) ^ 2 * (y + 5) ^ 3 % 19 = 13 := by
  have hx : x ≡ 4 [ZMOD 19] := h₀
  have hy : y ≡ 7 [ZMOD 19] := h₁
  exact ((hx.add_right 1).pow 2).mul ((hy.add_right 5).pow 3)
