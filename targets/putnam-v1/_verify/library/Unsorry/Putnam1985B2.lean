import Mathlib

open Set Filter Topology Real Polynomial Function
abbrev putnam_1985_b2_solution : ℕ → ℕ := fun n ↦ ite (n = 101) 99 0

theorem putnam_1985_b2 (f : ℕ -> Polynomial ℕ)
  (hf0x : f 0 = 1)
  (hfn0 : ∀ n ≥ 1, (f n).eval 0 = 0)
  (hfderiv : ∀ n : ℕ, derivative (f (n + 1)) = (n + 1) * (Polynomial.comp (f n) (X + 1)))
  : Nat.factorization ((f 100).eval 1) = putnam_1985_b2_solution := by
  -- Compare the constant coefficients directly and cancel the factor k+1
  -- in every other coefficient using the formal derivatives.
  have unique (p q : Polynomial ℕ) (hz : p.eval 0 = q.eval 0)
      (hd : derivative p = derivative q) : p = q := by
    ext k
    cases k with
    | zero => simpa only [coeff_zero_eq_eval_zero] using hz
    | succ k =>
      have h := congrArg (fun r => coeff r k) hd
      simp only [coeff_derivative, Nat.cast_id] at h
      exact Nat.eq_of_mul_eq_mul_right (by omega : 0 < k + 1) h
  have closed (n : ℕ) : f (n + 1) = X * (X + (n : Polynomial ℕ) + 1) ^ n := by
    induction n with
    | zero =>
      apply unique
      · rw [hfn0 _ (by omega)]
        simp
      · rw [hfderiv, hf0x]
        simp
    | succ n ih =>
      apply unique
      · rw [hfn0 _ (by omega)]
        simp
      · rw [hfderiv, ih, derivative_mul, derivative_pow_succ]
        simp only [Nat.cast_succ, Nat.cast_id, mul_comp, pow_comp, add_comp, X_comp,
          natCast_comp, one_comp, derivative_X, derivative_natCast,
          derivative_one, map_add, C_1,
          show C n = (n : Polynomial ℕ) from map_natCast (C : ℕ →+* Polynomial ℕ) n]
        ring
  have eval : (f 100).eval 1 = 101 ^ 99 := by
    rw [closed 99, eval_mul, eval_X, eval_pow, eval_add, eval_add, eval_X, eval_natCast,
      eval_one, one_mul]
    rfl
  rw [eval, (show Nat.Prime 101 by norm_num).factorization_pow]
  funext k
  simp [Finsupp.single_apply, putnam_1985_b2_solution, eq_comm]
