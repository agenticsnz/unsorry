import Mathlib

def S := Finset.Icc 1 1000000

theorem imo_2003_p1 (A : Finset S) (hA: A.card = 101):
    ∃ x : Function.Embedding (Fin 100) S,
    ∀ i j, i ≠ j → Disjoint { a.1 + (x i).1 | a ∈ A } { a.1 + (x j).1 | a ∈ A } := by
  let D : Finset ℤ := (A ×ˢ A).image fun p => (p.2.1 : ℤ) - (p.1.1 : ℤ)
  have hD_sub : D ⊆ insert (0 : ℤ) (A.offDiag.image fun p => (p.2.1 : ℤ) - (p.1.1 : ℤ)) := by
    intro d hd
    rcases Finset.mem_image.mp hd with ⟨⟨a, b⟩, hab, rfl⟩
    rcases Finset.mem_product.mp hab with ⟨ha, hb⟩
    by_cases h : a = b
    · subst h
      simp
    · exact Finset.mem_insert_of_mem
        (Finset.mem_image.mpr ⟨(a, b), Finset.mem_offDiag.mpr ⟨ha, hb, h⟩, rfl⟩)
  have hD_card : D.card ≤ 10101 := by
    calc D.card
        ≤ (insert (0 : ℤ) (A.offDiag.image fun p => (p.2.1 : ℤ) - (p.1.1 : ℤ))).card :=
          Finset.card_le_card hD_sub
      _ ≤ (A.offDiag.image fun p => (p.2.1 : ℤ) - (p.1.1 : ℤ)).card + 1 :=
          Finset.card_insert_le _ _
      _ ≤ A.offDiag.card + 1 := Nat.add_le_add_right Finset.card_image_le 1
      _ = A.card * A.card - A.card + 1 := by rw [Finset.offDiag_card]
      _ = 10101 := by rw [hA]
  have h0D : (0 : ℤ) ∈ D := by
    have hne : A.Nonempty := Finset.card_pos.mp (by omega)
    rcases hne with ⟨a, ha⟩
    exact Finset.mem_image.mpr ⟨(a, a), Finset.mem_product.mpr ⟨ha, ha⟩, sub_self _⟩
  have hT_ex : ∀ k ≤ 100, ∃ T : Finset S, T.card = k ∧
      ∀ u ∈ T, ∀ v ∈ T, u ≠ v →
        Disjoint { a.1 + u.1 | a ∈ A } { a.1 + v.1 | a ∈ A } := by
    intro k
    induction k with
    | zero =>
      intro _
      exact ⟨∅, rfl, by simp⟩
    | succ k ih =>
      intro hk
      obtain ⟨T, hT_card, hT_disj⟩ := ih (by omega)
      let bad : Finset ℤ := (T ×ˢ D).image fun p => (p.1.1 : ℤ) + p.2
      have hbad_card : bad.card < ((Finset.univ : Finset S).image fun s => (s.1 : ℤ)).card := by
        have hinj : Function.Injective (fun s : S => (s.1 : ℤ)) := fun _ _ h =>
          Subtype.ext (Nat.cast_injective h)
        rw [Finset.card_image_of_injective _ hinj, Finset.card_univ, Fintype.card_coe, S,
          Nat.card_Icc]
        have h1 : bad.card ≤ (T ×ˢ D).card := Finset.card_image_le
        rw [Finset.card_product, hT_card] at h1
        have h2 : k * D.card ≤ 99 * 10101 := Nat.mul_le_mul (by omega) hD_card
        omega
      obtain ⟨z, hz_mem, hz_not_bad⟩ := Finset.exists_mem_notMem_of_card_lt_card hbad_card
      rcases Finset.mem_image.mp hz_mem with ⟨t, _, rfl⟩
      have ht_not_mem : t ∉ T := by
        intro htT
        apply hz_not_bad
        exact Finset.mem_image.mpr
          ⟨(t, 0), Finset.mem_product.mpr ⟨htT, h0D⟩, by simp⟩
      have ht_disj : ∀ y ∈ T, Disjoint { a.1 + t.1 | a ∈ A } { a.1 + y.1 | a ∈ A } := by
        intro y hy
        rw [Set.disjoint_left]
        rintro _ ⟨a, ha, rfl⟩ ⟨b, hb, hab⟩
        apply hz_not_bad
        refine Finset.mem_image.mpr ⟨(y, (b.1 : ℤ) - (a.1 : ℤ)), ?_, ?_⟩
        · exact Finset.mem_product.mpr
            ⟨hy, Finset.mem_image.mpr ⟨(a, b), Finset.mem_product.mpr ⟨ha, hb⟩, rfl⟩⟩
        · dsimp only
          omega
      refine ⟨insert t T, ?_, ?_⟩
      · rw [Finset.card_insert_of_notMem ht_not_mem, hT_card]
      · intro u hu v hv huv
        rcases Finset.mem_insert.mp hu with rfl | huT <;>
        rcases Finset.mem_insert.mp hv with rfl | hvT
        · exact absurd rfl huv
        · exact ht_disj v hvT
        · exact (ht_disj u huT).symm
        · exact hT_disj u huT v hvT huv
  obtain ⟨T, hT_card, hT_disj⟩ := hT_ex 100 (le_refl 100)
  let e : Fin 100 ≃ T := (Fintype.equivFinOfCardEq (by rw [Fintype.card_coe, hT_card])).symm
  let x : Function.Embedding (Fin 100) S :=
    ⟨fun i => (e i).1, fun _ _ hij => e.injective (Subtype.ext hij)⟩
  refine ⟨x, ?_⟩
  intro i j hij
  exact hT_disj (x i) (e i).2 (x j) (e j).2 (fun h => hij (x.injective h))
