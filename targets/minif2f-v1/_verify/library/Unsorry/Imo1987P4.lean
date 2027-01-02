import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1987_p4 (f : ℕ → ℕ) : ∃ n, f (f n) ≠ n + 1987 := by
  classical
  by_contra! h
  have inj : Function.Injective f := by
    intro a b he
    have he' := congrArg f he
    rw [h, h] at he'
    omega
  let s := (Finset.range 1987).filter (fun n => n ∉ Set.range f)
  have hs (n : ℕ) : n ∈ s ↔ n ∉ Set.range f := by
    simp only [s, Finset.mem_filter, Finset.mem_range]
    refine ⟨And.right, fun hn => ⟨?_, hn⟩⟩
    by_contra! hle
    exact hn ⟨f (n - 1987), by rw [h]; omega⟩
  have hi (n : ℕ) : f n < 1987 ↔ n ∈ s := by
    rw [hs]
    constructor
    · rintro hn ⟨a, rfl⟩
      rw [h] at hn
      omega
    · intro hn
      by_contra! hle
      exact hn ⟨f n - 1987, inj (by rw [h]; omega)⟩
  have hd : Disjoint s (s.image f) := by
    rw [Finset.disjoint_left]
    intro n hn hfn
    obtain ⟨a, _, rfl⟩ := Finset.mem_image.mp hfn
    exact (hs _).mp hn ⟨a, rfl⟩
  have hu : s ∪ s.image f = Finset.range 1987 := by
    ext n
    rw [Finset.mem_union, Finset.mem_range]
    constructor
    · rintro (hn | hn)
      · exact Finset.mem_range.mp (Finset.mem_filter.mp hn).1
      · obtain ⟨a, ha, rfl⟩ := Finset.mem_image.mp hn
        exact (hi a).mpr ha
    · intro hn
      by_cases hr : n ∈ Set.range f
      · obtain ⟨a, rfl⟩ := hr
        exact Or.inr (Finset.mem_image.mpr ⟨a, (hi a).mp hn, rfl⟩)
      · exact Or.inl ((hs n).mpr hr)
  have hc := congrArg Finset.card hu
  rw [Finset.card_union_of_disjoint hd, Finset.card_image_of_injective _ inj,
    Finset.card_range] at hc
  omega
