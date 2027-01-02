import Mathlib

open Filter Topology Real Nat

theorem putnam_1995_b1 (Pi : Finpartition (Finset.range 9) → (Finset.range 9) → ℕ)
  (Pi_def : ∀ partition k, Pi partition k = (Exists.choose (Finpartition.exists_mem partition k.2)).card) :
  ∀ Pt1 Pt2,
    ∃ x y : Finset.range 9,
      x ≠ y ∧
      Pi Pt1 x = Pi Pt1 y ∧
      Pi Pt2 x = Pi Pt2 y := by
  classical
  intro P Q
  by_contra! h
  have size (T : Finpartition (Finset.range 9)) (x : Finset.range 9) :
      Pi T x = (T.part x.val).card := by
    rw [Pi_def]
    exact congrArg Finset.card (T.part_eq_of_mem (T.exists_mem x.2).choose_spec.1
      (T.exists_mem x.2).choose_spec.2).symm
  let sizes := Q.parts.image Finset.card
  -- Four distinct positive sizes would already use at least ten elements.
  have small : sizes.card ≤ 3 := by
    by_contra! H
    obtain ⟨a,b,c,d,ha,hb,hc,hd,hab,hac,had,hbc,hbd,hcd⟩ :=
      Finset.three_lt_card_iff.mp H
    obtain ⟨A,hA,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨B,hB,rfl⟩ := Finset.mem_image.mp hb
    obtain ⟨C,hC,rfl⟩ := Finset.mem_image.mp hc
    obtain ⟨D,hD,rfl⟩ := Finset.mem_image.mp hd
    have hs : ({A,B,C,D} : Finset (Finset ℕ)) ⊆ Q.parts := by
      simp [Finset.insert_subset_iff, hA, hB, hC, hD]
    have ht := Finset.sum_le_sum_of_subset (f := Finset.card) hs
    rw [Q.sum_card_parts, Finset.card_range] at ht
    simp [ne_of_apply_ne Finset.card hab, ne_of_apply_ne Finset.card hac,
      ne_of_apply_ne Finset.card had, ne_of_apply_ne Finset.card hbc,
      ne_of_apply_ne Finset.card hbd, ne_of_apply_ne Finset.card hcd] at ht
    have a0 := (Q.nonempty_of_mem_parts hA).card_pos
    have b0 := (Q.nonempty_of_mem_parts hB).card_pos
    have c0 := (Q.nonempty_of_mem_parts hC).card_pos
    have d0 := (Q.nonempty_of_mem_parts hD).card_pos
    omega
  let blocks (n : ℕ) := P.parts.filter fun t => t.card = n
  let group (n : ℕ) := (blocks n).biUnion id
  have count (n : ℕ) : (group n).card = (blocks n).card * n := by
    have dis : (blocks n : Set (Finset ℕ)).PairwiseDisjoint id :=
      P.disjoint.subset (by exact Finset.filter_subset _ _)
    unfold group
    rw [Finset.card_biUnion dis]
    calc
      _ = ∑ _t ∈ blocks n, n := Finset.sum_congr rfl fun _ ht =>
        (Finset.mem_filter.mp ht).2
      _ = _ := by simp
  -- Within each size class for P all the Q sizes must be distinct.
  have cap (n : ℕ) : (blocks n).card * n ≤ 3 := by
    rw [← count]
    have key (x : ℕ) (hx : x ∈ group n) :
        x ∈ Finset.range 9 ∧ (P.part x).card = n := by
      obtain ⟨t,ht,hxt⟩ := Finset.mem_biUnion.mp hx
      obtain ⟨ht',hs⟩ := Finset.mem_filter.mp ht
      exact ⟨P.subset ht' hxt, by rw [P.part_eq_of_mem ht' hxt, hs]⟩
    refine le_trans (Finset.card_le_card_of_injOn (fun x => (Q.part x).card) ?_ ?_) small
    · intro x hx
      exact Finset.mem_image_of_mem _ (Q.part_mem.mpr (key x hx).1)
    · intro x hx y hy he
      obtain ⟨hx',hx''⟩ := key x hx
      obtain ⟨hy',hy''⟩ := key y hy
      by_contra hne
      apply h ⟨x,hx'⟩ ⟨y,hy'⟩ (fun e => hne (congrArg Subtype.val e))
      · rw [size, size]
        exact hx''.trans hy''.symm
      · rw [size, size]
        exact he
  have maps (t : Finset ℕ) (ht : t ∈ P.parts) : t.card ∈ ({1,2,3} : Finset ℕ) := by
    have hx : t ∈ blocks t.card := Finset.mem_filter.mpr ⟨ht, rfl⟩
    have h1 := (P.nonempty_of_mem_parts ht).card_pos
    have h2 := Finset.card_pos.mpr (show (blocks t.card).Nonempty from ⟨t,hx⟩)
    have h3 := (Nat.le_mul_of_pos_left t.card h2).trans (cap t.card)
    simp
    omega
  have eq := Finset.sum_fiberwise_of_maps_to' maps (fun n => n)
  change (∑ n ∈ ({1,2,3} : Finset ℕ), ∑ _t ∈ blocks n, n) =
    ∑ t ∈ P.parts, t.card at eq
  rw [P.sum_card_parts, Finset.card_range] at eq
  simp at eq
  have h1 := cap 1
  have h2 := cap 2
  have h3 := cap 3
  omega
