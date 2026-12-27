import Mathlib

open Metric Set EuclideanGeometry Filter Topology

theorem putnam_1970_b3 (S : Set (ℝ × ℝ))
(a b : ℝ)
(_hab : a < b)
(hS : ∀ s ∈ S, s.1 ∈ Ioo a b)
(hSclosed : IsClosed S)
: IsClosed {y | ∃ x : ℝ, ⟨x,y⟩ ∈ S} := by
  -- Change the first coordinate to a compact space before projecting.
  let T := (fun z : Icc a b × ℝ => ((z.1 : ℝ), z.2)) ⁻¹' S
  have hT : IsClosed T :=
    hSclosed.preimage ((continuous_subtype_val.comp continuous_fst).prodMk continuous_snd)
  have hproj : Prod.snd '' T = {y | ∃ x : ℝ, (x, y) ∈ S} := by
    ext y
    constructor
    · rintro ⟨⟨x, z⟩, hz, rfl⟩
      exact ⟨x, hz⟩
    · rintro ⟨x, hx⟩
      exact ⟨(⟨x, Ioo_subset_Icc_self (hS (x, y) hx)⟩, y), hx, rfl⟩
  rw [← hproj]
  exact isClosedMap_snd_of_compactSpace T hT
