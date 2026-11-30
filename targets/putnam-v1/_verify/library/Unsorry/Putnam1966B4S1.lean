import Mathlib.Combinatorics.Pigeonhole
import Mathlib.Order.Interval.Finset.Nat

/-- Among `m * n + 1` elements colored with `n` colors, one color occurs at least `m + 1` times. -/
theorem putnam_1966_b4_pigeonhole (m n : ℕ) (S : Finset ℕ) (c : ℕ → ℕ)
    (hcard : S.card = m * n + 1) (hc : ∀ i ∈ S, c i ∈ Finset.Icc 1 n) :
    ∃ v ∈ Finset.Icc 1 n, m + 1 ≤ (S.filter (fun i => c i = v)).card := by
  have h : (Finset.Icc 1 n).card * m < S.card := by
    simp [Nat.card_Icc, hcard, Nat.mul_comm]
  exact Finset.exists_lt_card_fiber_of_mul_lt_card_of_maps_to hc h
