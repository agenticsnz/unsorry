import Mathlib

open Set
abbrev putnam_1985_a1_solution : ℕ × ℕ × ℕ × ℕ := (10, 10, 0, 0)

theorem putnam_1985_a1 :
  let (a, b, c, d) := putnam_1985_a1_solution;
  {(A1, A2, A3) : Set ℤ × Set ℤ × Set ℤ | A1 ∪ A2 ∪ A3 = Icc 1 10 ∧ A1 ∩ A2 ∩ A3 = ∅}.ncard = 2 ^ a * 3 ^ b * 5 ^ c * 7 ^ d := by
  -- Each integer in the interval has a nonempty, non-full membership pattern.
  let C := {v : Bool × Bool × Bool //
    ((v.1 = true ∨ v.2.1 = true) ∨ v.2.2 = true) ∧
      ¬((v.1 = true ∧ v.2.1 = true) ∧ v.2.2 = true)}
  have hc : Fintype.card C = 6 := by decide
  let D := Set.Icc (1 : ℤ) 10
  have hd : Fintype.card D = 10 := by decide
  let S := {(A, B, E) : Set ℤ × Set ℤ × Set ℤ |
    A ∪ B ∪ E = D ∧ A ∩ B ∩ E = ∅}
  classical
  let code : S → D → C := fun t i =>
    ⟨(decide (i.val ∈ t.val.1), decide (i.val ∈ t.val.2.1), decide (i.val ∈ t.val.2.2)), by
      simp only [decide_eq_true_eq]
      have hu := t.property.1
      have hi := t.property.2
      constructor
      · exact (show i.val ∈ t.val.1 ∪ t.val.2.1 ∪ t.val.2.2 from hu.symm ▸ i.property)
      · intro h
        have he : i.val ∈ t.val.1 ∩ t.val.2.1 ∩ t.val.2.2 := h
        rw [hi] at he
        exact he⟩
  let pick (f : D → C) (p : C → Bool) : Set ℤ :=
    {i | ∃ hi : i ∈ D, p (f ⟨i, hi⟩) = true}
  let decode : (D → C) → S := fun f =>
    ⟨(pick f (fun c => c.val.1), pick f (fun c => c.val.2.1), pick f (fun c => c.val.2.2)), by
      constructor
      · ext i
        by_cases hi : i ∈ D
        · simpa [pick, hi] using (f ⟨i, hi⟩).property.1
        · simp [pick, hi]
      · ext i
        by_cases hi : i ∈ D
        · simpa [pick, hi] using (f ⟨i, hi⟩).property.2
        · simp [pick, hi]⟩
  have left : Function.LeftInverse decode code := by
    rintro ⟨⟨A, B, E⟩, hu, hi⟩
    apply Subtype.ext
    refine Prod.ext ?_ (Prod.ext ?_ ?_) <;> ext i <;> simp [decode, code, pick, ← hu] <;> tauto
  have right : Function.RightInverse decode code := by
    intro f
    funext i
    apply Subtype.ext
    simp [decode, code, pick, i.property]
  let e : S ≃ (D → C) := ⟨code, decode, left, right⟩
  change S.ncard = 2 ^ 10 * 3 ^ 10 * 5 ^ 0 * 7 ^ 0
  rw [← Nat.card_coe_set_eq, Nat.card_congr e, Nat.card_eq_fintype_card, Fintype.card_fun,
    hd, hc]
  decide
