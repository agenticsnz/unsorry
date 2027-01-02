import Mathlib

section

open Set

private abbrev P79 := Fin 2 → ℝ
private noncomputable def len79 (a b : P79) :=
  dist (WithLp.toLp 2 a) (WithLp.toLp 2 b)

private lemma min79 {α β : Type} [Fintype α] [Fintype β]
    (h : Fintype.card α = Fintype.card β) (c : α → β → ℝ) :
    ∃ f : α ≃ β, ∀ i j, i ≠ j → c i (f i) + c j (f j) ≤ c i (f j) + c j (f i) := by
  classical
  let cost (g : α ≃ β) := ∑ i, c i (g i)
  obtain ⟨f,_,hf⟩ := Finset.exists_min_image Finset.univ cost
    ⟨Fintype.equivOfCardEq h, Finset.mem_univ _⟩
  refine ⟨f, ?_⟩
  intro i j hij
  let g := (Equiv.swap i j).trans f
  let s := ((Finset.univ : Finset α).erase i).erase j
  have hs (e : α ≃ β) :
      c i (e i) + c j (e j) + (∑ k ∈ s, c k (e k)) = cost e := by
    unfold s cost
    rw [add_assoc, Finset.add_sum_erase _ (fun k => c k (e k))
      (Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ _⟩),
      Finset.add_sum_erase _ (fun k => c k (e k)) (Finset.mem_univ i)]
  have he : ∑ k ∈ s, c k (g k) = ∑ k ∈ s, c k (f k) := by
    apply Finset.sum_congr rfl
    intro k hk
    simp only [s, Finset.mem_erase] at hk
    rw [show g k = f k by simp [g, Equiv.swap_apply_of_ne_of_ne hk.2.1 hk.1]]
  have hw := hf g (Finset.mem_univ g)
  rw [← hs f, ← hs g, he, show g i = f j by simp [g], show g j = f i by simp [g]] at hw
  exact le_of_add_le_add_right hw

private lemma cross79 (a b c d p : P79) (h₁ : Wbtw ℝ a p b) (h₂ : Wbtw ℝ c p d)
    (h : len79 a b + len79 c d ≤ len79 a d + len79 c b) :
    Collinear ℝ ({c,a,d} : Set P79) ∨ Collinear ℝ ({a,b,d} : Set P79) := by
  by_cases hp : p = a
  · subst p
    exact Or.inl h₂.collinear
  right
  let e := (WithLp.linearEquiv 2 ℝ P79).symm.toLinearMap.toAffineMap
  have h₃ := (h₁.map e).dist_add_dist
  have h₄ := (h₂.map e).dist_add_dist
  have hw : dist (e a) (e b) + dist (e c) (e d) ≤ dist (e a) (e d) + dist (e c) (e b) := h
  have hnew : Wbtw ℝ (e a) (e p) (e d) := by
    rw [← dist_add_dist_eq_iff]
    linarith [dist_triangle (e a) (e p) (e d), dist_triangle (e c) (e p) (e b)]
  have h₅ : Wbtw ℝ a p d :=
    hnew.map (WithLp.linearEquiv 2 ℝ P79).toLinearMap.toAffineMap
  have hall := (h₁.collinear.collinear_insert_iff_of_ne (by simp) (by simp) hp).mpr h₅.symm.collinear
  exact hall.subset (by simp [Set.insert_subset_iff])

private lemma triple79 (s : Finset P79)
    (h : ∀ u : Finset P79, u ⊆ s → u.card = 3 → ¬Collinear ℝ (u : Set P79))
    {a b c : P79} (ha : a ∈ s) (hb : b ∈ s) (hc : c ∈ s)
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) : ¬Collinear ℝ ({a,b,c} : Set P79) := by
  have hsub : ({a,b,c} : Finset P79) ⊆ s := by
    intro p hp
    simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl <;> assumption
  simpa using h _ hsub (by simp [hab,hac,hbc])

end

open Set
abbrev putnam_1979_a4_solution : Prop := True

