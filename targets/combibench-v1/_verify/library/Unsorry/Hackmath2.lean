import Mathlib

private lemma count_ofFn_eq_card_filter_hm2 {n : ℕ} {α : Type*} [DecidableEq α]
    (f : Fin n → α) (a : α) :
    (List.ofFn f).count a = (Finset.univ.filter fun i : Fin n => f i = a).card := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.ofFn_succ, List.count_cons, ih (fun i => f i.succ)]
    have hsum : (Finset.univ.filter fun i : Fin (n + 1) => f i = a).card =
        (if f 0 = a then 1 else 0) + (Finset.univ.filter fun i : Fin n => f i.succ = a).card := by
      simp only [Finset.card_filter, Fin.sum_univ_succ]
    rw [hsum]
    by_cases h0 : f 0 = a <;> simp [h0, add_comm]

private def wordOfEmb (e : Fin 3 ↪ Fin 8) : Fin 8 → Fin 4 :=
  fun i => if i = e 0 then 0 else if i = e 1 then 1 else if i = e 2 then 2 else 3

private lemma wordOfEmb_filter (e : Fin 3 ↪ Fin 8) (j : Fin 3) :
    (Finset.univ.filter fun i : Fin 8 => wordOfEmb e i = j.castSucc) = {e j} := by
  ext i
  simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton, wordOfEmb]
  fin_cases j
  · constructor
    · intro h
      by_cases h0 : i = e 0
      · exact h0
      · by_cases h1 : i = e 1
        · simp [h1] at h
        · by_cases h2 : i = e 2 <;> simp [h0, h1, h2] at h
    · intro h; simp [h]
  · have h10 : e 1 ≠ e 0 := fun h => absurd (e.injective h) (by decide)
    constructor
    · intro h
      by_cases h0 : i = e 0
      · simp [h0] at h
      · by_cases h1 : i = e 1
        · exact h1
        · by_cases h2 : i = e 2 <;> simp [h0, h1, h2] at h
    · intro h; simp [h, h10]
  · have h20 : e 2 ≠ e 0 := fun h => absurd (e.injective h) (by decide)
    have h21 : e 2 ≠ e 1 := fun h => absurd (e.injective h) (by decide)
    constructor
    · intro h
      by_cases h0 : i = e 0
      · simp [h0] at h
      · by_cases h1 : i = e 1
        · simp [h1] at h
        · by_cases h2 : i = e 2
          · exact h2
          · simp [h0, h1, h2] at h
    · intro h; simp [h, h20, h21]

