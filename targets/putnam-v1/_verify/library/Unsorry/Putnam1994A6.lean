import Mathlib

open Classical Filter Topology

theorem putnam_1994_a6 (f : Fin 10 → Equiv.Perm ℤ)
(mijcomp : ℕ → (ℕ → Fin 10) → ℕ → (ℤ → ℤ))
(F : Finset (ℤ → ℤ))
(hf: ∀ n : ℤ, ∃ m : ℕ, ∃ i : ℕ → Fin 10, m ≥ 1 ∧ (mijcomp m i 0) 0 = n)
(hmijcomp : ∀ m ≥ 1, ∀ (i : ℕ → Fin 10) (j : Fin m), mijcomp m i j = if (j = m - 1) then (f (i j) : ℤ → ℤ) else (f (i j) ∘ mijcomp m i (j + 1)))
(hF : F = {g : ℤ → ℤ | ∃ e : Fin 10 → Fin 2, g = (f 0)^[e 0] ∘ (f 1)^[e 1] ∘ (f 2)^[e 2] ∘ (f 3)^[e 3] ∘ (f 4)^[e 4] ∘ (f 5)^[e 5] ∘ (f 6)^[e 6] ∘ (f 7)^[e 7] ∘ (f 8)^[e 8] ∘ (f 9)^[e 9]})
: ∀ A : Finset ℤ, A.Nonempty → {g ∈ F | g '' A = A}.card ≤ 512 := by
  intro A hA
  let X : Set ℤ := A
  have moving : ∃ j, f j '' X ≠ X := by
    by_contra! fixed
    have mem (j) (x : ℤ) : f j x ∈ X ↔ x ∈ X := by
      calc
        _ ↔ f j x ∈ f j '' X := by rw [fixed j]
        _ ↔ _ := (f j).injective.mem_set_image
    have word (m) (hm : m ≥ 1) (i : ℕ → Fin 10) (j : ℕ) (hj : j < m) :
        mijcomp m i j 0 ∈ X ↔ 0 ∈ X := by
      induction h : m-j using Nat.strong_induction_on generalizing j with
      | h d ih =>
        have e := hmijcomp m hm i ⟨j,hj⟩
        simp only at e
        rw [e]
        split
        · exact mem _ _
        · rw [Function.comp_apply, mem]
          exact ih (m-(j+1)) (by omega) (j+1) (by omega) rfl
    have orbit (z : ℤ) : z ∈ X ↔ 0 ∈ X := by
      obtain ⟨m,i,hm,e⟩ := hf z
      rw [← e]
      exact word m hm i 0 hm
    obtain ⟨y,hy⟩ := hA
    have full : X = Set.univ := Set.eq_univ_of_forall fun z => (orbit z).mpr ((orbit y).mp hy)
    exact Set.infinite_univ (α := ℤ) (full ▸ (show X.Finite from A.finite_toSet))
  let flip (j : Fin 10) (e : Fin 10 → Fin 2) := Function.update e j (1-e j)
  have inv (j) : Function.Involutive (flip j) := by
    intro e
    funext k
    by_cases h : k = j
    · subst k; simp [flip]
    · simp [flip, h]
  let W (l : List (Fin 10)) (e : Fin 10 → Fin 2) :=
    l.foldr (fun j g => (f j)^[e j] ∘ g) (id : ℤ → ℤ)
  have cons (j l e) : W (j::l) e '' X = (f j)^[e j] '' (W l e '' X) := by
    simp only [W, List.foldr_cons, Set.image_comp]
  -- The last generator that moves X makes flipping its bit change the image.
  -- Each common prefix is injective, so distinct images stay distinct.
  have toggle (l : List (Fin 10)) (hd : l.Nodup) :
      ((∀ j ∈ l, f j '' X = X) ∧ ∀ e, W l e '' X = X) ∨
      ∃ j ∈ l, ∀ e, W l (flip j e) '' X ≠ W l e '' X := by
    induction l with
    | nil => exact Or.inl ⟨by simp, by simp [W]⟩
    | cons j l ih =>
      obtain ⟨notin,nd⟩ := List.nodup_cons.mp hd
      rcases ih nd with ⟨h,he⟩ | ⟨k,hk,g⟩
      · by_cases fj : f j '' X = X
        · left
          refine ⟨by simpa [fj] using h, fun e => ?_⟩
          rw [cons,he]
          have cases : e j = 0 ∨ e j = 1 := by omega
          rcases cases with t|t <;> simp [t,fj]
        · right
          refine ⟨j,List.mem_cons_self,fun e => ?_⟩
          rw [cons,cons,he,he]
          have cases : e j = 0 ∨ e j = 1 := by omega
          rcases cases with t|t
          · simpa [flip,t] using fj
          · simpa [flip,t] using Ne.symm fj
      · right
        refine ⟨k,List.mem_cons_of_mem _ hk,fun e => ?_⟩
        have ne : j ≠ k := fun eq => notin (eq ▸ hk)
        rw [cons,cons,show flip k e j = e j from Function.update_of_ne ne _ _]
        exact ((f j).injective.iterate _).image_injective.ne (g e)
  let l : List (Fin 10) := [0,1,2,3,4,5,6,7,8,9]
  have any (i : Fin 10) : i ∈ l := by fin_cases i <;> decide
  obtain ⟨j,_,changeImage⟩ := (toggle l (by decide)).resolve_left (by
    obtain ⟨i,hi⟩ := moving
    exact fun h => hi (h.1 i (any i)))
  let E := Finset.univ.filter (fun e => W l e '' X = X)
  have disj : Disjoint E (E.image (flip j)) := by
    apply Finset.disjoint_left.mpr
    intro e he hm
    obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp hm
    exact changeImage t (((Finset.mem_filter.mp he).2).trans (Finset.mem_filter.mp ht).2.symm)
  have cap : E.card ≤ 512 := by
    have h := Finset.card_le_univ (E ∪ E.image (flip j))
    rw [Finset.card_union_of_disjoint disj, Finset.card_image_of_injective _ (inv j).injective,
      Fintype.card_fun, Fintype.card_fin, Fintype.card_fin] at h
    omega
  refine le_trans (Finset.card_le_card ?_) (Finset.card_image_le.trans cap : (E.image (W l)).card ≤ _)
  intro g hg
  obtain ⟨hg,hg'⟩ := Finset.mem_filter.mp hg
  have h : g ∈ (↑F : Set (ℤ → ℤ)) := hg
  rw [hF] at h
  obtain ⟨e,rfl⟩ := h
  exact Finset.mem_image.mpr ⟨e,Finset.mem_filter.mpr ⟨Finset.mem_univ _,hg'⟩,rfl⟩
