import Mathlib

open Set Filter Topology

theorem putnam_1988_b1 : ∀ a ≥ 2, ∀ b ≥ 2, ∃ x y z : ℤ, x > 0 ∧ y > 0 ∧ z > 0 ∧ a * b = x * y + x * z + y * z + 1 := by
  intro a ha b hb
  refine ⟨1, a - 1, b - 1, by norm_num, by linarith, by linarith, ?_⟩
  ring
