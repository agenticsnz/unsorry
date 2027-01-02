import Mathlib

open EuclideanGeometry Filter Topology Set MeasureTheory Metric

theorem putnam_1972_b4 (n : ℕ)
(hn : n > 1)
(vars : ℤ → ℤ → ℤ → (Fin 3 → ℤ))
(hvars : vars = fun a b c ↦ fun i ↦ ite (i = 0) a (ite (i = 1) b c))
: ∃ P : MvPolynomial (Fin 3) ℤ, ∀ x : ℤ, x = MvPolynomial.eval (vars (x^n) (x^(n+1)) (x + x^(n+2))) P := by
  -- Write B = x^(n+1) and C = x(1+B). Starting from x*B^(n-1),
  -- the identity x*B^k = C*B^k - x*B^(k+1) recovers all lower powers.
  have down (m k : ℕ) (he : m + k + 1 = n) :
      ∃ P : MvPolynomial (Fin 3) ℤ, ∀ x : ℤ,
        x * (x ^ (n + 1)) ^ k = MvPolynomial.eval
          (vars (x ^ n) (x ^ (n + 1)) (x + x ^ (n + 2))) P := by
    induction m generalizing k with
    | zero =>
      refine ⟨MvPolynomial.X 0 ^ n, ?_⟩
      intro x
      rw [map_pow, MvPolynomial.eval_X, hvars]
      change x * (x ^ (n + 1)) ^ k = (x ^ n) ^ n
      rw [← pow_mul, ← pow_succ', ← pow_mul]
      congr 1
      rw [← he]
      ring
    | succ m ih =>
      obtain ⟨P, hp⟩ := ih (k + 1) (by omega)
      refine ⟨MvPolynomial.X 2 * MvPolynomial.X 1 ^ k - P, ?_⟩
      intro x
      rw [map_sub, map_mul, map_pow, MvPolynomial.eval_X, MvPolynomial.eval_X, ← hp]
      rw [hvars]
      simp only [show (2 : Fin 3) ≠ 0 by decide, show (2 : Fin 3) ≠ 1 by decide,
        one_ne_zero, if_false, if_true]
      rw [pow_succ (x ^ (n + 1)) k, pow_succ x (n + 1)]
      ring
  obtain ⟨P, hp⟩ := down (n - 1) 0 (by omega)
  exact ⟨P, fun x => by simpa only [pow_zero, mul_one] using hp x⟩
