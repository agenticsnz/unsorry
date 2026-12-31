import Mathlib

open Equiv Finset

private lemma color_class_pairing {M : ℕ} :
    ∀ (k : ℕ) (C : Fin k → Finset (Fin M)),
      (∀ c₁ c₂, c₁ ≠ c₂ → Disjoint (C c₁) (C c₂)) →
      (∀ c, k + 1 ≤ (C c).card) →
      ∃ (a b : Fin k → Fin M) (col : Fin k ↪ Fin k),
        (∀ t, a t < b t) ∧
        (∀ t : Fin k, ∀ ht : t.val + 1 < k, b t < a ⟨t.val + 1, ht⟩) ∧
        (∀ t, a t ∈ C (col t) ∧ b t ∈ C (col t))
  | 0, _, _, _ =>
      ⟨Fin.elim0, Fin.elim0, Function.Embedding.refl _,
        fun t => t.elim0, fun t => t.elim0, fun t => t.elim0⟩
  | k + 1, C, hdisj, hcard => by
      have hne1 : ∀ c : Fin (k + 1), (C c).Nonempty := fun c =>
        Finset.card_pos.mp (by have := hcard c; omega)
      let first : Fin (k + 1) → Fin M := fun c => (C c).min' (hne1 c)
      have hfirst_mem : ∀ c, first c ∈ C c := fun c => Finset.min'_mem (C c) (hne1 c)
      have hne2 : ∀ c : Fin (k + 1), ((C c).erase (first c)).Nonempty := fun c => by
        refine Finset.card_pos.mp ?_
        rw [Finset.card_erase_of_mem (hfirst_mem c)]
        have := hcard c
        omega
      let second : Fin (k + 1) → Fin M := fun c => ((C c).erase (first c)).min' (hne2 c)
      have hsecond_mem_erase : ∀ c, second c ∈ (C c).erase (first c) := fun c =>
        Finset.min'_mem _ (hne2 c)
      have hsecond_mem : ∀ c, second c ∈ C c := fun c =>
        Finset.mem_of_mem_erase (hsecond_mem_erase c)
      have hfirst_lt_second : ∀ c, first c < second c := fun c => by
        have hle : first c ≤ second c := Finset.min'_le (C c) (second c) (hsecond_mem c)
        have hne : second c ≠ first c := Finset.ne_of_mem_erase (hsecond_mem_erase c)
        exact lt_of_le_of_ne hle hne.symm
      obtain ⟨r, _, hr_min⟩ := Finset.exists_min_image
        (Finset.univ : Finset (Fin (k + 1))) second ⟨0, Finset.mem_univ _⟩
      let a₀ : Fin M := first r
      let b₀ : Fin M := second r
      let C' : Fin k → Finset (Fin M) := fun c => (C (r.succAbove c)).filter fun x => b₀ < x
      have hdisj' : ∀ c₁ c₂, c₁ ≠ c₂ → Disjoint (C' c₁) (C' c₂) := by
        intro c₁ c₂ hne
        have hne' : r.succAbove c₁ ≠ r.succAbove c₂ := fun h => hne (Fin.succAbove_right_injective h)
        exact (hdisj _ _ hne').mono (Finset.filter_subset _ _) (Finset.filter_subset _ _)
      have hcard' : ∀ c : Fin k, k + 1 ≤ (C' c).card := by
        intro c
        have hsub : (C (r.succAbove c)).erase (first (r.succAbove c)) ⊆ C' c := by
          intro x hx
          have hxC : x ∈ C (r.succAbove c) := Finset.mem_of_mem_erase hx
          have hle1 : b₀ ≤ second (r.succAbove c) := hr_min (r.succAbove c) (Finset.mem_univ _)
          have hle2 : second (r.succAbove c) ≤ x := Finset.min'_le _ x hx
          have hle : b₀ ≤ x := le_trans hle1 hle2
          have hne : b₀ ≠ x := by
            intro heq
            have hdisj_r := hdisj r (r.succAbove c) (Fin.succAbove_ne r c).symm
            rw [← heq] at hxC
            exact Finset.disjoint_left.mp hdisj_r (hsecond_mem r) hxC
          exact Finset.mem_filter.mpr ⟨hxC, lt_of_le_of_ne hle hne⟩
        calc k + 1
            ≤ (C (r.succAbove c)).card - 1 := by have := hcard (r.succAbove c); omega
          _ = ((C (r.succAbove c)).erase (first (r.succAbove c))).card :=
              (Finset.card_erase_of_mem (hfirst_mem (r.succAbove c))).symm
          _ ≤ (C' c).card := Finset.card_le_card hsub
      obtain ⟨a', b', col', hab', hba', hmem'⟩ := color_class_pairing k C' hdisj' hcard'
      let a : Fin (k + 1) → Fin M := Fin.cases a₀ a'
      let b : Fin (k + 1) → Fin M := Fin.cases b₀ b'
      let col : Fin (k + 1) ↪ Fin (k + 1) :=
        ⟨Fin.cases r (fun t => r.succAbove (col' t)), by
          intro i j
          refine Fin.cases ?_ ?_ i <;> refine Fin.cases ?_ ?_ j
          · intro _; rfl
          · intro j' h
            simp only [Fin.cases_zero, Fin.cases_succ] at h
            exact absurd h.symm (Fin.succAbove_ne r (col' j'))
          · intro i' h
            simp only [Fin.cases_zero, Fin.cases_succ] at h
            exact absurd h (Fin.succAbove_ne r (col' i'))
          · intro i' j' h
            simp only [Fin.cases_succ] at h
            exact congr_arg Fin.succ (col'.injective (Fin.succAbove_right_injective h))⟩
      refine ⟨a, b, col, ?_, ?_, ?_⟩
      · intro t
        refine Fin.cases ?_ ?_ t
        · exact hfirst_lt_second r
        · intro t'; exact hab' t'
      · intro t ht
        refine Fin.cases ?_ ?_ t ht
        · intro ht0
          have hkpos : 0 < k := by omega
          have h1 : (⟨(0 : Fin (k + 1)).val + 1, ht0⟩ : Fin (k + 1)) =
              Fin.succ ⟨0, hkpos⟩ := Fin.ext rfl
          rw [h1]
          simp only [a, b, Fin.cases_zero, Fin.cases_succ]
          exact (Finset.mem_filter.mp (hmem' ⟨0, hkpos⟩).1).2
        · intro t' ht'
          have hlt' : t'.val + 1 < k := by
            simp only [Fin.val_succ] at ht'
            omega
          have hsucc : (⟨t'.succ.val + 1, ht'⟩ : Fin (k + 1)) =
              Fin.succ ⟨t'.val + 1, hlt'⟩ := Fin.ext (by simp)
          rw [hsucc]
          simp only [a, b, Fin.cases_succ]
          exact hba' t' hlt'
      · intro t
        refine Fin.cases ?_ ?_ t
        · exact ⟨hfirst_mem r, hsecond_mem r⟩
        · intro t'
          simp only [a, b, col, Function.Embedding.coeFn_mk, Fin.cases_succ]
          exact ⟨(Finset.mem_filter.mp (hmem' t').1).1, (Finset.mem_filter.mp (hmem' t').2).1⟩

private lemma b_lt_a_of_lt {M k : ℕ} {a b : Fin k → Fin M}
    (hab : ∀ t, a t < b t)
    (hba : ∀ t : Fin k, ∀ ht : t.val + 1 < k, b t < a ⟨t.val + 1, ht⟩) :
    ∀ {t₁ t₂ : Fin k}, t₁ < t₂ → b t₁ < a t₂ := by
  intro t₁ t₂ hlt
  have haux : ∀ d (i : Fin k) (hi : i.val + 1 + d < k),
      b i < a ⟨i.val + 1 + d, hi⟩ := by
    intro d
    induction d with
    | zero =>
      intro i hi
      exact hba i hi
    | succ d ih =>
      intro i hi
      have hi' : i.val + 1 + d < k := by omega
      have h1 : b i < a ⟨i.val + 1 + d, hi'⟩ := ih i hi'
      have h2 : a ⟨i.val + 1 + d, hi'⟩ < b ⟨i.val + 1 + d, hi'⟩ := hab _
      have h3 : b ⟨i.val + 1 + d, hi'⟩ < a ⟨i.val + 1 + (d + 1), hi⟩ := by
        simpa [Nat.add_assoc] using hba ⟨i.val + 1 + d, hi'⟩ (by dsimp only; omega)
      exact lt_trans (lt_trans h1 h2) h3
  have hd : t₁.val + 1 + (t₂.val - (t₁.val + 1)) = t₂.val := by
    have : t₁.val < t₂.val := hlt
    omega
  have hres := haux (t₂.val - (t₁.val + 1)) t₁ (by omega)
  have heq : (⟨t₁.val + 1 + (t₂.val - (t₁.val + 1)), by omega⟩ : Fin k) = t₂ := Fin.ext hd
  rwa [heq] at hres

theorem imo_2017_p5 (N : ℕ) (h_N : N ≥ 2) (height : Perm (Fin (N * (N + 1)))) :
    ∃ kept : Fin (2 * N) ↪o Fin (N * (N + 1)),
    -- For any i, j, such that the ith kept player in the line has an even number kept players shorter than them
    ∀ i j, Even #{l | height (kept l) < height (kept i)} →
      -- and the jth kept player has one more kept player shorter than them
      #{l | height (kept l) < height (kept i)} + 1 = #{l | height (kept l) < height (kept j)} →
        -- There is no kept player between the ith and jth kept players
         (¬ ∃ k, (i < k ∧ k < j) ∨ (j < k ∧ k < i)) := by
  have _ := h_N
  let C : Fin N → Finset (Fin (N * (N + 1))) :=
    fun c => Finset.univ.filter fun x => (height x).val / (N + 1) = c.val
  have hdisj : ∀ c₁ c₂, c₁ ≠ c₂ → Disjoint (C c₁) (C c₂) := by
    intro c₁ c₂ hne
    rw [Finset.disjoint_left]
    intro x h1 h2
    have e1 := (Finset.mem_filter.mp h1).2
    have e2 := (Finset.mem_filter.mp h2).2
    exact hne (Fin.ext (e1.symm.trans e2))
  have hcard : ∀ c : Fin N, N + 1 ≤ (C c).card := by
    intro c
    have hbij : (Finset.univ : Finset (Fin (N + 1))).card = (C c).card := by
      refine Finset.card_bij
        (fun d _ => height.symm ⟨c.val * (N + 1) + d.val, by nlinarith [c.isLt, d.isLt]⟩)
        ?_ ?_ ?_
      · intro d _
        refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩
        rw [Equiv.apply_symm_apply]
        dsimp only
        rw [mul_comm c.val (N + 1), Nat.mul_add_div (Nat.succ_pos N), Nat.div_eq_of_lt d.isLt,
          add_zero]
      · intro d₁ _ d₂ _ heq
        have hval := congr_arg Fin.val (height.symm.injective heq)
        dsimp only at hval
        exact Fin.ext (by omega)
      · intro x hx
        have hdiv : (height x).val / (N + 1) = c.val := (Finset.mem_filter.mp hx).2
        let d : Fin (N + 1) := ⟨(height x).val % (N + 1), Nat.mod_lt _ (Nat.succ_pos N)⟩
        refine ⟨d, Finset.mem_univ _, ?_⟩
        apply height.injective
        rw [Equiv.apply_symm_apply]
        apply Fin.ext
        dsimp only [d]
        have hdm := Nat.div_add_mod (height x).val (N + 1)
        rw [hdiv] at hdm
        linarith
    rw [← hbij, Finset.card_univ, Fintype.card_fin]
  obtain ⟨a, b, col, hab, hba, hmem⟩ := color_class_pairing N C hdisj hcard
  let keptFun : Fin (2 * N) → Fin (N * (N + 1)) := fun i =>
    if i.val % 2 = 0 then a ⟨i.val / 2, by omega⟩ else b ⟨i.val / 2, by omega⟩
  have hstrict : StrictMono keptFun := by
    intro i j hij
    have hij_val : i.val < j.val := hij
    by_cases hdiv : i.val / 2 = j.val / 2
    · have hi0 : i.val % 2 = 0 := by omega
      have hj1 : j.val % 2 = 1 := by omega
      simp only [keptFun, hi0, ↓reduceIte, hj1, show (1 : ℕ) ≠ 0 by decide]
      have hfin : (⟨i.val / 2, by omega⟩ : Fin N) = ⟨j.val / 2, by omega⟩ := Fin.ext hdiv
      rw [hfin]
      exact hab _
    · have hlt_div : (⟨i.val / 2, by omega⟩ : Fin N) < ⟨j.val / 2, by omega⟩ := by
        change i.val / 2 < j.val / 2
        omega
      have hmid : b ⟨i.val / 2, by omega⟩ < a ⟨j.val / 2, by omega⟩ :=
        b_lt_a_of_lt hab hba hlt_div
      have hleft : keptFun i ≤ b ⟨i.val / 2, by omega⟩ := by
        dsimp only [keptFun]
        split_ifs
        · exact le_of_lt (hab _)
        · exact le_refl _
      have hright : a ⟨j.val / 2, by omega⟩ ≤ keptFun j := by
        dsimp only [keptFun]
        split_ifs
        · exact le_refl _
        · exact le_of_lt (hab _)
      exact lt_of_le_of_lt hleft (lt_of_lt_of_le hmid hright)
  let kept : Fin (2 * N) ↪o Fin (N * (N + 1)) := OrderEmbedding.ofStrictMono keptFun hstrict
  have hkept_mem : ∀ i : Fin (2 * N),
      (height (kept i)).val / (N + 1) = (col ⟨i.val / 2, by omega⟩).val := by
    intro i
    change (height (keptFun i)).val / (N + 1) = _
    dsimp only [keptFun]
    split_ifs
    · exact (Finset.mem_filter.mp (hmem ⟨i.val / 2, by omega⟩).1).2
    · exact (Finset.mem_filter.mp (hmem ⟨i.val / 2, by omega⟩).2).2
  have hcol_bij : Function.Bijective col :=
    (Fintype.bijective_iff_injective_and_card col).mpr ⟨col.injective, rfl⟩
  let colEquiv : Fin N ≃ Fin N := Equiv.ofBijective col hcol_bij
  have hrank : ∀ i : Fin (2 * N),
      #{l | height (kept l) < height (kept i)} = 2 * (col ⟨i.val / 2, by omega⟩).val ∨
      #{l | height (kept l) < height (kept i)} = 2 * (col ⟨i.val / 2, by omega⟩).val + 1 := by
    intro i
    set t : Fin N := ⟨i.val / 2, by omega⟩
    let S : Finset (Fin (2 * N)) := Finset.univ.filter fun l => height (kept l) < height (kept i)
    let Below : Finset (Fin (2 * N)) :=
      Finset.univ.filter fun l => col ⟨l.val / 2, by omega⟩ < col t
    let Same : Finset (Fin (2 * N)) :=
      (Finset.univ.filter fun l => l.val / 2 = t.val).filter fun l =>
        height (kept l) < height (kept i)
    have hS_eq : S = Below ∪ Same := by
      ext l
      simp only [S, Below, Same, Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and]
      have hli := hkept_mem l
      have hii := hkept_mem i
      set s : Fin N := ⟨l.val / 2, by omega⟩
      constructor
      · intro hlt
        have hle_div : (col s).val ≤ (col t).val := by
          rw [← hli, ← hii]
          exact Nat.div_le_div_right (le_of_lt hlt)
        rcases lt_or_eq_of_le hle_div with hlt' | heq'
        · exact Or.inl hlt'
        · refine Or.inr ⟨?_, hlt⟩
          have hst : s = t := col.injective (Fin.ext heq')
          exact congr_arg Fin.val hst
      · rintro (hlt' | ⟨_, hlt⟩)
        · change (height (kept l)).val < (height (kept i)).val
          have h1 : (height (kept l)).val < ((col s).val + 1) * (N + 1) := by
            have hdm := Nat.div_add_mod (height (kept l)).val (N + 1)
            have hmod := Nat.mod_lt (height (kept l)).val (Nat.succ_pos N)
            rw [hli] at hdm
            nlinarith
          have h2 : (col t).val * (N + 1) ≤ (height (kept i)).val := by
            change (height (kept i)).val / (N + 1) = (col t).val at hii
            rw [← hii]
            exact Nat.div_mul_le_self _ _
          have h3 : ((col s).val + 1) * (N + 1) ≤ (col t).val * (N + 1) :=
            Nat.mul_le_mul_right (N + 1) (Nat.succ_le_of_lt hlt')
          omega
        · exact hlt
    have hdisj_BS : Disjoint Below Same := by
      rw [Finset.disjoint_left]
      intro l hB hSa
      have hlt : col ⟨l.val / 2, by omega⟩ < col t := (Finset.mem_filter.mp hB).2
      have heq : l.val / 2 = t.val := (Finset.mem_filter.mp (Finset.mem_filter.mp hSa).1).2
      have hfin : (⟨l.val / 2, by omega⟩ : Fin N) = t := Fin.ext heq
      rw [hfin] at hlt
      exact lt_irrefl _ hlt
    have hBelow_card : Below.card = 2 * (col t).val := by
      have hbij : Below.card = (Finset.range (col t).val ×ˢ Finset.range 2).card := by
        refine Finset.card_bij
          (fun l _ => ((col ⟨l.val / 2, by omega⟩).val, l.val % 2)) ?_ ?_ ?_
        · intro l hl
          have hlt : col ⟨l.val / 2, by omega⟩ < col t := (Finset.mem_filter.mp hl).2
          dsimp only
          exact Finset.mem_product.mpr ⟨Finset.mem_range.mpr hlt, Finset.mem_range.mpr (by omega)⟩
        · intro l₁ _ l₂ _ heq
          simp only [Prod.mk.injEq] at heq
          have hdiv : l₁.val / 2 = l₂.val / 2 :=
            congr_arg Fin.val (col.injective (Fin.ext heq.1))
          exact Fin.ext (by omega)
        · rintro ⟨c, r⟩ hcr
          rcases Finset.mem_product.mp hcr with ⟨hc, hr⟩
          rw [Finset.mem_range] at hc hr
          let s : Fin N := colEquiv.symm ⟨c, lt_trans hc (col t).isLt⟩
          let l : Fin (2 * N) := ⟨2 * s.val + r, by omega⟩
          have hl_div : (⟨l.val / 2, by omega⟩ : Fin N) = s := Fin.ext (by dsimp [l]; omega)
          have hl_col : col ⟨l.val / 2, by omega⟩ = ⟨c, lt_trans hc (col t).isLt⟩ := by
            rw [hl_div]
            exact colEquiv.apply_symm_apply _
          refine ⟨l, Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩, ?_⟩
          · rw [hl_col]; exact hc
          · dsimp only
            exact Prod.ext (congr_arg Fin.val hl_col) (by dsimp [l]; omega)
      rw [hbij, Finset.card_product, Finset.card_range, Finset.card_range, mul_comm]
    let i' : Fin (2 * N) := ⟨2 * t.val + (1 - i.val % 2), by omega⟩
    have hSame_sub : Same ⊆ {i'} := by
      intro l hl
      rw [Finset.mem_singleton]
      have hdiv : l.val / 2 = t.val := (Finset.mem_filter.mp (Finset.mem_filter.mp hl).1).2
      have hlt : height (kept l) < height (kept i) := (Finset.mem_filter.mp hl).2
      have hne : l ≠ i := fun h => lt_irrefl _ (h ▸ hlt)
      have hne_val : l.val ≠ i.val := fun h => hne (Fin.ext h)
      exact Fin.ext (by dsimp [i', t] at hdiv ⊢; omega)
    have hSame_le : Same.card ≤ 1 := by
      calc Same.card ≤ ({i'} : Finset (Fin (2 * N))).card := Finset.card_le_card hSame_sub
        _ = 1 := Finset.card_singleton i'
    have hcard_S : S.card = 2 * (col t).val + Same.card := by
      rw [hS_eq, Finset.card_union_of_disjoint hdisj_BS, hBelow_card]
    change S.card = _ ∨ S.card = _
    omega
  refine ⟨kept, ?_⟩
  intro i j heven hsucc
  rcases hrank i with hi0 | hi1
  · rcases hrank j with hj0 | hj1
    · omega
    · have hcol_eq : col ⟨i.val / 2, by omega⟩ = col ⟨j.val / 2, by omega⟩ := Fin.ext (by omega)
      have hdiv_eq : i.val / 2 = j.val / 2 := congr_arg Fin.val (col.injective hcol_eq)
      rintro ⟨k, ⟨hik, hkj⟩ | ⟨hjk, hki⟩⟩
      · have : i.val < k.val := hik
        have : k.val < j.val := hkj
        omega
      · have : j.val < k.val := hjk
        have : k.val < i.val := hki
        omega
  · rw [hi1] at heven
    rcases heven with ⟨m, hm⟩
    omega
