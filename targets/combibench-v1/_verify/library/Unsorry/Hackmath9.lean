import Mathlib

theorem hackmath_9 (sols : Finset (Fin 6 → ℕ))
    (h_sols : ∀ f, f ∈ sols ↔ ((∀ i, f i > 0) ∧ (∑ i, f i = 10))) :
    sols.card = ((126) : ℕ ) := by
  let e : {f : Fin 6 → ℕ // f ∈ sols} ≃ {g : Fin 6 → ℕ // ∑ i, g i = 4} :=
    { toFun := fun f => ⟨fun i => f.val i - 1, by
        obtain ⟨hp,ht⟩ := (h_sols f.val).mp f.property
        have h : (∑ i, (f.val i - 1)) + ∑ _i : Fin 6, (1 : ℕ) = 10 := by
          rw [← Finset.sum_add_distrib, ← ht]
          exact Finset.sum_congr rfl (fun i _ => Nat.sub_add_cancel (hp i))
        simp at h
        omega⟩
      invFun := fun g => ⟨fun i => g.val i + 1, by
        apply (h_sols _).mpr
        exact ⟨fun _ => Nat.succ_pos _, by rw [Finset.sum_add_distrib, g.property]; simp⟩⟩
      left_inv := by
        intro f
        apply Subtype.ext
        funext i
        exact Nat.sub_add_cancel (((h_sols f.val).mp f.property).1 i)
      right_inv := by
        intro g
        apply Subtype.ext
        funext i
        exact Nat.add_sub_cancel (g.val i) 1 }
  have h := e.trans (Sym.equivNatSumOfFintype (Fin 6) 4).symm
  rw [← Fintype.card_coe, Fintype.card_congr h, Sym.card_sym_eq_choose, Fintype.card_fin]
  decide