theorem hackmath_2 (sols : Finset (Fin 8 → Fin 4))
    (h_sols : ∀ f, f ∈ sols ↔
      ((List.ofFn f).count 0 = 1) ∧ ((List.ofFn f).count 1 = 1) ∧ ((List.ofFn f).count 2 = 1)) :
    sols.card = ((336) : ℕ) := by
  have hbij : (Finset.univ : Finset (Fin 3 ↪ Fin 8)).card = sols.card := by
    refine Finset.card_bij (fun e _ => wordOfEmb e) ?_ ?_ ?_
    · intro e _
      dsimp only
      refine (h_sols _).mpr ⟨?_, ?_, ?_⟩
      · rw [count_ofFn_eq_card_filter_hm2, show (0 : Fin 4) = (0 : Fin 3).castSucc from rfl,
          wordOfEmb_filter, Finset.card_singleton]
      · rw [count_ofFn_eq_card_filter_hm2, show (1 : Fin 4) = (1 : Fin 3).castSucc from rfl,
          wordOfEmb_filter, Finset.card_singleton]
      · rw [count_ofFn_eq_card_filter_hm2, show (2 : Fin 4) = (2 : Fin 3).castSucc from rfl,
          wordOfEmb_filter, Finset.card_singleton]
    · intro e₁ _ e₂ _ heq
      dsimp only at heq
      apply Function.Embedding.ext
      intro j
      have hf : ({e₁ j} : Finset (Fin 8)) = {e₂ j} := by
        rw [← wordOfEmb_filter e₁ j, ← wordOfEmb_filter e₂ j, heq]
      exact Finset.singleton_injective hf
    · intro f hf
      rcases (h_sols f).mp hf with ⟨h0, h1, h2⟩
      rw [count_ofFn_eq_card_filter_hm2, Finset.card_eq_one] at h0 h1 h2
      rcases h0 with ⟨i0, hi0⟩
      rcases h1 with ⟨i1, hi1⟩
      rcases h2 with ⟨i2, hi2⟩
      have hf0 : ∀ i, f i = 0 ↔ i = i0 := fun i => by
        simpa using congr_arg (fun s : Finset (Fin 8) => i ∈ s) hi0
      have hf1 : ∀ i, f i = 1 ↔ i = i1 := fun i => by
        simpa using congr_arg (fun s : Finset (Fin 8) => i ∈ s) hi1
      have hf2 : ∀ i, f i = 2 ↔ i = i2 := fun i => by
        simpa using congr_arg (fun s : Finset (Fin 8) => i ∈ s) hi2
      let g : Fin 3 → Fin 8 := fun j => match j with | 0 => i0 | 1 => i1 | 2 => i2
      have hginj : Function.Injective g := by
        intro a b hab
        fin_cases a <;> fin_cases b
        · rfl
        · have : (0 : Fin 4) = 1 := by
            rw [← (hf0 i0).mpr rfl, show i0 = i1 from hab, (hf1 i1).mpr rfl]
          exact absurd this (by decide)
        · have : (0 : Fin 4) = 2 := by
            rw [← (hf0 i0).mpr rfl, show i0 = i2 from hab, (hf2 i2).mpr rfl]
          exact absurd this (by decide)
        · have : (1 : Fin 4) = 0 := by
            rw [← (hf1 i1).mpr rfl, show i1 = i0 from hab, (hf0 i0).mpr rfl]
          exact absurd this (by decide)
        · rfl
        · have : (1 : Fin 4) = 2 := by
            rw [← (hf1 i1).mpr rfl, show i1 = i2 from hab, (hf2 i2).mpr rfl]
          exact absurd this (by decide)
        · have : (2 : Fin 4) = 0 := by
            rw [← (hf2 i2).mpr rfl, show i2 = i0 from hab, (hf0 i0).mpr rfl]
          exact absurd this (by decide)
        · have : (2 : Fin 4) = 1 := by
            rw [← (hf2 i2).mpr rfl, show i2 = i1 from hab, (hf1 i1).mpr rfl]
          exact absurd this (by decide)
        · rfl
      refine ⟨⟨g, hginj⟩, Finset.mem_univ _, ?_⟩
      dsimp only
      funext i
      simp only [wordOfEmb, Function.Embedding.coeFn_mk, g]
      by_cases c0 : f i = 0
      · rw [if_pos ((hf0 i).mp c0), c0]
      · rw [if_neg (fun h => c0 ((hf0 i).mpr h))]
        by_cases c1 : f i = 1
        · rw [if_pos ((hf1 i).mp c1), c1]
        · rw [if_neg (fun h => c1 ((hf1 i).mpr h))]
          by_cases c2 : f i = 2
          · rw [if_pos ((hf2 i).mp c2), c2]
          · rw [if_neg (fun h => c2 ((hf2 i).mpr h))]
            have hv0 : (f i).val ≠ 0 := fun h => c0 (Fin.ext h)
            have hv1 : (f i).val ≠ 1 := fun h => c1 (Fin.ext h)
            have hv2 : (f i).val ≠ 2 := fun h => c2 (Fin.ext h)
            exact Fin.ext (by omega)
  rw [← hbij, Finset.card_univ, Fintype.card_embedding_eq, Fintype.card_fin, Fintype.card_fin]
  decide
