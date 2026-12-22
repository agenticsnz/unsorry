import Mathlib

structure SteinerTripleSystemOfIndOne (t k n : ℕ) where
  carrier : Fin n
  blocks : Finset (Finset (Fin n))
  card_blocks : ∀ b ∈ blocks, b.card = k
  block_inner : ∀ s : (Finset (Fin n)), s.card = t → ∃! b ∈ blocks, s ⊆ b
structure SteinerTripleSystem (t k n I : ℕ) where
  carrier : Fin n
  blocks : Finset (Finset (Fin n))
  card_blocks : ∀ b ∈ blocks, b.card = k
  block_inner : ∀ s : (Finset (Fin n)), s.card = t → ∃ f : Fin I ↪ blocks, ∀ i, s ⊆ f i

open Finset

-- Complete a pair by its third point, using x * x = x on the diagonal.
private theorem third_point {v : ℕ} (T : SteinerTripleSystemOfIndOne 2 3 v) :
    ∃ m : Fin v → Fin v → Fin v, (∀ x, m x x = x) ∧
      (∀ x y, m x y = m y x) ∧ (∀ x y, m x (m x y) = y) := by
  have complete (x y : Fin v) : ∃ z : Fin v, (x = y → z = x) ∧
      (x ≠ y → z ≠ x ∧ z ≠ y ∧ {x, y, z} ∈ T.blocks) := by
    by_cases h : x = y
    · exact ⟨x, fun _ => rfl, fun hn => (hn h).elim⟩
    obtain ⟨b, ⟨hb, hsub⟩, _⟩ := T.block_inner {x, y} (card_pair h)
    obtain ⟨z, hz, hn⟩ := exists_mem_notMem_of_card_lt_card
      (show ({x, y} : Finset (Fin v)).card < b.card by
        rw [card_pair h, T.card_blocks b hb]; decide)
    simp only [mem_insert, mem_singleton, not_or] at hn
    have he : ({x, y, z} : Finset (Fin v)) = b := by
      apply eq_of_subset_of_card_le
      · simp only [insert_subset_iff, singleton_subset_iff] at hsub ⊢
        exact ⟨hsub.1, hsub.2, hz⟩
      · rw [T.card_blocks b hb, card_eq_three.mpr ⟨x, y, z, h, Ne.symm hn.1, Ne.symm hn.2, rfl⟩]
    exact ⟨z, fun heq => (h heq).elim, fun _ => ⟨hn.1, hn.2, he.symm ▸ hb⟩⟩
  choose m hm using complete
  have forced (x y z : Fin v) (hxy : x ≠ y) (hb : {x, y, z} ∈ T.blocks) : m x y = z := by
    obtain ⟨hx, hy, hmem⟩ := (hm x y).2 hxy
    have he := (T.block_inner {x, y} (card_pair hxy)).unique
      (y₁ := {x, y, m x y}) (y₂ := {x, y, z}) ⟨hmem, by simp⟩ ⟨hb, by simp⟩
    have hz : m x y ∈ ({x, y, z} : Finset (Fin v)) := he ▸ (by simp)
    simpa [hx, hy] using hz
  refine ⟨m, fun x => (hm x x).1 rfl, ?_, ?_⟩
  · intro x y
    by_cases h : x = y
    · rw [h]
    apply forced x y _ h
    rw [insert_comm]
    exact ((hm y x).2 (Ne.symm h)).2.2
  · intro x y
    by_cases h : x = y
    · subst y
      simp only [(hm x x).1 rfl]
    obtain ⟨hx, _, hb⟩ := (hm x y).2 h
    apply forced x (m x y) _ hx.symm
    rw [show ({x, m x y, y} : Finset _) = {x, y, m x y} by ext; simp [or_comm]]
    exact hb

-- Use the operation coordinatewise. The closed triples have index exactly one.
private theorem power_system {v : ℕ} (T : SteinerTripleSystemOfIndOne 2 3 v) (t : ℕ) :
    Nonempty (SteinerTripleSystemOfIndOne 2 3 (v ^ t)) := by
  classical
  obtain ⟨m, hi, hc, hl⟩ := third_point T
  let e : Fin (v ^ t) ≃ (Fin t → Fin v) :=
    Fintype.equivOfCardEq (by simp)
  let op (x y : Fin (v ^ t)) := e.symm (fun i => m (e x i) (e y i))
  have idem (x) : op x x = x := by
    apply e.injective
    ext i
    simp [op, hi]
  have comm (x y) : op x y = op y x := by
    apply e.injective
    ext i
    simp [op, hc]
  have cancel (x y) : op x (op x y) = y := by
    apply e.injective
    ext i
    simp [op, hl]
  let blocks := univ.filter (fun b : Finset (Fin (v ^ t)) =>
    b.card = 3 ∧ ∀ x ∈ b, ∀ y ∈ b, op x y ∈ b)
  refine ⟨⟨e.symm (fun _ => T.carrier), blocks, fun _ hb => (mem_filter.mp hb).2.1, ?_⟩⟩
  intro s hs
  obtain ⟨x, y, hxy, rfl⟩ := card_eq_two.mp hs
  have hx : x ≠ op x y := by
    intro h
    exact hxy ((idem x).symm.trans ((congrArg (op x) h).trans (cancel x y)))
  have hy : y ≠ op x y := by
    intro h
    rw [comm x y] at h
    exact hxy.symm ((idem y).symm.trans ((congrArg (op y) h).trans (cancel y x)))
  have hcard : ({x, y, op x y} : Finset _).card = 3 :=
    card_eq_three.mpr ⟨x, y, op x y, hxy, hx, hy, rfl⟩
  refine ⟨{x, y, op x y}, ⟨mem_filter.mpr ⟨mem_univ _, hcard, ?_⟩, by simp⟩, ?_⟩
  · have h1 : op y (op x y) = x := by rw [comm x y, cancel]
    have h2 : op (op x y) x = y := by rw [comm, cancel]
    have h3 : op (op x y) y = x := by rw [comm, h1]
    simp only [mem_insert, mem_singleton]
    rintro a (ha | ha | ha) b (hb | hb | hb) <;> subst a <;> subst b <;>
      simp [idem, cancel, h1, h2, h3, comm y x]
  · rintro b ⟨hb, hsub⟩
    obtain ⟨hb3, closed⟩ := (mem_filter.mp hb).2
    have hxb := hsub (mem_insert_self x {y})
    have hyb : y ∈ b := hsub (by simp)
    exact (eq_of_subset_of_card_le (by
      simp only [insert_subset_iff, singleton_subset_iff]
      exact ⟨hxb, hyb, closed x hxb y hyb⟩) (by rw [hb3, hcard])).symm

theorem brualdi_ch10_34 (t v : ℕ) (_ht : t > 0) : Nonempty (SteinerTripleSystemOfIndOne 2 3 v) →
    ∃ I, Nonempty (SteinerTripleSystem 2 3 (v ^ t) I) := by
  rintro ⟨T⟩
  obtain ⟨P⟩ := power_system T t
  refine ⟨1, ⟨⟨P.carrier, P.blocks, P.card_blocks, ?_⟩⟩⟩
  intro s hs
  obtain ⟨b, ⟨hb, hsub⟩, _⟩ := P.block_inner s hs
  exact ⟨⟨fun _ => ⟨b, hb⟩, fun _ _ _ => Subsingleton.elim _ _⟩, fun _ => hsub⟩
