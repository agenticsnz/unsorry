import Mathlib

open Complex

theorem putnam_1989_a3 (z : ℂ)
(hz : 11 * z ^ 10 + 10 * I * z ^ 9 + 10 * I * z - 11 = 0)
: (‖z‖ = 1) := by
  have heq : z ^ 9 * (11 * z + 10 * I) = 11 - 10 * I * z := by
    linear_combination hz
  have hmul : Complex.normSq z ^ 9 * Complex.normSq (11 * z + 10 * I) =
      Complex.normSq (11 - 10 * I * z) := by
    have h := congrArg Complex.normSq heq
    rw [map_mul, map_pow] at h
    exact h
  have hdiff : Complex.normSq (11 * z + 10 * I) - Complex.normSq (11 - 10 * I * z) =
      21 * (Complex.normSq z - 1) := by
    simp [Complex.normSq_apply]
    ring
  set r := Complex.normSq z
  set A := Complex.normSq (11 * z + 10 * I)
  have hr0 : 0 ≤ r := Complex.normSq_nonneg z
  have hA0 : 0 ≤ A := Complex.normSq_nonneg (11 * z + 10 * I)
  have hS : 0 < r ^ 8 + r ^ 7 + r ^ 6 + r ^ 5 + r ^ 4 + r ^ 3 + r ^ 2 + r + 1 := by
    have h2 : 0 ≤ r ^ 2 := pow_nonneg hr0 2
    have h3 : 0 ≤ r ^ 3 := pow_nonneg hr0 3
    have h4 : 0 ≤ r ^ 4 := pow_nonneg hr0 4
    have h5 : 0 ≤ r ^ 5 := pow_nonneg hr0 5
    have h6 : 0 ≤ r ^ 6 := pow_nonneg hr0 6
    have h7 : 0 ≤ r ^ 7 := pow_nonneg hr0 7
    have h8 : 0 ≤ r ^ 8 := pow_nonneg hr0 8
    linarith
  have hprod :
      (r - 1) * (A * (r ^ 8 + r ^ 7 + r ^ 6 + r ^ 5 + r ^ 4 + r ^ 3 + r ^ 2 + r + 1) + 21) = 0 := by
    calc
      (r - 1) * (A * (r ^ 8 + r ^ 7 + r ^ 6 + r ^ 5 + r ^ 4 + r ^ 3 + r ^ 2 + r + 1) + 21)
          = r ^ 9 * A - A + 21 * (r - 1) := by ring
      _ = Complex.normSq (11 - 10 * I * z) - A + (A - Complex.normSq (11 - 10 * I * z)) := by
          rw [hmul, ← hdiff]
      _ = 0 := by ring
  have hpos : 0 < A * (r ^ 8 + r ^ 7 + r ^ 6 + r ^ 5 + r ^ 4 + r ^ 3 + r ^ 2 + r + 1) + 21 := by
    nlinarith
  have hr1 : Complex.normSq z = 1 :=
    sub_eq_zero.mp ((mul_eq_zero.mp hprod).resolve_right (ne_of_gt hpos))
  rw [Complex.norm_def, hr1]
  exact Real.sqrt_one
