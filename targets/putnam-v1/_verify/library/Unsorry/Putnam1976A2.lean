import Mathlib

open MvPolynomial

theorem putnam_1976_a2 (P Q : MvPolynomial (Fin 2) ℤ)
    (hP : P = X 0 ^ 2 * X 1 + X 0 * X 1 ^ 2)
    (hQ : Q = X 0 ^ 2 + X 0 * X 1 + X 1 ^ 2)
    (F G : ℕ → MvPolynomial (Fin 2) ℤ)
    (hF : ∀ n, F n = (X 0 + X 1) ^ n - X 0 ^ n - X 1 ^ n)
    (hG : ∀ n, G n = (X 0 + X 1) ^ n + X 0 ^ n + X 1 ^ n)
    (n : ℕ)
    (hn : 0 < n) :
    ∃ A : MvPolynomial (Fin 2) ℤ,
      F n = aeval ![P, Q] A ∨
      G n = aeval ![P, Q] A := by
  -- The three bases are roots of T^3 - Q*T - P.
  let s (m : ℕ) : MvPolynomial (Fin 2) ℤ :=
    (X 0 + X 1) ^ m + (-X 0) ^ m + (-X 1) ^ m
  have rep (m : ℕ) (hm : 0 < m) :
      ∃ A : MvPolynomial (Fin 2) ℤ, s m = aeval ![P, Q] A := by
    induction m using Nat.strong_induction_on with
    | h m ih =>
      match m with
      | 0 => omega
      | 1 =>
        refine ⟨0, ?_⟩
        rw [map_zero]
        dsimp [s]
        ring
      | 2 =>
        refine ⟨2 * X 1, ?_⟩
        rw [map_mul, map_ofNat, aeval_X]
        change s 2 = 2 * Q
        simp only [s, hQ]
        ring
      | 3 =>
        refine ⟨3 * X 0, ?_⟩
        rw [map_mul, map_ofNat, aeval_X]
        change s 3 = 3 * P
        simp only [s, hP]
        ring
      | k + 4 =>
        obtain ⟨A, ha⟩ := ih (k + 1) (by omega) (by omega)
        obtain ⟨B, hb⟩ := ih (k + 2) (by omega) (by omega)
        refine ⟨X 0 * A + X 1 * B, ?_⟩
        rw [map_add, map_mul, map_mul, aeval_X, aeval_X, ← ha, ← hb]
        change s (k + 4) = P * s (k + 1) + Q * s (k + 2)
        simp only [s, hP, hQ, pow_add]
        ring
  obtain ⟨A, ha⟩ := rep n hn
  refine ⟨A, ?_⟩
  rw [← ha]
  rcases Nat.even_or_odd n with he | ho
  · right
    simp only [s, hG, he.neg_pow]
  · left
    simp only [s, hF, ho.neg_pow, sub_eq_add_neg]
