import Mathlib

private abbrev AllowedDigit := { d : Fin 10 // d.val ≠ 2 ∧ d.val ≠ 7 }

private lemma card_allowedDigit : Fintype.card AllowedDigit = 8 := by decide

private def embFixZeroEquiv {α : Type*} {m : ℕ} (a : α) :
    { f : Fin (m + 1) ↪ α // f 0 = a } ≃ (Fin m ↪ { x : α // x ≠ a }) where
  toFun f :=
    ⟨fun i => ⟨f.1 i.succ, fun h => Fin.succ_ne_zero i (f.1.injective (h.trans f.2.symm))⟩,
     fun _ _ h => Fin.succ_injective _ (f.1.injective (congr_arg Subtype.val h))⟩
  invFun g :=
    ⟨⟨Fin.cases a (fun i => (g i).1), by
        intro i j
        refine Fin.cases ?_ ?_ i <;> refine Fin.cases ?_ ?_ j
        · intro _; rfl
        · intro j' hij
          simp only [Fin.cases_zero, Fin.cases_succ] at hij
          exact absurd hij.symm (g j').2
        · intro i' hij
          simp only [Fin.cases_zero, Fin.cases_succ] at hij
          exact absurd hij (g i').2
        · intro i' j' hij
          simp only [Fin.cases_succ] at hij
          exact congr_arg Fin.succ (g.injective (Subtype.ext hij))⟩,
     by simp⟩
  left_inv f := by
    ext i
    refine Fin.cases ?_ ?_ i
    · simpa using f.2.symm
    · intro i'; simp
  right_inv g := by
    ext i; simp

private lemma card_emb_fix_zero {α : Type*} [Fintype α] [DecidableEq α] {m : ℕ} (a : α) :
    (Finset.univ.filter fun f : Fin (m + 1) ↪ α => f 0 = a).card =
      (Fintype.card α - 1).descFactorial m := by
  rw [← Fintype.card_subtype]
  rw [Fintype.card_congr (embFixZeroEquiv a), Fintype.card_embedding_eq, Fintype.card_fin]
  have hsub : Fintype.card { x : α // x ≠ a } = Fintype.card α - 1 := by
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_eq]
  rw [hsub]

private lemma card_emb_fix_zero_one {α : Type*} [Fintype α] [DecidableEq α] {m : ℕ}
    (a b : α) (hba : b ≠ a) :
    (Finset.univ.filter fun f : Fin (m + 2) ↪ α => f 0 = a ∧ f 1 = b).card =
      (Fintype.card α - 2).descFactorial m := by
  have e : { f : Fin (m + 2) ↪ α // f 0 = a ∧ f 1 = b } ≃
      { g : Fin (m + 1) ↪ { x : α // x ≠ a } // g 0 = ⟨b, hba⟩ } :=
    { toFun := fun f =>
        ⟨embFixZeroEquiv a ⟨f.1, f.2.1⟩, Subtype.ext f.2.2⟩
      invFun := fun g =>
        ⟨((embFixZeroEquiv a).symm g.1).1,
         ((embFixZeroEquiv a).symm g.1).2,
         by simpa [embFixZeroEquiv] using congr_arg Subtype.val g.2⟩
      left_inv := fun f => by
        apply Subtype.ext
        dsimp only
        exact congr_arg (fun x : { h : Fin (m + 2) ↪ α // h 0 = a } => x.1)
          ((embFixZeroEquiv a).left_inv ⟨f.1, f.2.1⟩)
      right_inv := fun g => by
        apply Subtype.ext
        exact (embFixZeroEquiv a).right_inv g.1 }
  rw [← Fintype.card_subtype, Fintype.card_congr e, Fintype.card_subtype, card_emb_fix_zero]
  have hsub : Fintype.card { x : α // x ≠ a } = Fintype.card α - 1 := by
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_eq]
  rw [hsub, Nat.sub_sub]

private lemma card_emb_head_in {α : Type*} [Fintype α] [DecidableEq α] {m : ℕ} (A : Finset α) :
    (Finset.univ.filter fun f : Fin (m + 1) ↪ α => f 0 ∈ A).card =
      A.card * (Fintype.card α - 1).descFactorial m := by
  have hfib := Finset.card_eq_sum_card_fiberwise
    (s := Finset.univ.filter fun f : Fin (m + 1) ↪ α => f 0 ∈ A)
    (t := A) (f := fun f => f 0) (fun f hf => (Finset.mem_filter.mp hf).2)
  rw [hfib]
  have hterm : ∀ a ∈ A,
      ((Finset.univ.filter fun f : Fin (m + 1) ↪ α => f 0 ∈ A).filter fun f => f 0 = a).card =
        (Fintype.card α - 1).descFactorial m := by
    intro a ha
    have heq : (Finset.univ.filter fun f : Fin (m + 1) ↪ α => f 0 ∈ A).filter (fun f => f 0 = a) =
        Finset.univ.filter (fun f : Fin (m + 1) ↪ α => f 0 = a) := by
      ext f; simp only [Finset.mem_filter, Finset.mem_univ, true_and]
      exact ⟨fun h => h.2, fun h => ⟨h ▸ ha, h⟩⟩
    rw [heq, card_emb_fix_zero]
  rw [Finset.sum_congr rfl hterm, Finset.sum_const, smul_eq_mul]

private def embDigits {k : ℕ} (f : Fin k ↪ AllowedDigit) : List ℕ :=
  List.ofFn fun i : Fin k => (f i.rev).1.1

private def embToNat {k : ℕ} (f : Fin k ↪ AllowedDigit) : ℕ :=
  Nat.ofDigits 10 (embDigits f)

private lemma embDigits_length {k : ℕ} (f : Fin k ↪ AllowedDigit) :
    (embDigits f).length = k := by
  simp [embDigits]

private lemma embDigits_nodup {k : ℕ} (f : Fin k ↪ AllowedDigit) :
    (embDigits f).Nodup := by
  refine List.nodup_ofFn.mpr ?_
  intro i j hij
  exact Fin.rev_injective (f.injective (Subtype.ext (Fin.ext hij)))

private lemma embDigits_lt_ten {k : ℕ} (f : Fin k ↪ AllowedDigit) {d : ℕ}
    (hd : d ∈ embDigits f) : d < 10 := by
  simp only [embDigits, List.mem_ofFn] at hd
  rcases hd with ⟨i, rfl⟩
  exact (f i.rev).1.isLt

private lemma embDigits_not_two {k : ℕ} (f : Fin k ↪ AllowedDigit) :
    2 ∉ embDigits f := by
  simp only [embDigits, List.mem_ofFn, not_exists]
  intro i hi
  exact (f i.rev).2.1 hi

private lemma embDigits_not_seven {k : ℕ} (f : Fin k ↪ AllowedDigit) :
    7 ∉ embDigits f := by
  simp only [embDigits, List.mem_ofFn, not_exists]
  intro i hi
  exact (f i.rev).2.2 hi

private lemma embDigits_getLast {m : ℕ} (f : Fin (m + 1) ↪ AllowedDigit)
    (hl : embDigits f ≠ []) :
    (embDigits f).getLast hl = (f 0).1.1 := by
  rw [List.getLast_eq_getElem]
  simp only [embDigits, List.length_ofFn, Nat.add_sub_cancel, List.getElem_ofFn]
  congr 2
  ext
  simp [Fin.rev]

private lemma digits_embToNat {m : ℕ} (f : Fin (m + 1) ↪ AllowedDigit)
    (h0 : (f 0).1.1 ≠ 0) :
    Nat.digits 10 (embToNat f) = embDigits f := by
  refine Nat.digits_ofDigits 10 (by norm_num) (embDigits f)
    (fun d hd => embDigits_lt_ten f hd) ?_
  intro hl
  rw [embDigits_getLast f hl]
  exact h0

private lemma ten_pow_mul_getLast_le_ofDigits : ∀ (l : List ℕ) (hl : l ≠ []),
    10 ^ (l.length - 1) * l.getLast hl ≤ Nat.ofDigits 10 l
  | [a], _ => by simp [Nat.ofDigits]
  | a :: b :: t, _ => by
      have ih := ten_pow_mul_getLast_le_ofDigits (b :: t) (List.cons_ne_nil _ _)
      simp only [List.length_cons, Nat.add_sub_cancel, List.getLast_cons (List.cons_ne_nil _ _),
        Nat.ofDigits_cons] at ih ⊢
      calc 10 ^ (t.length + 1) * (b :: t).getLast (List.cons_ne_nil _ _)
          = 10 * (10 ^ t.length * (b :: t).getLast (List.cons_ne_nil _ _)) := by ring
        _ ≤ 10 * Nat.ofDigits 10 (b :: t) := Nat.mul_le_mul_left 10 ih
        _ ≤ a + 10 * Nat.ofDigits 10 (b :: t) := Nat.le_add_left _ _

private lemma embToNat_inj {m : ℕ} {f g : Fin (m + 1) ↪ AllowedDigit}
    (hf : (f 0).1.1 ≠ 0) (hg : (g 0).1.1 ≠ 0) (heq : embToNat f = embToNat g) :
    f = g := by
  have hdig : embDigits f = embDigits g := by
    rw [← digits_embToNat f hf, ← digits_embToNat g hg, heq]
  ext i
  have hget : (embDigits f)[i.rev.val]'(by rw [embDigits_length]; exact i.rev.isLt) =
      (embDigits g)[i.rev.val]'(by rw [embDigits_length]; exact i.rev.isLt) := by
    simp [hdig]
  simp only [embDigits, List.getElem_ofFn, Fin.eta, Fin.rev_rev] at hget
  exact hget

private lemma exists_emb_of_digits {n m : ℕ}
    (hlen : (Nat.digits 10 n).length = m + 1)
    (hnodup : (Nat.digits 10 n).Nodup)
    (h2 : 2 ∉ Nat.digits 10 n) (h7 : 7 ∉ Nat.digits 10 n) :
    ∃ f : Fin (m + 1) ↪ AllowedDigit, (f 0).1.1 ≠ 0 ∧ embToNat f = n := by
  set l := Nat.digits 10 n with hl_def
  have hne : l ≠ [] := by intro h; simp [h] at hlen
  have hn0 : n ≠ 0 := by
    intro h; subst h; simp [l] at hne
  have hlt : ∀ i : Fin (m + 1), l[i.rev.val]'(by omega) < 10 := fun i =>
    Nat.digits_lt_base (by norm_num) (List.getElem_mem _)
  have hne2 : ∀ i : Fin (m + 1), l[i.rev.val]'(by omega) ≠ 2 := fun i hi =>
    h2 (hi ▸ List.getElem_mem _)
  have hne7 : ∀ i : Fin (m + 1), l[i.rev.val]'(by omega) ≠ 7 := fun i hi =>
    h7 (hi ▸ List.getElem_mem _)
  let f : Fin (m + 1) ↪ AllowedDigit :=
    ⟨fun i => ⟨⟨l[i.rev.val]'(by omega), hlt i⟩, hne2 i, hne7 i⟩, by
      intro i j hij
      have hval : l[i.rev.val]'(by omega) = l[j.rev.val]'(by omega) :=
        congr_arg (fun x : AllowedDigit => x.1.1) hij
      have hidx : i.rev.val = j.rev.val := by
        have hfin : (⟨i.rev.val, by omega⟩ : Fin l.length) = ⟨j.rev.val, by omega⟩ :=
          List.nodup_iff_injective_getElem.mp hnodup hval
        exact congr_arg (fun x : Fin l.length => x.val) hfin
      exact Fin.rev_injective (Fin.ext hidx)⟩
  refine ⟨f, ?_, ?_⟩
  · have hlast : l.getLast hne ≠ 0 := Nat.getLast_digit_ne_zero 10 hn0
    rw [List.getLast_eq_getElem] at hlast
    have hidx : (0 : Fin (m + 1)).rev.val = l.length - 1 := by
      simp [Fin.rev, hlen]
    change l[(0 : Fin (m + 1)).rev.val]'(by omega) ≠ 0
    have hcong : l[(0 : Fin (m + 1)).rev.val]'(by omega) = l[l.length - 1]'(by omega) := by
      have hq : l[(0 : Fin (m + 1)).rev.val]? = l[l.length - 1]? := by rw [hidx]
      rw [List.getElem?_eq_getElem (by omega : (0 : Fin (m + 1)).rev.val < l.length),
        List.getElem?_eq_getElem (by omega : l.length - 1 < l.length)] at hq
      exact Option.some.inj hq
    rw [hcong]
    exact hlast
  · have hdig : embDigits f = l := by
      refine List.ext_getElem (by simp [embDigits, hlen]) ?_
      intro i hi1 hi2
      simp only [embDigits, List.getElem_ofFn, f, Function.Embedding.coeFn_mk, Fin.rev_rev]
    rw [embToNat, hdig, hl_def, Nat.ofDigits_digits]

private lemma card_fiber_ge_five (s : Finset ℕ)
    (hs : ∀ n, n ∈ s ↔ n > 5400 ∧ (Nat.digits 10 n).Nodup ∧ 2 ∉ Nat.digits 10 n ∧ 7 ∉ Nat.digits 10 n)
    {m : ℕ} (hm : 4 ≤ m) :
    (s.filter fun n => (Nat.digits 10 n).length = m + 1).card =
      7 * Nat.descFactorial 7 m := by
  let A : Finset AllowedDigit := Finset.univ.filter fun d => d.1.1 ≠ 0
  have hA : A.card = 7 := by decide
  let T : Finset (Fin (m + 1) ↪ AllowedDigit) := Finset.univ.filter fun f => f 0 ∈ A
  have hbij : (s.filter fun n => (Nat.digits 10 n).length = m + 1).card = T.card := by
    symm
    refine Finset.card_bij (fun f _ => embToNat f) ?_ ?_ ?_
    · intro f hf
      dsimp only
      have hf0 : (f 0).1.1 ≠ 0 := by
        simpa [T, A] using hf
      have hdig := digits_embToNat f hf0
      refine Finset.mem_filter.mpr ⟨(hs _).mpr ⟨?_, ?_, ?_, ?_⟩, ?_⟩
      · have hne : embDigits f ≠ [] := by intro h; simpa [h] using embDigits_length f
        have hle := ten_pow_mul_getLast_le_ofDigits (embDigits f) hne
        rw [embDigits_length, Nat.add_sub_cancel, embDigits_getLast f hne] at hle
        have hpow : 10 ^ 4 ≤ 10 ^ m := Nat.pow_le_pow_right (by norm_num) hm
        have hf0_ge : 1 ≤ (f 0).1.1 := Nat.pos_of_ne_zero hf0
        have : 10000 ≤ embToNat f := by
          calc 10000 = 10 ^ 4 * 1 := by norm_num
            _ ≤ 10 ^ m * (f 0).1.1 := Nat.mul_le_mul hpow hf0_ge
            _ ≤ embToNat f := hle
        omega
      · rw [hdig]; exact embDigits_nodup f
      · rw [hdig]; exact embDigits_not_two f
      · rw [hdig]; exact embDigits_not_seven f
      · rw [hdig, embDigits_length]
    · intro f hf g hg heq
      dsimp only at heq
      exact embToNat_inj (by simpa [T, A] using hf) (by simpa [T, A] using hg) heq
    · intro n hn
      rcases Finset.mem_filter.mp hn with ⟨hns, hlen⟩
      rcases (hs n).mp hns with ⟨_, hnodup, h2, h7⟩
      rcases exists_emb_of_digits hlen hnodup h2 h7 with ⟨f, hf0, hfn⟩
      exact ⟨f, by simpa [T, A] using hf0, hfn⟩
  rw [hbij, card_emb_head_in, hA, card_allowedDigit]

private lemma embToNat_four (f : Fin 4 ↪ AllowedDigit) :
    embToNat f = (f 3).1.1 + 10 * ((f 2).1.1 + 10 * ((f 1).1.1 + 10 * (f 0).1.1)) := by
  have hd : embDigits f = [(f 3).1.1, (f 2).1.1, (f 1).1.1, (f 0).1.1] := by
    simp [embDigits, List.ofFn_succ, Fin.rev]
  simp [embToNat, hd, Nat.ofDigits]

private lemma card_fiber_four (s : Finset ℕ)
    (hs : ∀ n, n ∈ s ↔ n > 5400 ∧ (Nat.digits 10 n).Nodup ∧ 2 ∉ Nat.digits 10 n ∧ 7 ∉ Nat.digits 10 n) :
    (s.filter fun n => (Nat.digits 10 n).length = 4).card = 750 := by
  let Ahi : Finset AllowedDigit := Finset.univ.filter fun d => d.1.1 = 6 ∨ d.1.1 = 8 ∨ d.1.1 = 9
  let d5 : AllowedDigit := ⟨⟨5, by norm_num⟩, by decide, by decide⟩
  let B5 : Finset AllowedDigit :=
    Finset.univ.filter fun d => d.1.1 = 4 ∨ d.1.1 = 6 ∨ d.1.1 = 8 ∨ d.1.1 = 9
  let T1 : Finset (Fin 4 ↪ AllowedDigit) := Finset.univ.filter fun f => f 0 ∈ Ahi
  let T2 : Finset (Fin 4 ↪ AllowedDigit) := Finset.univ.filter fun f => f 0 = d5 ∧ f 1 ∈ B5
  have hdisj : Disjoint T1 T2 := by
    rw [Finset.disjoint_left]
    intro f hf1 hf2
    have h1 : (f 0).1.1 = 6 ∨ (f 0).1.1 = 8 ∨ (f 0).1.1 = 9 := by simpa [T1, Ahi] using hf1
    have h2 : (f 0).1.1 = 5 := congr_arg (fun x : AllowedDigit => x.1.1) (Finset.mem_filter.mp hf2).2.1
    omega
  have hcond : ∀ f : Fin 4 ↪ AllowedDigit, f ∈ T1 ∪ T2 → (f 0).1.1 ≠ 0 := by
    intro f hf
    rcases Finset.mem_union.mp hf with hf1 | hf2
    · have : (f 0).1.1 = 6 ∨ (f 0).1.1 = 8 ∨ (f 0).1.1 = 9 := by simpa [T1, Ahi] using hf1
      omega
    · have : (f 0).1.1 = 5 := congr_arg (fun x : AllowedDigit => x.1.1) (Finset.mem_filter.mp hf2).2.1
      omega
  have hbij : (s.filter fun n => (Nat.digits 10 n).length = 4).card = (T1 ∪ T2).card := by
    symm
    refine Finset.card_bij (fun f _ => embToNat f) ?_ ?_ ?_
    · intro f hf
      dsimp only
      have hf0 := hcond f hf
      have hdig := digits_embToNat f hf0
      refine Finset.mem_filter.mpr ⟨(hs _).mpr ⟨?_, ?_, ?_, ?_⟩, ?_⟩
      · rw [embToNat_four]
        rcases Finset.mem_union.mp hf with hf1 | hf2
        · have : (f 0).1.1 = 6 ∨ (f 0).1.1 = 8 ∨ (f 0).1.1 = 9 := by simpa [T1, Ahi] using hf1
          omega
        · rcases (Finset.mem_filter.mp hf2).2 with ⟨h0, h1⟩
          have hv0 : (f 0).1.1 = 5 := congr_arg (fun x : AllowedDigit => x.1.1) h0
          have hv1 : (f 1).1.1 = 4 ∨ (f 1).1.1 = 6 ∨ (f 1).1.1 = 8 ∨ (f 1).1.1 = 9 := by
            simpa [B5] using h1
          have hne23 : (f 2).1.1 ≠ (f 3).1.1 := fun h => by
            have : (2 : Fin 4) = 3 := f.injective (Subtype.ext (Fin.ext h))
            exact absurd this (by decide)
          omega
      · rw [hdig]; exact embDigits_nodup f
      · rw [hdig]; exact embDigits_not_two f
      · rw [hdig]; exact embDigits_not_seven f
      · rw [hdig, embDigits_length]
    · intro f hf g hg heq
      dsimp only at heq
      exact embToNat_inj (hcond f hf) (hcond g hg) heq
    · intro n hn
      rcases Finset.mem_filter.mp hn with ⟨hns, hlen⟩
      rcases (hs n).mp hns with ⟨hgt, hnodup, h2, h7⟩
      rcases exists_emb_of_digits hlen hnodup h2 h7 with ⟨f, _, hfn⟩
      refine ⟨f, ?_, hfn⟩
      rw [← hfn, embToNat_four] at hgt
      have hlt0 : (f 0).1.1 < 10 := (f 0).1.isLt
      have hlt1 : (f 1).1.1 < 10 := (f 1).1.isLt
      have hlt2 : (f 2).1.1 < 10 := (f 2).1.isLt
      have hlt3 : (f 3).1.1 < 10 := (f 3).1.isLt
      have h0_7 : (f 0).1.1 ≠ 7 := (f 0).2.2
      have h1_7 : (f 1).1.1 ≠ 7 := (f 1).2.2
      have hne01 : (f 0).1.1 ≠ (f 1).1.1 := fun h => by
        have : (0 : Fin 4) = 1 := f.injective (Subtype.ext (Fin.ext h))
        exact absurd this (by decide)
      by_cases h5 : (f 0).1.1 = 5
      · apply Finset.mem_union_right
        refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, Subtype.ext (Fin.ext h5), ?_⟩
        simp only [B5, Finset.mem_filter, Finset.mem_univ, true_and]
        omega
      · apply Finset.mem_union_left
        simp only [T1, Ahi, Finset.mem_filter, Finset.mem_univ, true_and]
        omega
  have hT1 : T1.card = 630 := by
    have hAhi : Ahi.card = 3 := by decide
    rw [show T1 = Finset.univ.filter (fun f : Fin 4 ↪ AllowedDigit => f 0 ∈ Ahi) from rfl,
      card_emb_head_in, hAhi, card_allowedDigit]
    decide
  have hT2 : T2.card = 120 := by
    have hfib : T2.card = ∑ b ∈ B5, (T2.filter fun f : Fin 4 ↪ AllowedDigit => f 1 = b).card :=
      Finset.card_eq_sum_card_fiberwise (fun f hf => (Finset.mem_filter.mp hf).2.2)
    rw [hfib]
    have hterm : ∀ b ∈ B5, (T2.filter fun f => f 1 = b).card = 30 := by
      intro b hb
      have hbd5 : b ≠ d5 := by
        intro h
        have hv : b.1.1 = 5 := congr_arg (fun x : AllowedDigit => x.1.1) h
        have hbm : b.1.1 = 4 ∨ b.1.1 = 6 ∨ b.1.1 = 8 ∨ b.1.1 = 9 := by simpa [B5] using hb
        omega
      have heq : T2.filter (fun f => f 1 = b) =
          Finset.univ.filter (fun f : Fin 4 ↪ AllowedDigit => f 0 = d5 ∧ f 1 = b) := by
        ext f; simp only [T2, Finset.mem_filter, Finset.mem_univ, true_and]
        exact ⟨fun h => ⟨h.1.1, h.2⟩, fun h => ⟨⟨h.1, h.2 ▸ hb⟩, h.2⟩⟩
      rw [heq, card_emb_fix_zero_one d5 b hbd5, card_allowedDigit]
      decide
    rw [Finset.sum_congr rfl hterm, Finset.sum_const, smul_eq_mul]
    have hB5 : B5.card = 4 := by decide
    rw [hB5]
  rw [hbij, Finset.card_union_of_disjoint hdisj, hT1, hT2]

theorem brualdi_ch2_6 (s : Finset ℕ)
    (hs : ∀ n, n ∈ s ↔ n > 5400 ∧ (Nat.digits 10 n).Nodup ∧ 2 ∉ (Nat.digits 10 n) ∧ 7 ∉ (Nat.digits 10 n)) :
    s.card = ((94830) : ℕ) := by
  have hmaps : ∀ n ∈ s, (Nat.digits 10 n).length ∈ ({4, 5, 6, 7, 8} : Finset ℕ) := by
    intro n hn
    rcases (hs n).mp hn with ⟨hgt, hnodup, h2, h7⟩
    have hge4 : 4 ≤ (Nat.digits 10 n).length := by
      by_contra hlt
      push_neg at hlt
      have h1 : n < 10 ^ (Nat.digits 10 n).length :=
        Nat.lt_base_pow_length_digits (by norm_num)
      have h2' : 10 ^ (Nat.digits 10 n).length ≤ 10 ^ 3 :=
        Nat.pow_le_pow_right (by norm_num) (by omega)
      omega
    have hle8 : (Nat.digits 10 n).length ≤ 8 := by
      obtain ⟨m, hm⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : (Nat.digits 10 n).length ≠ 0)
      rcases exists_emb_of_digits hm hnodup h2 h7 with ⟨f, _, _⟩
      have hle := Fintype.card_le_of_injective f f.injective
      rw [Fintype.card_fin, card_allowedDigit] at hle
      omega
    simp only [Finset.mem_insert, Finset.mem_singleton]
    omega
  rw [Finset.card_eq_sum_card_fiberwise hmaps]
  simp only [Finset.sum_insert (by decide : (4 : ℕ) ∉ ({5, 6, 7, 8} : Finset ℕ)),
    Finset.sum_insert (by decide : (5 : ℕ) ∉ ({6, 7, 8} : Finset ℕ)),
    Finset.sum_insert (by decide : (6 : ℕ) ∉ ({7, 8} : Finset ℕ)),
    Finset.sum_insert (by decide : (7 : ℕ) ∉ ({8} : Finset ℕ)),
    Finset.sum_singleton]
  rw [card_fiber_four s hs,
    card_fiber_ge_five s hs (m := 4) (by norm_num),
    card_fiber_ge_five s hs (m := 5) (by norm_num),
    card_fiber_ge_five s hs (m := 6) (by norm_num),
    card_fiber_ge_five s hs (m := 7) (by norm_num)]
  decide
