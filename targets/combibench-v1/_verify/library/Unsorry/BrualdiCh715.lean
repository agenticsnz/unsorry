import Mathlib

/-!
Goal `brualdi-ch7-15` (Brualdi, Chapter 7, Exercise 15):
The ordinary generating function of `n^3` is
`X * (X^2 + 4 * X + 1) * (1 - X)⁻¹ ^ 4`.
We prove `PowerSeries.mk (fun n => (n : ℝ) ^ 3) * (1 - X) ^ 4 = X * (X^2 + 4 * X + 1)`
coefficientwise (the 4th finite difference of `n^3` vanishes for `n ≥ 4`), then multiply
by `PowerSeries.inv (1 - X) ^ 4`.
-/

private lemma coeff_mul_X_pow' (f : PowerSeries ℝ) (k n : ℕ) :
    PowerSeries.coeff n (f * PowerSeries.X ^ k) =
      if k ≤ n then PowerSeries.coeff (n - k) f else 0 := by
  induction k generalizing n with
  | zero => simp
  | succ k ih =>
    rw [pow_succ, ← mul_assoc]
    cases n with
    | zero => simp [PowerSeries.coeff_zero_mul_X]
    | succ n =>
      rw [PowerSeries.coeff_succ_mul_X, ih n]
      have hsub : n + 1 - (k + 1) = n - k := Nat.succ_sub_succ n k
      have hle : k + 1 ≤ n + 1 ↔ k ≤ n := Nat.succ_le_succ_iff
      simp only [hsub, hle]

theorem brualdi_ch7_15 :
    PowerSeries.mk (fun (n : ℕ) => (n : ℝ) ^ 3) =
      ((PowerSeries.X * (PowerSeries.X ^ 2 + 4 * PowerSeries.X + 1) *
        PowerSeries.inv (1 - PowerSeries.X) ^ 4) : PowerSeries ℝ) := by
  let f : PowerSeries ℝ := PowerSeries.mk (fun n => (n : ℝ) ^ 3)
  let X : PowerSeries ℝ := PowerSeries.X
  have hmul : f * (1 - X) ^ 4 = X * (X ^ 2 + 4 * X + 1) := by
    have hlhs : f * (1 - X) ^ 4 =
        f - (4 : ℝ) • (f * X ^ 1) + (6 : ℝ) • (f * X ^ 2) -
          (4 : ℝ) • (f * X ^ 3) + f * X ^ 4 := by
      simp only [Algebra.smul_def, map_ofNat]; ring
    have hrhs : X * (X ^ 2 + 4 * X + 1) = X ^ 3 + (4 : ℝ) • X ^ 2 + X ^ 1 := by
      simp only [Algebra.smul_def, map_ofNat]; ring
    rw [hlhs, hrhs]
    ext n
    simp only [map_add, map_sub, LinearMap.map_smul, smul_eq_mul]
    simp only [f, X, coeff_mul_X_pow', PowerSeries.coeff_X_pow, PowerSeries.coeff_mk]
    rcases n with _ | _ | _ | _ | n
    · norm_num
    · norm_num
    · norm_num
    · norm_num
    · have h1 : 1 ≤ n + 4 := by omega
      have h2 : 2 ≤ n + 4 := by omega
      have h3 : 3 ≤ n + 4 := by omega
      have h4 : 4 ≤ n + 4 := by omega
      have e1 : n + 4 - 1 = n + 3 := by omega
      have e2 : n + 4 - 2 = n + 2 := by omega
      have e3 : n + 4 - 3 = n + 1 := by omega
      have e4 : n + 4 - 4 = n := by omega
      have ne1 : n + 4 ≠ 1 := by omega
      have ne2 : n + 4 ≠ 2 := by omega
      have ne3 : n + 4 ≠ 3 := by omega
      simp only [h1, h2, h3, h4, e1, e2, e3, e4, ne1, ne2, ne3, ite_true, ite_false]
      push_cast
      ring
  have hunit : (1 - X) * PowerSeries.inv (1 - X) = 1 := by
    apply PowerSeries.mul_inv_cancel
    simp [X]
  have hunit4 : (1 - X) ^ 4 * PowerSeries.inv (1 - X) ^ 4 = 1 := by
    rw [← mul_pow, hunit, one_pow]
  calc
    f = f * ((1 - X) ^ 4 * PowerSeries.inv (1 - X) ^ 4) := by rw [hunit4, mul_one]
    _ = (f * (1 - X) ^ 4) * PowerSeries.inv (1 - X) ^ 4 := by ring
    _ = X * (X ^ 2 + 4 * X + 1) * PowerSeries.inv (1 - X) ^ 4 := by rw [hmul]
