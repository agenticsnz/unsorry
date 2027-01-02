import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem numbertheory_prmdvsneqnsqmodpeq0 (n : ℤ) (p : ℕ) (h₀ : Nat.Prime p) :
  ↑p ∣ n ↔ n ^ 2 % p = 0 := by
  rw [← Int.dvd_iff_emod_eq_zero]
  have hp : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp h₀
  exact ⟨fun h => dvd_pow h (by decide), hp.dvd_of_dvd_pow⟩
