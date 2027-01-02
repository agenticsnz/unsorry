import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_13 (u v : ℕ) (S : Set ℕ)
  (h₀ : ∀ n : ℕ, n ∈ S ↔ 0 < n ∧ 14 * n % 100 = 46) (h₁ : IsLeast S u)
  (h₂ : IsLeast (S \ {u}) v) : (u + v : ℚ) / 2 = 64 := by
  have hu : u = 39 := by
    apply h₁.unique
    constructor
    · rw [h₀]
      decide
    · intro n hn
      rw [h₀] at hn
      omega
  have hv : v = 89 := by
    apply h₂.unique
    constructor
    · simp only [Set.mem_diff, h₀, Set.mem_singleton_iff, hu]
      decide
    · intro n hn
      simp only [Set.mem_diff, h₀, Set.mem_singleton_iff, hu] at hn
      omega
  rw [hu, hv]
  norm_num
