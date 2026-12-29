import Mathlib

open Set MvPolynomial

private lemma euler_coeff (p : MvPolynomial (Fin 2) ℝ) (j : Fin 2) (i : Fin 2 →₀ ℕ) :
    coeff i (X j * pderiv j p) = (i j : ℝ) * coeff i p := by
  induction p using MvPolynomial.induction_on' with
  | monomial m r =>
    rw [X_mul_pderiv_monomial, coeff_smul, nsmul_eq_mul, coeff_monomial]
    split
    · subst_vars
      rfl
    · simp
  | add p q hp hq => rw [map_add, mul_add, coeff_add, hp, hq, coeff_add, mul_add]

private lemma positive_power (n : ℕ) (i : Fin 2 →₀ ℕ) :
    0 ≤ coeff i ((X 0 + X 1 : MvPolynomial (Fin 2) ℝ) ^ n) := by
  induction n generalizing i with
  | zero =>
    rw [pow_zero, coeff_one]
    split <;> norm_num
  | succ n ih =>
    rw [pow_succ', add_mul, coeff_add, coeff_X_mul', coeff_X_mul']
    apply add_nonneg <;> split <;> first | apply ih | exact le_rfl

private lemma mixed_derivative (n : ℕ) :
    let s := (X 0 + X 1 : MvPolynomial (Fin 2) ℝ)
    X 0 * pderiv 0 (X 1 * pderiv 1 (s ^ (n + 2))) =
      C (((n : ℝ) + 2) * (n + 1)) * (X 0 * X 1 * s ^ n) := by
  dsimp only
  rw [pderiv_pow, map_add, pderiv_X_of_ne (by decide : (0 : Fin 2) ≠ 1),
    pderiv_X_self, zero_add, mul_one, pderiv_mul,
    pderiv_X_of_ne (by decide : (1 : Fin 2) ≠ 0), zero_mul, zero_add,
    show n + 2 - 1 = n + 1 by omega, pderiv_mul, Derivation.map_natCast, zero_mul, zero_add,
    pderiv_pow, map_add, pderiv_X_self, pderiv_X_of_ne (by decide : (1 : Fin 2) ≠ 0)]
  simp only [Nat.add_sub_cancel, map_mul, map_add, map_natCast, map_ofNat, map_one,
    Nat.cast_add, Nat.cast_ofNat, Nat.cast_one]
  ring

theorem putnam_1971_a4 (ε : ℝ)
(hε : 0 < ε ∧ ε < 1)
(P : ℕ → ℝ → MvPolynomial (Fin 2) ℝ)
(hP : P = fun (n : ℕ) (δ : ℝ) => (MvPolynomial.X 0 + MvPolynomial.X 1)^n * ((MvPolynomial.X 0)^2 - (MvPolynomial.C (2 - δ))*(MvPolynomial.X 0)*(MvPolynomial.X 1) + (MvPolynomial.X 1)^2))
: ∃ N : ℕ, ∀ n ≥ N, ∀ i : Fin 2 →₀ ℕ, MvPolynomial.coeff i (P n ε) ≥ 0 := by
  obtain ⟨N, hN⟩ := exists_nat_gt (4 / ε)
  refine ⟨N, ?_⟩
  intro n hn i
  let s := (X 0 + X 1 : MvPolynomial (Fin 2) ℝ)
  have expand : P n ε = s ^ (n + 2) - C (4 - ε) * (X 0 * X 1 * s ^ n) := by
    rw [hP]
    dsimp only [s]
    rw [pow_add, map_sub, map_sub, map_ofNat, map_ofNat]
    ring
  rw [expand, coeff_sub, coeff_C_mul]
  have he := congrArg (coeff i) (mixed_derivative n)
  change coeff i (X 0 * pderiv 0 (X 1 * pderiv 1 (s ^ (n + 2)))) = _ at he
  rw [euler_coeff, euler_coeff, coeff_C_mul] at he
  let b := ((n : ℝ) + 2) * (n + 1)
  have hb : 0 < b := by unfold b; positivity
  suffices hm : 0 ≤ (b - (4 - ε) * i 0 * i 1) * coeff i (s ^ (n + 2)) by
    apply nonneg_of_mul_nonneg_right _ hb
    convert hm using 1
    unfold b
    unfold s at *
    linear_combination (4 - ε) * he
  by_cases hz : coeff i (s ^ (n + 2)) = 0
  · rw [hz, mul_zero]
  apply mul_nonneg _ (positive_power _ _)
  have hd := (((isHomogeneous_X ℝ (0 : Fin 2)).add (isHomogeneous_X ℝ 1)).pow (n + 2)) hz
  have deg : i.degree = 1 * (n + 2) := by rw [Finsupp.degree_eq_weight_one]; exact hd
  rw [Finsupp.degree_eq_sum, Fin.sum_univ_two, one_mul] at deg
  have hsum : (i 0 : ℝ) + i 1 = (n : ℝ) + 2 := by exact_mod_cast deg
  have hle : 4 ≤ ((n : ℝ) + 2) * ε := by
    apply (div_le_iff₀ hε.1).mp
    exact hN.le.trans (by exact_mod_cast (show N ≤ n + 2 by omega))
  have h1 := mul_nonneg (show 0 ≤ 4 - ε by linarith [hε.2])
    (sq_nonneg ((i 0 : ℝ) - i 1))
  have h2 := mul_nonneg (show 0 ≤ (n : ℝ) + 2 by positivity) (sub_nonneg.mpr hle)
  unfold b
  linear_combination h1 / 4 + h2 / 4 +
    (4 - ε) * ((i 0 : ℝ) + i 1 + (n + 2)) / 4 * hsum
