import Mathlib

def valid_n : Set ℕ := { n : ℕ |
  ∀ s : Finset (Fin 1000 × Fin 1000),
    s.card = n →
      ∃ a ∈ s, ∃ b ∈ s, ∃ c ∈ s,
        a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
        a.1 = b.1 ∧ a.2 = c.2}

theorem usamo_2000_p4 : IsLeast valid_n ((1999) : ℕ+ ).1 := by
  change IsLeast valid_n 1999
  constructor
  · intro s hs
    by_contra hcorner
    -- At most 999 points can be alone on their line in a given direction.
    -- Indeed, such points use different lines, and a point outside this
    -- collection must lie on a line that none of them uses.
    have bound (u : Finset (Fin 1000 × Fin 1000)) (f : Fin 1000 × Fin 1000 → Fin 1000)
        (hu : u ⊆ s) (unique : ∀ a ∈ u, ∀ b ∈ s, f a = f b → a = b) :
        u.card < 1000 := by
      have heq : (u.image f).card = u.card :=
        Finset.card_image_of_injOn fun a ha b hb => unique a ha b (hu hb)
      have hle := Finset.card_le_univ (u.image f)
      rw [Fintype.card_fin, heq] at hle
      obtain ⟨b, hb, hbu⟩ :=
        Finset.exists_mem_notMem_of_card_lt_card (show u.card < s.card by omega)
      have hmiss : f b ∉ u.image f := by
        intro h
        obtain ⟨a, ha, hab⟩ := Finset.mem_image.mp h
        exact hbu (unique a ha b hb hab ▸ ha)
      have hlt := Finset.card_lt_univ_of_notMem hmiss
      rwa [Fintype.card_fin, heq] at hlt
    -- Split off points alone in their row. Without a corner every
    -- remaining point must be alone in its column.
    let u := s.filter fun a => ∀ b ∈ s, a.1 = b.1 → a = b
    have hu : u ⊆ s := Finset.filter_subset _ _
    have hrow := bound u Prod.fst hu fun _ ha => (Finset.mem_filter.mp ha).2
    have hcol : (s \ u).card < 1000 := by
      apply bound (s \ u) Prod.snd Finset.sdiff_subset
      intro a ha c hc he
      obtain ⟨has, hau⟩ := Finset.mem_sdiff.mp ha
      by_contra hac
      apply hau
      refine Finset.mem_filter.mpr ⟨has, ?_⟩
      intro b hb hab
      by_contra hne
      have hbc : b ≠ c := fun h => hac (Prod.ext (hab.trans (congrArg Prod.fst h)) he)
      exact hcorner ⟨a, has, b, hb, c, hc, hne, hbc, hac, hab, he⟩
    have hsum := Finset.card_sdiff_add_card_eq_card hu
    omega
  · intro n hn
    by_contra hlt
    -- The two coordinate axes with their intersection removed have 1998
    -- points. Each point is alone in its row or alone in its column.
    let d := (Finset.univ : Finset (Fin 1000)).erase 0
    let x := d.image fun i => (i, (0 : Fin 1000))
    let y := d.image fun j => ((0 : Fin 1000), j)
    have hd : d.card = 999 := by
      unfold d
      rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_fin]
    have hx : x.card = d.card :=
      Finset.card_image_of_injOn fun _ _ _ _ h => congrArg Prod.fst h
    have hy : y.card = d.card :=
      Finset.card_image_of_injOn fun _ _ _ _ h => congrArg Prod.snd h
    have hdis : Disjoint x y := by
      refine Finset.disjoint_left.mpr ?_
      intro p hp hq
      obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hp
      obtain ⟨j, _, he⟩ := Finset.mem_image.mp hq
      exact (Finset.mem_erase.mp hi).1 (congrArg Prod.fst he.symm)
    have hcard : (x ∪ y).card = 1998 := by
      rw [Finset.card_union_of_disjoint hdis, hx, hy, hd]
    obtain ⟨t, ht, htn⟩ :=
      Finset.exists_subset_card_eq (show n ≤ (x ∪ y).card by omega)
    have axis (p : Fin 1000 × Fin 1000) (hp : p ∈ t) :
        p.1 ≠ 0 ∧ p.2 = 0 ∨ p.1 = 0 ∧ p.2 ≠ 0 := by
      rcases Finset.mem_union.mp (ht hp) with h | h
      · obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp h
        exact Or.inl ⟨(Finset.mem_erase.mp hi).1, rfl⟩
      · obtain ⟨j, hj, rfl⟩ := Finset.mem_image.mp h
        exact Or.inr ⟨rfl, (Finset.mem_erase.mp hj).1⟩
    obtain ⟨a, ha, b, hb, c, hc, hab, _, hac, hr, hcol⟩ := hn t htn
    rcases axis a ha with ⟨ha₁, ha₂⟩ | ⟨ha₁, ha₂⟩
    · rcases axis b hb with ⟨_, hb₂⟩ | ⟨hb₁, _⟩
      · exact hab (Prod.ext hr (ha₂.trans hb₂.symm))
      · exact ha₁ (hr.trans hb₁)
    · rcases axis c hc with ⟨_, hc₂⟩ | ⟨hc₁, _⟩
      · exact ha₂ (hcol.trans hc₂)
      · exact hac (Prod.ext (ha₁.trans hc₁.symm) hcol)
