import Mathlib

open Finset

/-!
Goal `brualdi-ch6-9` (Brualdi, Chapter 6, Exercise 9):
The number of integer tuples `(x₀, x₁, x₂, x₃)` with `x₀ + x₁ + x₂ + x₃ = 20`,
`1 ≤ x₀ ≤ 6`, `0 ≤ x₁ ≤ 7`, `4 ≤ x₂ ≤ 8`, `2 ≤ x₃ ≤ 6` is `96`.
Since `x₃ = 20 - (x₀ + x₁ + x₂)` is uniquely determined by `(x₀, x₁, x₂)`, we biject
the solution set with the finite set of triples `(a, b, c) ∈ [1,6] × [0,7] × [4,8]`
satisfying `14 ≤ a + b + c ≤ 18` and evaluate its cardinality by `decide`.
-/

theorem brualdi_ch6_9 :
    {x : Fin 4 → ℕ | ∑ i, x i = 20 ∧ x 0 ∈ Icc 1 6 ∧ x 1 ∈ Icc 0 7 ∧
      x 2 ∈ Icc 4 8 ∧ x 3 ∈ Icc 2 6}.ncard = ((96) : ℕ) := by
  let T : Finset (ℕ × ℕ × ℕ) :=
    ((Icc 1 6 ×ˢ Icc 0 7) ×ˢ Icc 4 8).image (fun p => (p.1.1, p.1.2, p.2))
      |>.filter (fun p => 14 ≤ p.1 + p.2.1 + p.2.2 ∧ p.1 + p.2.1 + p.2.2 ≤ 18)
  let mk : ℕ × ℕ × ℕ → (Fin 4 → ℕ) := fun p => ![p.1, p.2.1, p.2.2, 20 - (p.1 + p.2.1 + p.2.2)]
  have hinj : Function.Injective mk := by
    rintro ⟨a₁, b₁, c₁⟩ ⟨a₂, b₂, c₂⟩ h
    have h0 := congrFun h 0
    have h1 := congrFun h 1
    have h2 := congrFun h 2
    simp only [mk, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h0 h1 h2
    exact Prod.ext h0 (Prod.ext h1 h2)
  have hset :
      {x : Fin 4 → ℕ | ∑ i, x i = 20 ∧ x 0 ∈ Icc 1 6 ∧ x 1 ∈ Icc 0 7 ∧
        x 2 ∈ Icc 4 8 ∧ x 3 ∈ Icc 2 6} = (T.image mk : Set (Fin 4 → ℕ)) := by
    ext x
    simp only [Set.mem_setOf_eq, Finset.mem_coe, Finset.mem_image, T, mem_filter, mem_product,
      mem_Icc, Fin.sum_univ_four]
    constructor
    · rintro ⟨hsum, h0, h1, h2, h3⟩
      refine ⟨(x 0, x 1, x 2), ⟨⟨((x 0, x 1), x 2), ⟨⟨h0, h1⟩, h2⟩, rfl⟩,
        by dsimp only; omega, by dsimp only; omega⟩, ?_⟩
      funext i
      fin_cases i <;> simp [mk]
      omega
    · rintro ⟨⟨a, b, c⟩, ⟨⟨⟨⟨a', b'⟩, c'⟩, ⟨⟨h0, h1⟩, h2⟩, heq⟩, hlo, hhi⟩, rfl⟩
      dsimp only at h0 h1 h2 heq hlo hhi
      simp only [Prod.mk.injEq] at heq
      obtain ⟨rfl, rfl, rfl⟩ := heq
      simp only [mk, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      omega
  rw [hset, Set.ncard_coe_finset, Finset.card_image_of_injective T hinj]
  have hcount :
      T.card = ∑ a ∈ Icc 1 6, ∑ b ∈ Icc 0 7, ∑ c ∈ Icc 4 8,
        if 14 ≤ a + b + c ∧ a + b + c ≤ 18 then 1 else 0 := by
    dsimp [T]
    rw [card_filter, sum_image (by rintro ⟨⟨a₁, b₁⟩, c₁⟩ _ ⟨⟨a₂, b₂⟩, c₂⟩ _ h; simp_all)]
    rw [sum_product, sum_product]
  rw [hcount]
  decide
