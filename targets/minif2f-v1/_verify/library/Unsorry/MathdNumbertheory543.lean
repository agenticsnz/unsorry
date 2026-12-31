import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

-- The original summand is constant, so its bound variable k is unused.
set_option linter.unusedVariables false in
theorem mathd_numbertheory_543 : (∑ k ∈ Nat.divisors (30 ^ 4), 1) - 2 = 123 := by
  have hc (a b c n : ℕ) (ha : a.Prime) (hb : b.Prime) (hc : c.Prime)
      (hab : Nat.Coprime (a^4) (b^4)) (habc : Nat.Coprime (a^4*b^4) (c^4))
      (he : n = a^4*b^4*c^4) :
      (∑ _k ∈ n.divisors, 1) - 2 = 123 := by
    simp only [Finset.sum_const, smul_eq_mul, mul_one]
    rw [he, habc.card_divisors_mul, hab.card_divisors_mul, Nat.divisors_prime_pow ha,
      Nat.divisors_prime_pow hb, Nat.divisors_prime_pow hc]
    simp only [Finset.card_map, Finset.card_range]
  exact hc 2 3 5 (30^4) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by norm_num)
