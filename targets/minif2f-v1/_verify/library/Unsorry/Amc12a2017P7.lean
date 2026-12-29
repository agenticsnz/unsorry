import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2017_p7 (f : ℕ → ℝ) (h₀ : f 1 = 2) (h₁ : ∀ n, 1 < n ∧ Even n → f n = f (n - 1) + 1)
  (h₂ : ∀ n, 1 < n ∧ Odd n → f n = f (n - 2) + 2) : f 2017 = 2018 := by
  have formula (n : ℕ) (hn : 0 < n) : f n = (n : ℝ) + 1 := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      by_cases he : n = 1
      · subst n
        rw [h₀]
        norm_num
      have hn' : 1 < n := by omega
      rcases Nat.even_or_odd n with h | h
      · rw [h₁ n ⟨hn', h⟩, ih (n - 1) (by omega) (by omega),
          Nat.cast_sub (by omega : 1 ≤ n), Nat.cast_one]
        ring
      · have ht : 2 < n := by
          obtain ⟨k, hk⟩ := h
          omega
        rw [h₂ n ⟨hn', h⟩, ih (n - 2) (by omega) (by omega),
          Nat.cast_sub ht.le, Nat.cast_ofNat]
        ring
  rw [formula 2017 (by decide)]
  norm_num
