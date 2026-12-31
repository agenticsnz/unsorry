import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_185 (s : Finset ℤ) (f : ℤ → ℤ) (h₀ : ∀ x, f x = abs (x + 4))
  (h₁ : ∀ x, x ∈ s ↔ f x < 9) : s.card = 17 := by
  have hs : s = Finset.Icc (-12 : ℤ) 4 := by
    ext x
    rw [h₁, h₀, abs_lt, Finset.mem_Icc]
    omega
  rw [hs]
  decide
