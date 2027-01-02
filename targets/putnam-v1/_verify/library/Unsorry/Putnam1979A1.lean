import Mathlib

abbrev putnam_1979_a1_solution : Multiset ℕ := Multiset.replicate 659 3 + {2}

theorem putnam_1979_a1 (P : Multiset ℕ → Prop)
    (hP : ∀ a, P a ↔ Multiset.card a > 0 ∧ (∀ i ∈ a, i > 0) ∧ a.sum = 1979) :
    P putnam_1979_a1_solution ∧ ∀ a : Multiset ℕ, P a → putnam_1979_a1_solution.prod ≥ a.prod := by
  -- Cubing removes fractional exponents. Any part other than 3 costs
  -- at least a factor of 8/9 in the upper bound for the cubed product.
  have large (k : ℕ) : 9 * (k + 4) ^ 3 ≤ 8 * 3 ^ (k + 4) := by
    induction k with
    | zero => decide
    | succ k ih =>
      rw [show k.succ + 4 = k + 4 + 1 by omega, pow_succ 3 (k + 4)]
      have step : (k + 4 + 1) ^ 3 ≤ 3 * (k + 4) ^ 3 := by
        ring_nf
        omega
      linarith
  have sharp (k : ℕ) (hk : k ≠ 3) : 9 * k ^ 3 ≤ 8 * 3 ^ k := by
    by_cases h : k < 4
    · interval_cases k <;> first | contradiction | decide
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le (show 4 ≤ k by omega)
      rw [add_comm 4 j]
      exact large j
  have weak (k : ℕ) : k ^ 3 ≤ 3 ^ k := by
    by_cases hk : k = 3
    · subst k; decide
    · have := sharp k hk
      omega
  have bound (a : Multiset ℕ) :
      a.prod ^ 3 ≤ 3 ^ a.sum ∧
      (a.sum % 3 ≠ 0 → 9 * a.prod ^ 3 ≤ 8 * 3 ^ a.sum) := by
    induction a using Multiset.induction_on with
    | empty => simp
    | @cons k a ih =>
      rw [Multiset.prod_cons, Multiset.sum_cons, mul_pow, pow_add]
      refine ⟨Nat.mul_le_mul (weak k) ih.1, ?_⟩
      intro hs
      by_cases hk : k = 3
      · subst k
        have h := ih.2 (by omega)
        linarith
      · rw [← mul_assoc, ← mul_assoc]
        exact Nat.mul_le_mul (sharp k hk) ih.1
  constructor
  · rw [hP]
    unfold putnam_1979_a1_solution
    refine ⟨?_, ?_, ?_⟩
    · rw [Multiset.card_add, Multiset.card_replicate, Multiset.card_singleton]
      decide
    · intro i hi
      rw [Multiset.mem_add, Multiset.mem_replicate, Multiset.mem_singleton] at hi
      omega
    · rw [Multiset.sum_add, Multiset.sum_replicate, Multiset.sum_singleton, smul_eq_mul]
  intro a ha
  have hs := ((hP a).mp ha).2.2
  have h := (bound a).2 (by rw [hs]; decide)
  rw [hs] at h
  change a.prod ≤ _
  apply (Nat.pow_le_pow_iff_left (by decide : (3 : ℕ) ≠ 0)).mp
  apply Nat.le_of_mul_le_mul_left _ (by decide : 0 < (9 : ℕ))
  rw [putnam_1979_a1_solution, Multiset.prod_add, Multiset.prod_replicate,
    Multiset.prod_singleton]
  exact h.trans (by decide +kernel)
