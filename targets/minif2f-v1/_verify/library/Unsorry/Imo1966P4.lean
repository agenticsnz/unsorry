import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

private lemma sin_two_pow_mul_ne_zero (x : ℝ)
    (h₀ : ∀ k : ℕ, 0 < k → ∀ m : ℤ, x ≠ m * π / 2 ^ k) (k : ℕ) :
    Real.sin (2 ^ k * x) ≠ 0 := by
  intro hsin
  rw [Real.sin_eq_zero_iff] at hsin
  rcases hsin with ⟨m, hm⟩
  have hm' : 2 ^ k * x = (m : ℝ) * π := by linarith
  apply h₀ (k + 1) (Nat.succ_pos k) (2 * m)
  have h2k1 : (2 : ℝ) ^ (k + 1) ≠ 0 := by positivity
  have hcast : ((2 * m : ℤ) : ℝ) = 2 * (m : ℝ) := by push_cast; ring
  rw [hcast, eq_div_iff h2k1]
  calc x * 2 ^ (k + 1) = 2 * (2 ^ k * x) := by rw [pow_succ]; ring
    _ = 2 * ((m : ℝ) * π) := by rw [hm']
    _ = 2 * (m : ℝ) * π := by ring

private lemma one_div_sin_two_mul (y : ℝ) (h2 : Real.sin (2 * y) ≠ 0) :
    1 / Real.sin (2 * y) = 1 / Real.tan y - 1 / Real.tan (2 * y) := by
  have hsin2 : Real.sin (2 * y) = 2 * Real.sin y * Real.cos y := Real.sin_two_mul y
  have hcos2 : Real.cos (2 * y) = 2 * Real.cos y ^ 2 - 1 := Real.cos_two_mul y
  have hy : Real.sin y ≠ 0 := by
    intro h
    apply h2
    rw [hsin2, h]
    ring
  rw [Real.tan_eq_sin_div_cos, Real.tan_eq_sin_div_cos, one_div_div, one_div_div]
  rw [div_sub_div _ _ hy h2, div_eq_div_iff h2 (mul_ne_zero hy h2)]
  rw [hsin2, hcos2]
  ring

theorem imo_1966_p4 (n : ℕ) (x : ℝ) (h₀ : ∀ k : ℕ, 0 < k → ∀ m : ℤ, x ≠ m * π / 2 ^ k)
  (h₁ : 0 < n) :
  (∑ k ∈ Finset.Icc 1 n, 1 / Real.sin (2 ^ k * x)) = 1 / Real.tan x - 1 / Real.tan (2 ^ n * x) := by
  induction n, h₁ using Nat.le_induction with
  | base =>
    rw [Finset.Icc_self, Finset.sum_singleton, pow_one]
    have hsin : Real.sin (2 * x) ≠ 0 := by
      have h := sin_two_pow_mul_ne_zero x h₀ 1
      rwa [pow_one] at h
    exact one_div_sin_two_mul x hsin
  | succ k _ ih =>
    have hIcc : Finset.Icc 1 (k + 1) = insert (k + 1) (Finset.Icc 1 k) := by
      ext i
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hnotmem : (k + 1) ∉ Finset.Icc 1 k := by
      simp only [Finset.mem_Icc]
      omega
    rw [hIcc, Finset.sum_insert hnotmem, ih]
    have hpow : (2 : ℝ) ^ (k + 1) * x = 2 * (2 ^ k * x) := by rw [pow_succ]; ring
    have hsin : Real.sin (2 * (2 ^ k * x)) ≠ 0 := by
      rw [← hpow]
      exact sin_two_pow_mul_ne_zero x h₀ (k + 1)
    have hstep := one_div_sin_two_mul (2 ^ k * x) hsin
    rw [← hpow] at hstep
    rw [hstep]
    ring
