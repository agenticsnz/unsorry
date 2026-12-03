import Mathlib.Data.Set.Card
import Mathlib.Tactic.Linarith

/-- A set occupying more than half a finite group meets each translate of its inverse. -/
theorem putnam_1968_b2 {G : Type*} [Group G] (hG : Finite G) (A : Set G)
    (hA : A.ncard > (Nat.card G : ℚ) / 2) :
    ∀ g : G, ∃ x ∈ A, ∃ y ∈ A, g = x * y := by
  letI := hG
  intro g
  have hinj : Function.Injective (fun y : G => g * y⁻¹) :=
    fun _ _ h => inv_injective (mul_left_cancel h)
  have hcard : Nat.card G < A.ncard + ((fun y : G => g * y⁻¹) '' A).ncard := by
    rw [Set.ncard_image_of_injective A hinj]
    have hq : (Nat.card G : ℚ) < (A.ncard : ℚ) + A.ncard := by linarith
    exact_mod_cast hq
  obtain ⟨x, hx, y, hy, rfl⟩ := Set.nonempty_inter_of_lt_ncard_add_ncard hcard
  exact ⟨g * y⁻¹, hx, y, hy, (inv_mul_cancel_right g y).symm⟩
