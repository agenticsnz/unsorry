import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_405 (a b c : ℕ) (t : ℕ → ℕ) (h₀ : t 0 = 0) (h₁ : t 1 = 1)
  (h₂ : ∀ n > 1, t n = t (n - 2) + t (n - 1)) (h₃ : a ≡ 5 [MOD 16]) (h₄ : b ≡ 10 [MOD 16])
  (h₅ : c ≡ 15 [MOD 16]) : (t a + t b + t c) % 7 = 5 := by
  have ht : ∀ n, t n = Nat.fib n ∧ t (n+1) = Nat.fib (n+1) := by
    intro n
    induction n with
    | zero => exact ⟨h₀,h₁⟩
    | succ n ih =>
      refine ⟨ih.2, ?_⟩
      change t (n+2) = Nat.fib (n+2)
      rw [h₂ (n+2) (by omega), Nat.fib_add_two, show n + 2 - 2 = n by omega,
        show n + 2 - 1 = n + 1 by omega, ih.1, ih.2]
  have hp : Function.Periodic (fun k => Nat.fib k % 7) 16 := by
    intro k
    change Nat.fib (k+15+1) % 7 = Nat.fib k % 7
    rw [Nat.fib_add, Nat.add_mod, Nat.mul_mod, Nat.mul_mod (Nat.fib (k+1)),
      show Nat.fib 15 % 7 = 1 by decide +kernel,
      show Nat.fib 16 % 7 = 0 by decide +kernel]
    simp
  have hr (n : ℕ) : t n % 7 = Nat.fib (n % 16) % 7 := by
    rw [(ht n).1]
    have e : n % 16 + (n / 16) * 16 = n := by omega
    simpa only [Nat.cast_id, e] using hp.nat_mul (n / 16) (n % 16)
  change a % 16 = 5 at h₃
  change b % 16 = 10 at h₄
  change c % 16 = 15 at h₅
  rw [Nat.add_mod, Nat.add_mod (t a), hr, hr, hr, h₃,h₄,h₅]
  decide +kernel
