import Mathlib

open Finset Polynomial Topology Filter Metric

theorem putnam_1968_b6 : ¬∃ K : ℕ → Set ℚ, (∀ n : ℕ, IsCompact (K n)) ∧ (∀ S : Set ℚ, IsCompact S → ∃ n : ℕ, S ⊆ K n) := by
  rintro ⟨K, hcompact, hcofinal⟩
  -- Complements of a cofinal family of compact sets form a cocompact basis.
  have hb : (cocompact ℚ).HasBasis (fun _ : ℕ => True) (fun n => (K n)ᶜ) := by
    apply hasBasis_cocompact.to_hasBasis'
    · intro S hS
      obtain ⟨n, hn⟩ := hcofinal S hS
      exact ⟨n, trivial, Set.compl_subset_compl.mpr hn⟩
    · intro n _
      exact (hcompact n).compl_mem_cocompact
  exact Rat.not_countably_generated_cocompact hb.isCountablyGenerated
