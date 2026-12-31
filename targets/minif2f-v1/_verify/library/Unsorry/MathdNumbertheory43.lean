import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_43 : IsGreatest { n : ℕ | 15 ^ n ∣ 942! } 233 := by
  have h₃ (n : ℕ) : 3 ^ n ∣ 942! ↔ n ≤ 467 := by
    rw [Nat.Prime.pow_dvd_factorial_iff (by decide : Nat.Prime 3)
      (Nat.log_lt_of_lt_pow (by decide : (942 : ℕ) ≠ 0) (by decide : 942 < 3 ^ 7))]
    rw [show (∑ i ∈ Finset.Ico 1 7, 942 / 3 ^ i : ℕ) = 467 by decide +kernel]
  have h₅ (n : ℕ) : 5 ^ n ∣ 942! ↔ n ≤ 233 := by
    rw [Nat.Prime.pow_dvd_factorial_iff (by decide : Nat.Prime 5)
      (Nat.log_lt_of_lt_pow (by decide : (942 : ℕ) ≠ 0) (by decide : 942 < 5 ^ 5))]
    rw [show (∑ i ∈ Finset.Ico 1 5, 942 / 5 ^ i : ℕ) = 233 by decide +kernel]
  constructor
  · change (3 * 5) ^ 233 ∣ 942!
    rw [mul_pow]
    have hc := Nat.coprime_pow_primes 233 233 (by decide : Nat.Prime 3)
      (by decide : Nat.Prime 5) (by decide)
    exact hc.mul_dvd_of_dvd_of_dvd ((h₃ _).2 (by decide)) ((h₅ _).2 le_rfl)
  · intro n hn
    exact (h₅ n).1 (dvd_trans (pow_dvd_pow_of_dvd (by decide : 5 ∣ (15 : ℕ)) n) hn)
