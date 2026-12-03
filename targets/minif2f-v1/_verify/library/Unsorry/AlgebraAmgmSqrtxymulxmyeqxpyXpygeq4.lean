import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem algebra_amgm_sqrtxymulxmyeqxpy_xpygeq4 (x y : ℝ) (h₀ : 0 < x ∧ 0 < y) (h₁ : y ≤ x)
  (h₂ : Real.sqrt (x * y) * (x - y) = x + y) : x + y ≥ 4 := by
  have hxy : 0 < x * y := mul_pos h₀.1 h₀.2
  have hsum : 0 < x + y := add_pos h₀.1 h₀.2
  -- x - y ≠ 0: иначе левая часть h₂ равна нулю
  have hne : x - y ≠ 0 := by
    intro h
    rw [h, mul_zero] at h₂
    linarith
  -- d > 0 из h₁ и hne
  have hd : 0 < x - y := lt_of_le_of_ne (by linarith) (Ne.symm hne)
  -- ключ: возведение h₂ в квадрат, sqrt(xy)^2 = xy
  have hsq : (x + y) ^ 2 = x * y * (x - y) ^ 2 := by
    have h := congrArg (fun t => t ^ 2) h₂
    simp only [mul_pow, Real.sq_sqrt (le_of_lt hxy)] at h
    linarith
  -- 4xy = m^2 - d^2
  have h4xy : 4 * x * y = (x + y) ^ 2 - (x - y) ^ 2 := by ring
  -- d^4 = m^2 * (d^2 - 4)
  have hkey : (x - y) ^ 4 = (x + y) ^ 2 * ((x - y) ^ 2 - 4) := by
    nlinarith [hsq, h4xy]
  -- d^2 > 4: иначе d^4 = m^2 * (d^2 - 4) ≤ 0
  have hd2 : 0 < (x - y) ^ 2 - 4 := by
    have d4 : 0 < (x - y) ^ 4 := by nlinarith [hd]
    by_contra hle
    push_neg at hle
    have hle2 : (x + y) ^ 2 * ((x - y) ^ 2 - 4) ≤ 0 := by
      nlinarith [sq_nonneg (x + y), hle]
    rw [← hkey] at hle2
    linarith
  by_contra h
  push_neg at h
  -- m < 4 → m^2 < 16 → d^4 < 16(d^2 - 4); но d^4 ≥ 16(d^2-4) как (d^2-8)^2 ≥ 0
  have h16 : (x + y) ^ 2 < 16 := by nlinarith [hsum, h]
  nlinarith [hkey, hd2, h16, sq_nonneg ((x - y) ^ 2 - 8)]
