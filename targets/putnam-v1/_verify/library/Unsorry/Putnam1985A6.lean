import Mathlib

open Set Filter Topology Real Polynomial
noncomputable abbrev putnam_1985_a6_solution : Polynomial ℝ := 6 * X ^ 2 + 5 * X + 1

theorem putnam_1985_a6 (Γ : Polynomial ℝ → ℝ)
  (f : Polynomial ℝ)
  (hΓ : Γ = fun p ↦ ∑ k ∈ Finset.range (p.natDegree + 1), coeff p k ^ 2)
  (hf : f = 3 * X ^ 2 + 7 * X + 2) :
  let g := putnam_1985_a6_solution;
  g.eval 0 = 1 ∧ ∀ n : ℕ, n ≥ 1 → Γ (f ^ n) = Γ (g ^ n) := by
  intro g
  constructor
  · norm_num [g, putnam_1985_a6_solution]
  intro n _
  -- The sum of squares is the central coefficient of the product with the reverse.
  have central (p : Polynomial ℝ) : Γ p = (p * p.reverse).coeff p.natDegree := by
    rw [hΓ, coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk]
    refine Finset.sum_congr rfl fun i hi => ?_
    have hi' : i ≤ p.natDegree := Nat.le_of_lt_succ (Finset.mem_range.mp hi)
    rw [coeff_reverse, revAt_le (Nat.sub_le _ _), Nat.sub_sub_self hi', sq]
  have powers (p : Polynomial ℝ) (k : ℕ) : (p^k).reverse = p.reverse^k := by
    induction k with
    | zero => simp [Polynomial.reverse, reflect_one]
    | succ k ih => rw [pow_succ, reverse_mul_of_domain, ih, pow_succ]
  have df : f.natDegree = 2 := by rw [hf]; compute_degree!
  have dg : g.natDegree = 2 := by unfold g putnam_1985_a6_solution; compute_degree!
  have swap (a b c : ℝ) : reflect 2 (C a * X^2 + C b * X + C c) =
      C a + C b * X + C c * X^2 := by
    have e : reflect 2 (X : Polynomial ℝ) = X := by
      simpa using (reflect_monomial (R := ℝ) 2 1)
    rw [reflect_add, reflect_add, reflect_C_mul_X_pow, reflect_C_mul, e, reflect_C]
    norm_num
  have equal : f * f.reverse = g * g.reverse := by
    unfold Polynomial.reverse
    rw [df, dg, hf]
    have u := swap 3 7 2
    have v := swap 6 5 1
    simp only [C_ofNat, map_one] at u v
    unfold g putnam_1985_a6_solution
    rw [u,v]
    ring
  rw [central, central, powers, powers, ← mul_pow, ← mul_pow, equal,
    natDegree_pow, natDegree_pow, df, dg]
