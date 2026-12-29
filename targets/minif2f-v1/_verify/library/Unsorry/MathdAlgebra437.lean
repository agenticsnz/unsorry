import Mathlib

open BigOperators Real Nat Topology Rat

private lemma integerInCubeBounds (x y : ℝ) (n : ℤ)
    (hx : -125 < x ^ 3) (hy : y ^ 3 < -27)
    (hxn : x < n) (hny : (n : ℝ) < y) : n = -4 := by
  have ho : Odd 3 := by decide
  have hl : (-5 : ℝ) < x := ho.pow_lt_pow.mp (by norm_num; exact hx)
  have hu : y < (-3 : ℝ) := ho.pow_lt_pow.mp (by norm_num; exact hy)
  have hn₁ : -5 < n := by exact_mod_cast hl.trans hxn
  have hn₂ : n < -3 := by exact_mod_cast hny.trans hu
  omega

theorem mathd_algebra_437 (x y : ℝ) (n : ℤ) (h₀ : x ^ 3 = -45) (h₁ : y ^ 3 = -101) (h₂ : x < n)
  (h₃ : ↑n < y) : n = -4 := by
  apply integerInCubeBounds x y n _ _ h₂ h₃
  · rw [h₀]
    norm_num
  · rw [h₁]
    norm_num
