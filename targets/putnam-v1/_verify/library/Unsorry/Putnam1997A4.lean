import Mathlib

open Filter Topology

theorem putnam_1997_a4 (G : Type*)
[Group G]
(φ : G → G)
(hφ : ∀ g1 g2 g3 h1 h2 h3 : G, (g1 * g2 * g3 = 1 ∧ h1 * h2 * h3 = 1) → φ g1 * φ g2 * φ g3 = φ h1 * φ h2 * φ h3)
: ∃ a : G, let ψ := fun g => a * φ g; ∀ x y : G, ψ (x * y) = ψ x * ψ y := by
  have h (x y : G) : φ x * φ y = φ 1 * φ (x * y) := by
    exact mul_right_cancel (hφ x y (x * y)⁻¹ 1 (x * y) (x * y)⁻¹ (by simp only [one_mul, mul_inv_cancel, and_self]))
  have hc (x : G) : φ x * (φ 1)⁻¹ = (φ 1)⁻¹ * φ x := by
    have comm : Commute (φ x) (φ 1) := by
      simpa only [mul_one] using h x 1
    exact comm.inv_right.eq
  refine ⟨(φ 1)⁻¹, ?_⟩
  intro ψ x y
  change (φ 1)⁻¹ * φ (x * y) = (φ 1)⁻¹ * φ x * ((φ 1)⁻¹ * φ y)
  rw [mul_assoc, ← mul_assoc (φ x), hc, mul_assoc (φ 1)⁻¹ (φ x), h, inv_mul_cancel_left]
