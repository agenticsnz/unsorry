import Mathlib

/-!
Goal `amc12a-2009-p15` (AMC 12A 2009, Problem 15):
Each block of 4 consecutive terms in `∑ k ∈ Finset.Icc 1 n, k * I^k` sums to `2 - 2 * I`.
Checking the four residue classes `n = 4 * q + r` (`r ∈ {0, 1, 2, 3}`) against `48 + 49 * I`
uniquely forces `r = 1` and `q = 24`, hence `n = 97`.
-/

private lemma sum_Icc_succ (f : ℕ → ℂ) (m : ℕ) :
    (∑ k ∈ Finset.Icc 1 (m + 1), f k) = (∑ k ∈ Finset.Icc 1 m, f k) + f (m + 1) := by
  have hu : Finset.Icc 1 (m + 1) = insert (m + 1) (Finset.Icc 1 m) := by
    ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
  rw [hu, Finset.sum_insert (by simp : m + 1 ∉ Finset.Icc 1 m), add_comm]

private lemma sum_four_mul (q : ℕ) :
    (∑ k ∈ Finset.Icc 1 (4 * q), (k : ℂ) * Complex.I ^ k) =
      (2 * (q : ℂ)) - (2 * (q : ℂ)) * Complex.I := by
  induction q with
  | zero => simp
  | succ q ih =>
    have h4 : 4 * (q + 1) = 4 * q + 4 := by omega
    rw [h4, sum_Icc_succ, sum_Icc_succ, sum_Icc_succ, sum_Icc_succ, ih]
    have hI4 : Complex.I ^ (4 * q) = 1 := by
      rw [pow_mul, show Complex.I ^ 4 = 1 by ring_nf; simp, one_pow]
    have hI1 : Complex.I ^ (4 * q + 1) = Complex.I := by rw [pow_succ, hI4, one_mul]
    have hI2 : Complex.I ^ (4 * q + 2) = -1 := by rw [pow_succ, hI1, Complex.I_mul_I]
    have hI3 : Complex.I ^ (4 * q + 3) = -Complex.I := by rw [pow_succ, hI2]; ring
    have hI4' : Complex.I ^ (4 * q + 4) = 1 := by rw [pow_succ, hI3]; linear_combination -Complex.I_mul_I
    rw [hI1, hI2, hI3, hI4']
    push_cast
    ring

theorem amc12a_2009_p15 (n : ℕ) (_h₀ : 0 < n)
    (h₁ : (∑ k ∈ Finset.Icc 1 n, ↑k * Complex.I ^ k) = 48 + 49 * Complex.I) : n = 97 := by
  set q := n / 4
  set r := n % 4
  have hnr : n = 4 * q + r := (Nat.div_add_mod n 4).symm
  have hr : r < 4 := Nat.mod_lt n (by omega)
  have hI4 : Complex.I ^ (4 * q) = 1 := by
    rw [pow_mul, show Complex.I ^ 4 = 1 by ring_nf; simp, one_pow]
  have hI1 : Complex.I ^ (4 * q + 1) = Complex.I := by rw [pow_succ, hI4, one_mul]
  have hI2 : Complex.I ^ (4 * q + 2) = -1 := by rw [pow_succ, hI1, Complex.I_mul_I]
  have hI3 : Complex.I ^ (4 * q + 3) = -Complex.I := by rw [pow_succ, hI2]; ring
  interval_cases r
  · rw [hnr, Nat.add_zero, sum_four_mul] at h₁
    have hre := congrArg Complex.re h₁
    have him := congrArg Complex.im h₁
    simp at hre him
    linarith
  · rw [hnr, sum_Icc_succ, sum_four_mul, hI1] at h₁
    have hre := congrArg Complex.re h₁
    simp at hre
    have hq : q = 24 := by
      have : (q : ℝ) = 24 := by linarith
      exact_mod_cast this
    omega
  · rw [hnr, sum_Icc_succ, sum_Icc_succ, sum_four_mul, hI1, hI2] at h₁
    have hre := congrArg Complex.re h₁
    simp at hre
    have : (0 : ℝ) ≤ (q : ℝ) := Nat.cast_nonneg q
    linarith
  · rw [hnr, sum_Icc_succ, sum_Icc_succ, sum_Icc_succ, sum_four_mul, hI1, hI2, hI3] at h₁
    have hre := congrArg Complex.re h₁
    simp at hre
    have : (0 : ℝ) ≤ (q : ℝ) := Nat.cast_nonneg q
    linarith
