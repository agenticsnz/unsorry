import Mathlib

open Polynomial Real Complex Matrix Filter Topology Multiset
abbrev putnam_1975_b4_solution : Prop := False

theorem putnam_1975_b4 (P : ℝ × ℝ → Prop)
(hP : P = fun (x, y) => x^2 + y^2 = 1)
: (∃ B ⊆ setOf P, IsClosed B ∧ ∀ x y : ℝ, P (x, y) → Xor' ((x, y) ∈ B) ((-x, -y) ∈ B)) ↔ putnam_1975_b4_solution := by
  subst P
  refine ⟨?_, False.elim⟩
  rintro ⟨B, _, hB, h⟩
  let f (t : ℝ) := (Real.cos t, Real.sin t)
  let g (t : ℝ) := (-Real.cos t, -Real.sin t)
  -- On the parameter line, the two closed preimages are complementary.
  have hc : (f ⁻¹' B)ᶜ = g ⁻¹' B := by
    ext t
    exact xor_iff_not_iff'.mp (h _ _ (Real.cos_sq_add_sin_sq t))
  have hcl : IsClopen (f ⁻¹' B) := by
    refine ⟨hB.preimage (by unfold f; fun_prop), ?_⟩
    apply isClosed_compl_iff.mp
    rw [hc]
    exact hB.preimage (by unfold g; fun_prop)
  have same : (0 : ℝ) ∈ f ⁻¹' B ↔ Real.pi ∈ f ⁻¹' B := by
    rcases isClopen_iff.mp hcl with he | he <;> simp [he]
  apply (xor_iff_not_iff _ _).mp (h 1 0 (by norm_num))
  simpa [f] using same
