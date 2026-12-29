import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2010_p11 (x b : ℝ) (h₀ : 0 < b) (h₁ : (7 : ℝ) ^ (x + 7) = 8 ^ x)
  (h₂ : x = Real.logb b (7 ^ 7)) : b = 8 / 7 := by
  have he := congrArg Real.log h₁
  rw [Real.log_rpow (by norm_num : (0 : ℝ) < 7),
    Real.log_rpow (by norm_num : (0 : ℝ) < 8)] at he
  have hx : x ≠ 0 := by
    intro hz
    rw [hz] at he
    linarith [Real.log_pos (by norm_num : (1 : ℝ) < 7)]
  rw [Real.logb] at h₂
  have hb : Real.log b ≠ 0 := by
    intro hz
    rw [hz, div_zero] at h₂
    exact hx h₂
  have hb' := (eq_div_iff hb).mp h₂
  rw [Real.log_pow] at hb'
  apply Real.log_injOn_pos h₀ (show (0 : ℝ) < 8 / 7 by norm_num)
  apply mul_left_cancel₀ hx
  rw [Real.log_div (by norm_num) (by norm_num)]
  norm_num at hb'
  linarith only [he, hb']
