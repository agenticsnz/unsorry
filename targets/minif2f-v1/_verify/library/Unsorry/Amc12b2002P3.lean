import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12b_2002_p3 (S : Finset ℕ)
  -- note: we use (n^2 + 2 - 3 * n) over (n^2 - 3 * n + 2) because nat subtraction truncates the latter at 1 and 2
  (h₀ : ∀ n : ℕ, n ∈ S ↔ 0 < n ∧ Nat.Prime (n ^ 2 + 2 - 3 * n)) :
  S.card = 1 := by
  have hs : S = {3} := by
    ext n
    rw [h₀, Finset.mem_singleton]
    by_cases h : n ≤ 3
    · interval_cases n <;> norm_num
    obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le' (show 4 ≤ n by omega)
    have he : (k + 4) ^ 2 + 2 - 3 * (k + 4) = (k + 3) * (k + 2) :=
      Nat.sub_eq_of_eq_add (by ring)
    have hn : ¬Nat.Prime ((k + 3) * (k + 2)) := Nat.not_prime_mul (by omega) (by omega)
    simp [he, hn, show k + 4 ≠ 3 by omega]
  rw [hs, Finset.card_singleton]