theorem putnam_1979_a4 (A : Finset (Fin 2 → ℝ) × Finset (Fin 2 → ℝ) → Prop)
    (hA : A = fun (R, B) => R.card = B.card ∧ R ∩ B = ∅ ∧
      ∀ u : Finset (Fin 2 → ℝ), u ⊆ R ∪ B → u.card = 3 → ¬Collinear ℝ (u : Set (Fin 2 → ℝ)))
    (w : (Fin 2 → ℝ) × (Fin 2 → ℝ) → ℝ → (Fin 2 → ℝ))
    (hw : w = fun (P, Q) => fun x : ℝ => fun i : Fin 2 => x * P i + (1 - x) * Q i) :
    putnam_1979_a4_solution ↔
      (∀ R B, A (R, B) →
        ∃ v : Finset ((Fin 2 → ℝ) × (Fin 2 → ℝ)),
          (∀ L ∈ v, ∀ M ∈ v, L ≠ M → ∀ x ∈ Icc 0 1, ∀ y ∈ Icc 0 1,
          Real.sqrt ((w (L.1, L.2) x 0 - w (M.1, M.2) y 0)^2 + (w (L.1, L.2) x 1 - w (M.1, M.2) y 1)^2) ≠ 0) ∧
        v.card = R.card ∧ ∀ L ∈ v, L.1 ∈ R ∧ L.2 ∈ B) := by
  classical
  refine iff_of_true trivial ?_
  intro R B h
  rw [hA] at h
  obtain ⟨hcard,hdis,hgen⟩ := h
  obtain ⟨f,hf⟩ := min79 (α := R) (β := B) (by simpa using hcard)
    (fun a b => len79 a b)
  let e (r : R) : P79 × P79 := (r, f r)
  have he : Function.Injective e := fun _ _ hh => Subtype.ext (congrArg Prod.fst hh)
  have hd (i : R) (j : B) : i.val ≠ j.val := by
    intro hh
    have hm : i.val ∈ R ∩ B := Finset.mem_inter.mpr ⟨i.property, hh.symm ▸ j.property⟩
    rw [hdis] at hm
    exact Finset.notMem_empty _ hm
  have hr (i : R) : i.val ∈ R ∪ B := Finset.mem_union_left _ i.property
  have hb (j : B) : j.val ∈ R ∪ B := Finset.mem_union_right _ j.property
  have hw' (a b : P79) (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) : Wbtw ℝ a (w (a,b) t) b := by
    rw [mem_segment_iff_wbtw.symm]
    exact ⟨t,1-t,ht.1,sub_nonneg.mpr ht.2,by ring,by rw [hw]; rfl⟩
  refine ⟨Finset.univ.image e, ?_, ?_, ?_⟩
  · intro L hL M hM hne x hx y hy hzero
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hL
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hM
    have hij : i ≠ j := fun h => hne (congrArg e h)
    have hd₁ : i.val ≠ j.val := fun h => hij (Subtype.ext h)
    have hd₂ : (f i).val ≠ (f j).val := fun h => hij (f.injective (Subtype.ext h))
    have hxy : w (e i) x = w (e j) y := by
      rw [Real.sqrt_eq_zero (by positivity)] at hzero
      ext k
      fin_cases k <;> simp only [Fin.zero_eta, Fin.reduceFinMk] <;>
        nlinarith [sq_nonneg (w (e i) x 0 - w (e j) y 0), sq_nonneg (w (e i) x 1 - w (e j) y 1)]
    have hi : Wbtw ℝ i.val (w (e i) x) (f i).val := hw' _ _ _ hx
    have hj : Wbtw ℝ j.val (w (e j) y) (f j).val := hw' _ _ _ hy
    rw [← hxy] at hj
    rcases cross79 _ _ _ _ _ hi hj (hf i j hij) with hc|hc
    · exact triple79 _ hgen (hr j) (hr i) (hb (f j)) hd₁.symm (hd j _) (hd i _) hc
    · exact triple79 _ hgen (hr i) (hb (f i)) (hb (f j)) (hd i _) (hd i _) hd₂ hc
  · rw [Finset.card_image_of_injective _ he, Finset.card_univ, Fintype.card_coe]
  · intro L hL
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hL
    exact ⟨i.property,(f i).property⟩
