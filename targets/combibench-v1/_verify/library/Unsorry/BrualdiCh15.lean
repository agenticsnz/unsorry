import Mathlib

structure Domino (n k : ℕ) where
  carrier : Finset (Fin n × Fin (2 * k))
  card : carrier.card = 2
  position : ∀ i ∈ carrier, ∀ j ∈ carrier, i ≠ j →
    (i.1.val = j.1.val ∧ (i.2.val + 1 = j.2.val ∨ j.2.val + 1 = i.2.val)) ∨
    (i.2.val = j.2.val ∧ (i.1.val + 1 = j.1.val ∨ j.1.val + 1 = i.1.val))
noncomputable instance {n k} : Fintype (Domino n k) :=
  Fintype.ofInjective Domino.carrier <| by
    rintro ⟨carrier, _⟩ ⟨carrier', _⟩ (rfl : carrier = carrier')
    rfl
structure PerfectCover (n k : ℕ) where
  d_set : Finset (Domino n k)
  d_card : d_set.card = n * k
  covers : ∀ i : Fin n × Fin (2 * k), ∃ d ∈ d_set, i ∈ d.carrier
noncomputable instance {n k} : Fintype (PerfectCover n k) :=
  Fintype.ofInjective PerfectCover.d_set <| by
    rintro ⟨d, _⟩ ⟨d', _⟩ (rfl : d = d')
    rfl

private def cellPair (k : ℕ) (hk : k < 12) : Fin 3 × Fin 4 :=
  (⟨k / 4, by omega⟩, ⟨k % 4, by omega⟩)

private def pairCell (p : Fin 3 × Fin 4) : ℕ := p.1.val * 4 + p.2.val

private lemma pairCell_lt (p : Fin 3 × Fin 4) : pairCell p < 12 := by
  simp [pairCell]; omega

private lemma pairCell_cellPair (k : ℕ) (hk : k < 12) : pairCell (cellPair k hk) = k := by
  simp [pairCell, cellPair]; omega

private lemma cellPair_pairCell (p : Fin 3 × Fin 4) : cellPair (pairCell p) (pairCell_lt p) = p := by
  apply Prod.ext
  · apply Fin.ext; simp [pairCell, cellPair]; omega
  · apply Fin.ext; simp [pairCell, cellPair]

private abbrev CellSet := Finset (Fin 12)

private def mkH (k : ℕ) (hk : k + 1 < 12) : CellSet :=
  {⟨k, by omega⟩, ⟨k + 1, hk⟩}

private def mkV (k : ℕ) (hk : k + 4 < 12) : CellSet :=
  {⟨k, by omega⟩, ⟨k + 4, hk⟩}

private def allDominoCodes : List (ℕ × ℕ) :=
  [(0, 1), (1, 2), (2, 3), (4, 5), (5, 6), (6, 7), (8, 9), (9, 10), (10, 11),
   (0, 4), (1, 5), (2, 6), (3, 7), (4, 8), (5, 9), (6, 10), (7, 11)]

private def codeToPairSet (ab : ℕ × ℕ) : Finset (Fin 3 × Fin 4) :=
  if h : ab.1 < 12 ∧ ab.2 < 12 then
    {cellPair ab.1 h.1, cellPair ab.2 h.2}
  else ∅

private def bitOf (ab : ℕ × ℕ) : ℕ := (1 <<< ab.1) ||| (1 <<< ab.2)

private def genTilings : ℕ → ℕ → List (List (ℕ × ℕ))
  | 0, mask => if mask == 4095 then [[]] else []
  | fuel + 1, mask =>
    if mask == 4095 then [[]]
    else
      match (List.range 12).find? (fun k => (mask &&& (1 <<< k)) == 0) with
      | none => []
      | some k =>
        let r := k / 4
        let c := k % 4
        let hs :=
          if c < 3 && (mask &&& (1 <<< (k + 1))) == 0 then
            (genTilings fuel (mask ||| bitOf (k, k + 1))).map ((k, k + 1) :: ·)
          else []
        let vs :=
          if r < 2 && (mask &&& (1 <<< (k + 4))) == 0 then
            (genTilings fuel (mask ||| bitOf (k, k + 4))).map ((k, k + 4) :: ·)
          else []
        hs ++ vs

private def tilingList : List (List (ℕ × ℕ)) := genTilings 6 0

private lemma tilingList_length : tilingList.length = 11 := by decide

private lemma tilingList_nodup_finset : (tilingList.map List.toFinset).Nodup := by decide

private def isValidCode (ab : ℕ × ℕ) : Bool := ab ∈ allDominoCodes

private def isValidTiling (t : List (ℕ × ℕ)) : Bool :=
  t.length == 6 && t.Nodup && t.all isValidCode &&
  (List.range 12).all (fun k => t.any (fun ab => ab.1 == k || ab.2 == k))

private lemma tilingList_valid : tilingList.all isValidTiling = true := by decide

private lemma codeToDomino_props (ab : ℕ × ℕ) (h : ab ∈ allDominoCodes) :
    (codeToPairSet ab).card = 2 ∧
    ∀ i ∈ codeToPairSet ab, ∀ j ∈ codeToPairSet ab, i ≠ j →
      (i.1.val = j.1.val ∧ (i.2.val + 1 = j.2.val ∨ j.2.val + 1 = i.2.val)) ∨
      (i.2.val = j.2.val ∧ (i.1.val + 1 = j.1.val ∨ j.1.val + 1 = i.1.val)) := by
  revert ab h
  decide

private lemma codeToPairSet_inj :
    ∀ ab ∈ allDominoCodes, ∀ cd ∈ allDominoCodes,
      codeToPairSet ab = codeToPairSet cd → ab = cd := by
  decide

private def dominoToCode (d : Domino 3 2) : ℕ × ℕ :=
  let s := d.carrier.image pairCell
  (s.min' (by
    have hne : d.carrier.Nonempty := Finset.card_pos.mp (by rw [d.card]; omega)
    exact hne.image _),
   s.max' (by
    have hne : d.carrier.Nonempty := Finset.card_pos.mp (by rw [d.card]; omega)
    exact hne.image _))

private lemma dominoToCode_spec (d : Domino 3 2) :
    dominoToCode d ∈ allDominoCodes ∧ codeToPairSet (dominoToCode d) = d.carrier := by
  rcases Finset.card_eq_two.mp d.card with ⟨p, q, hpq, hcar⟩
  have hpos := d.position p (by simp [hcar]) q (by simp [hcar]) hpq
  have hne : pairCell p ≠ pairCell q := fun heq => hpq (by
    rw [← cellPair_pairCell p, ← cellPair_pairCell q]; simp [heq])
  have himg : d.carrier.image pairCell = {pairCell p, pairCell q} := by simp [hcar]
  have hminmax : ∀ (a b : ℕ), a < b →
      (({a, b} : Finset ℕ).min' (by simp), ({a, b} : Finset ℕ).max' (by simp)) = (a, b) := by
    intro a b hab
    apply Prod.ext
    · rw [Finset.min'_eq_iff]; refine ⟨by simp, fun x hx => by simp at hx; omega⟩
    · rw [Finset.max'_eq_iff]; refine ⟨by simp, fun x hx => by simp at hx; omega⟩
  have hcase : ∀ (u v : Fin 3 × Fin 4), pairCell u < pairCell v →
      ((u.1.val = v.1.val ∧ (u.2.val + 1 = v.2.val ∨ v.2.val + 1 = u.2.val)) ∨
       (u.2.val = v.2.val ∧ (u.1.val + 1 = v.1.val ∨ v.1.val + 1 = u.1.val))) →
      (pairCell u, pairCell v) ∈ allDominoCodes ∧ codeToPairSet (pairCell u, pairCell v) = {u, v} := by
    intro u v hlt hstep
    have hu := pairCell_lt u
    have hv := pairCell_lt v
    refine ⟨?_, ?_⟩
    · have : pairCell v = pairCell u + 1 ∧ u.2.val < 3 ∨ pairCell v = pairCell u + 4 ∧ u.1.val < 2 := by
        simp only [pairCell] at hlt ⊢; omega
      rcases this with ⟨hv1, hc⟩ | ⟨hv4, hr⟩
      · rw [hv1]
        have hmem : pairCell u ∈ ({0, 1, 2, 4, 5, 6, 8, 9, 10} : Finset ℕ) := by
          simp only [pairCell, Finset.mem_insert, Finset.mem_singleton]; omega
        generalize pairCell u = x at hmem ⊢
        revert x hmem; decide
      · rw [hv4]
        have hmem : pairCell u ∈ ({0, 1, 2, 3, 4, 5, 6, 7} : Finset ℕ) := by
          simp only [pairCell, Finset.mem_insert, Finset.mem_singleton]; omega
        generalize pairCell u = x at hmem ⊢
        revert x hmem; decide
    · simp only [codeToPairSet, hu, hv, and_self, dite_true, cellPair_pairCell]
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have hdc : dominoToCode d = (pairCell p, pairCell q) := by
      simp only [dominoToCode, himg]; exact hminmax _ _ hlt
    rw [hdc, hcar]; exact hcase p q hlt hpos
  · have himg' : d.carrier.image pairCell = {pairCell q, pairCell p} := by
      rw [himg, Finset.pair_comm]
    have hdc : dominoToCode d = (pairCell q, pairCell p) := by
      simp only [dominoToCode, himg']; exact hminmax _ _ hgt
    have hpos' : (q.1.val = p.1.val ∧ (q.2.val + 1 = p.2.val ∨ p.2.val + 1 = q.2.val)) ∨
        (q.2.val = p.2.val ∧ (q.1.val + 1 = p.1.val ∨ p.1.val + 1 = q.1.val)) := by omega
    rw [hdc, hcar, Finset.pair_comm]; exact hcase q p hgt hpos'

private lemma domino_eq_of_code {d1 d2 : Domino 3 2}
    (h : dominoToCode d1 = dominoToCode d2) : d1 = d2 := by
  have hc : d1.carrier = d2.carrier := by
    rw [← (dominoToCode_spec d1).2, ← (dominoToCode_spec d2).2, h]
  cases d1; cases d2
  simp only [Domino.mk.injEq]
  exact hc

private lemma testBit_one_shl (k i : ℕ) : (1 <<< k).testBit i = decide (k = i) := by
  rw [Nat.shiftLeft_eq, one_mul, Nat.testBit_two_pow]

private lemma mask_bit_iff (mask k : ℕ) :
    ((mask &&& (1 <<< k)) == 0) = true ↔ mask.testBit k = false := by
  rw [beq_iff_eq]
  constructor
  · intro h
    have htb : (mask &&& (1 <<< k)).testBit k = false := by rw [h, Nat.zero_testBit]
    rw [Nat.testBit_and, testBit_one_shl] at htb
    simpa using htb
  · intro h
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_and, testBit_one_shl, Nat.zero_testBit]
    by_cases hik : k = i
    · subst hik; simp [h]
    · simp [hik]

private lemma mask_eq_4095_iff (mask : ℕ) (hbound : ∀ i ≥ 12, mask.testBit i = false) :
    mask = 4095 ↔ ∀ k < 12, mask.testBit k = true := by
  constructor
  · rintro rfl k hk; revert k hk; decide
  · intro h
    apply Nat.eq_of_testBit_eq
    intro i
    by_cases hi : i < 12
    · rw [h i hi]; revert i hi; decide
    · rw [hbound i (by omega)]
      have : (4095 : ℕ).testBit i = false := Nat.testBit_eq_false_of_lt (by
        have : 2 ^ 12 ≤ 2 ^ i := Nat.pow_le_pow_right (by norm_num) (by omega)
        omega)
      exact this.symm

private lemma testBit_bitOf (a b i : ℕ) :
    (bitOf (a, b)).testBit i = (decide (i = a) || decide (i = b)) := by
  simp only [bitOf, Nat.testBit_or, testBit_one_shl, eq_comm]

private lemma allDominoCodes_cases (ab : ℕ × ℕ) (h : ab ∈ allDominoCodes) :
    ab.1 < 12 ∧ ab.2 < 12 ∧ ab.1 < ab.2 ∧
    ((ab.2 = ab.1 + 1 ∧ ab.1 % 4 < 3) ∨ (ab.2 = ab.1 + 4 ∧ ab.1 / 4 < 2)) := by
  revert ab h; decide

private lemma genTilings_complete : ∀ (m mask : ℕ) (D : Finset (ℕ × ℕ)),
    D.card = m →
    (∀ ab ∈ D, ab ∈ allDominoCodes) →
    (∀ i ≥ 12, mask.testBit i = false) →
    (∀ ab ∈ D, mask.testBit ab.1 = false ∧ mask.testBit ab.2 = false) →
    (∀ ab ∈ D, ∀ cd ∈ D, ab ≠ cd → ab.1 ≠ cd.1 ∧ ab.1 ≠ cd.2 ∧ ab.2 ≠ cd.1 ∧ ab.2 ≠ cd.2) →
    (∀ k < 12, mask.testBit k = true ∨ ∃ ab ∈ D, ab.1 = k ∨ ab.2 = k) →
    ∃ t ∈ genTilings m mask, t.toFinset = D
  | 0, mask, D, hcard, _, hbound, _, _, hcov => by
    have hD : D = ∅ := Finset.card_eq_zero.mp hcard
    subst hD
    have hm : mask = 4095 := (mask_eq_4095_iff mask hbound).mpr fun k hk => by
      simpa using hcov k hk
    simp [genTilings, hm]
  | m + 1, mask, D, hcard, hvalid, hbound, hdisjM, hdisjD, hcov => by
    have hne4095 : mask ≠ 4095 := by
      intro hm
      obtain ⟨ab, hab⟩ := Finset.card_pos.mp (by omega : 0 < D.card)
      have ha1 := (allDominoCodes_cases ab (hvalid ab hab)).1
      have ht := (mask_eq_4095_iff mask hbound).mp hm ab.1 ha1
      have hf := (hdisjM ab hab).1
      rw [ht] at hf; exact Bool.noConfusion hf
    have hex_uncov : ∃ k ∈ List.range 12, ((mask &&& (1 <<< k)) == 0) = true := by
      obtain ⟨ab, hab⟩ := Finset.card_pos.mp (by omega : 0 < D.card)
      have ha1 := (allDominoCodes_cases ab (hvalid ab hab)).1
      exact ⟨ab.1, List.mem_range.mpr ha1, (mask_bit_iff mask ab.1).mpr (hdisjM ab hab).1⟩
    rcases Option.isSome_iff_exists.mp (List.find?_isSome.mpr hex_uncov) with ⟨k, hk_find⟩
    have hk_mem : k ∈ List.range 12 := List.mem_of_find?_eq_some hk_find
    have hk_lt : k < 12 := List.mem_range.mp hk_mem
    have hk_zero : ((mask &&& (1 <<< k)) == 0) = true :=
      List.find?_some (p := fun x => (mask &&& (1 <<< x)) == 0) hk_find
    have hk_false : mask.testBit k = false := (mask_bit_iff mask k).mp hk_zero
    have hk_min : ∀ j < k, mask.testBit j = true := by
      intro j hjk
      have hfalse := List.find?_eq_some_iff_append.mp hk_find
      rcases hfalse with ⟨_, as, bs, heq, hnone⟩
      have hj_in_as : j ∈ as := by
        have has_len : as.length = k := by
          have := congr_arg (fun l => l[as.length]?) heq
          simp only [List.getElem?_append_right (le_refl _), Nat.sub_self, List.getElem?_cons_zero] at this
          have hlt : as.length < 12 := by
            have := congr_arg List.length heq; simp at this; omega
          rw [List.getElem?_eq_getElem (by simp; omega), List.getElem_range] at this
          exact Option.some.inj this
        have hjq : (as ++ k :: bs)[j]? = some j := by
          rw [← heq, List.getElem?_eq_getElem (by simp; omega), List.getElem_range]
        rw [List.getElem?_append_left (by omega), List.getElem?_eq_getElem (by omega)] at hjq
        exact (Option.some.inj hjq) ▸ List.getElem_mem (by omega : j < as.length)
      have hnb : ((mask &&& (1 <<< j)) == 0) = false := by
        cases hb : ((mask &&& (1 <<< j)) == 0)
        · rfl
        · have hn := hnone j hj_in_as; simp [hb] at hn
      cases htb : mask.testBit j
      · have := (mask_bit_iff mask j).mpr htb
        rw [hnb] at this; exact Bool.noConfusion this
      · rfl
    have ⟨ab, habD, habk⟩ : ∃ ab ∈ D, ab.1 = k ∨ ab.2 = k := by
      rcases hcov k hk_lt with ht | hex
      · rw [hk_false] at ht; exact Bool.noConfusion ht
      · exact hex
    have hcase := allDominoCodes_cases ab (hvalid ab habD)
    have hab1 : ab.1 = k := by
      rcases habk with h1 | h2
      · exact h1
      · exfalso
        have ht := hk_min ab.1 (by omega)
        have hf := (hdisjM ab habD).1
        rw [ht] at hf; exact Bool.noConfusion hf
    have hstep : (ab = (k, k + 1) ∧ k % 4 < 3) ∨ (ab = (k, k + 4) ∧ k / 4 < 2) := by
      rcases hcase.2.2.2 with ⟨h2, hc⟩ | ⟨h2, hr⟩
      · left; exact ⟨Prod.ext hab1 (by omega), by omega⟩
      · right; exact ⟨Prod.ext hab1 (by omega), by omega⟩
    have hrec : ∃ t ∈ genTilings m (mask ||| bitOf ab), t.toFinset = D.erase ab := by
      apply genTilings_complete m (mask ||| bitOf ab) (D.erase ab)
      · rw [Finset.card_erase_of_mem habD]; omega
      · intro cd hcd; exact hvalid cd (Finset.mem_of_mem_erase hcd)
      · intro i hi
        rw [Nat.testBit_or, hbound i hi, testBit_bitOf]
        simp [show i ≠ ab.1 by omega, show i ≠ ab.2 by omega]
      · intro cd hcd
        have hne_cd : cd ≠ ab := (Finset.mem_erase.mp hcd).1
        have hcdD : cd ∈ D := (Finset.mem_erase.mp hcd).2
        have hd := hdisjD cd hcdD ab habD hne_cd
        have hm := hdisjM cd hcdD
        constructor <;> rw [Nat.testBit_or, testBit_bitOf]
        · simp [hm.1, hd.1, hd.2.1]
        · simp [hm.2, hd.2.2.1, hd.2.2.2]
      · intro cd hcd ef hef hne
        exact hdisjD cd (Finset.mem_of_mem_erase hcd) ef (Finset.mem_of_mem_erase hef) hne
      · intro j hj
        by_cases hja : j = ab.1 ∨ j = ab.2
        · left; rw [Nat.testBit_or, testBit_bitOf]
          rcases hja with rfl | rfl <;> simp
        · rcases hcov j hj with ht | ⟨cd, hcdD, hcdj⟩
          · left; simp [Nat.testBit_or, ht]
          · right
            have hne_cd : cd ≠ ab := by
              rintro rfl; exact hja (hcdj.imp Eq.symm Eq.symm)
            exact ⟨cd, Finset.mem_erase.mpr ⟨hne_cd, hcdD⟩, hcdj⟩
    rcases hrec with ⟨t, ht_mem, ht_set⟩
    refine ⟨ab :: t, ?_, ?_⟩
    · simp only [genTilings, beq_eq_false_iff_ne.mpr hne4095, Bool.false_eq_true, ↓reduceIte,
        hk_find, List.mem_append]
      rcases hstep with ⟨hab_eq, hc⟩ | ⟨hab_eq, hr⟩
      · left
        have h2f : mask.testBit (k + 1) = false := by
          have := (hdisjM ab habD).2; simpa [hab_eq] using this
        have h2z : ((mask &&& (1 <<< (k + 1))) == 0) = true :=
          (mask_bit_iff mask (k + 1)).mpr h2f
        have hcond : (decide (k % 4 < 3) && ((mask &&& (1 <<< (k + 1))) == 0)) = true := by
          simp [hc, h2z]
        rw [if_pos hcond, List.mem_map]
        exact ⟨t, by rwa [← hab_eq], by rw [hab_eq]⟩
      · right
        have h2f : mask.testBit (k + 4) = false := by
          have := (hdisjM ab habD).2; simpa [hab_eq] using this
        have h2z : ((mask &&& (1 <<< (k + 4))) == 0) = true :=
          (mask_bit_iff mask (k + 4)).mpr h2f
        have hcond : (decide (k / 4 < 2) && ((mask &&& (1 <<< (k + 4))) == 0)) = true := by
          simp [hr, h2z]
        rw [if_pos hcond, List.mem_map]
        exact ⟨t, by rwa [← hab_eq], by rw [hab_eq]⟩
    · simp [List.toFinset_cons, ht_set, Finset.insert_erase habD]

theorem brualdi_ch1_5 : Fintype.card (PerfectCover 3 2) = ((11) : ℕ) := by
  classical
  let target : Finset (Finset (ℕ × ℕ)) := (tilingList.map List.toFinset).toFinset
  have htarget_card : target.card = 11 := by
    rw [List.toFinset_card_of_nodup tilingList_nodup_finset, List.length_map, tilingList_length]
  have hbij : (Finset.univ : Finset (PerfectCover 3 2)).card = target.card := by
    refine Finset.card_bij (fun pc _ => pc.d_set.image dominoToCode) ?_ ?_ ?_
    · intro pc _
      dsimp only
      have hinj_dom : Set.InjOn dominoToCode (pc.d_set : Set (Domino 3 2)) :=
        fun _ _ _ _ heq => domino_eq_of_code heq
      have hcardD : (pc.d_set.image dominoToCode).card = 6 := by
        rw [Finset.card_image_of_injOn hinj_dom, pc.d_card]
      have hpw : ∀ d1 ∈ pc.d_set, ∀ d2 ∈ pc.d_set, d1 ≠ d2 → Disjoint d1.carrier d2.carrier := by
        intro d1 hd1 d2 hd2 hne
        rw [Finset.disjoint_left]
        intro p hp1 hp2
        let rest := (pc.d_set.erase d1).erase d2
        have hd2_er : d2 ∈ pc.d_set.erase d1 := Finset.mem_erase.mpr ⟨hne.symm, hd2⟩
        have hrest_card : rest.card = 4 := by
          simp only [rest, Finset.card_erase_of_mem hd2_er, Finset.card_erase_of_mem hd1, pc.d_card]
        have hsub : (Finset.univ : Finset (Fin 3 × Fin 4)) ⊆
            (d1.carrier ∪ d2.carrier) ∪ rest.biUnion Domino.carrier := by
          intro q _
          rcases pc.covers q with ⟨d, hd, hqd⟩
          by_cases hq1 : d = d1
          · subst hq1; exact Finset.mem_union_left _ (Finset.mem_union_left _ hqd)
          · by_cases hq2 : d = d2
            · subst hq2; exact Finset.mem_union_left _ (Finset.mem_union_right _ hqd)
            · refine Finset.mem_union_right _ (Finset.mem_biUnion.mpr ⟨d, ?_, hqd⟩)
              exact Finset.mem_erase.mpr ⟨hq2, Finset.mem_erase.mpr ⟨hq1, hd⟩⟩
        have h12 : 12 ≤ (d1.carrier ∪ d2.carrier).card + (rest.biUnion Domino.carrier).card := by
          have := Finset.card_le_card hsub
          have hu : (Finset.univ : Finset (Fin 3 × Fin 4)).card = 12 := by decide
          rw [hu] at this
          exact le_trans this (Finset.card_union_le _ _)
        have hinter : 1 ≤ (d1.carrier ∩ d2.carrier).card :=
          Finset.card_pos.mpr ⟨p, Finset.mem_inter.mpr ⟨hp1, hp2⟩⟩
        have hun : (d1.carrier ∪ d2.carrier).card ≤ 3 := by
          have := Finset.card_union_add_card_inter d1.carrier d2.carrier
          rw [d1.card, d2.card] at this
          omega
        have hrb : (rest.biUnion Domino.carrier).card ≤ 8 := by
          calc (rest.biUnion Domino.carrier).card
              ≤ ∑ d ∈ rest, d.carrier.card := Finset.card_biUnion_le
            _ = ∑ _d ∈ rest, 2 := Finset.sum_congr rfl (fun d _ => d.card)
            _ = 8 := by rw [Finset.sum_const, hrest_card]; decide
        omega
      have hcomp := genTilings_complete 6 0 (pc.d_set.image dominoToCode) hcardD
        (fun ab hab => by
          rcases Finset.mem_image.mp hab with ⟨d, _, rfl⟩
          exact (dominoToCode_spec d).1)
        (fun i _ => Nat.zero_testBit i)
        (fun ab _ => ⟨Nat.zero_testBit _, Nat.zero_testBit _⟩)
        (fun ab hab cd hcd hne => by
          rcases Finset.mem_image.mp hab with ⟨d1, hd1, rfl⟩
          rcases Finset.mem_image.mp hcd with ⟨d2, hd2, rfl⟩
          have hdne : d1 ≠ d2 := fun h => hne (congr_arg dominoToCode h)
          have hdisj := hpw d1 hd1 d2 hd2 hdne
          have h1s := dominoToCode_spec d1
          have h2s := dominoToCode_spec d2
          have hc1 := allDominoCodes_cases _ h1s.1
          have hc2 := allDominoCodes_cases _ h2s.1
          have hm1a : cellPair (dominoToCode d1).1 hc1.1 ∈ d1.carrier := by
            rw [← h1s.2]; simp [codeToPairSet, hc1.1, hc1.2.1]
          have hm1b : cellPair (dominoToCode d1).2 hc1.2.1 ∈ d1.carrier := by
            rw [← h1s.2]; simp [codeToPairSet, hc1.1, hc1.2.1]
          have hm2a : cellPair (dominoToCode d2).1 hc2.1 ∈ d2.carrier := by
            rw [← h2s.2]; simp [codeToPairSet, hc2.1, hc2.2.1]
          have hm2b : cellPair (dominoToCode d2).2 hc2.2.1 ∈ d2.carrier := by
            rw [← h2s.2]; simp [codeToPairSet, hc2.1, hc2.2.1]
          rw [Finset.disjoint_left] at hdisj
          refine ⟨fun h => hdisj hm1a (by convert hm2a using 1; simp [cellPair, h]),
                  fun h => hdisj hm1a (by convert hm2b using 1; simp [cellPair, h]),
                  fun h => hdisj hm1b (by convert hm2a using 1; simp [cellPair, h]),
                  fun h => hdisj hm1b (by convert hm2b using 1; simp [cellPair, h])⟩)
        (fun k hk => by
          right
          rcases pc.covers (cellPair k hk) with ⟨d, hd, hmem⟩
          refine ⟨dominoToCode d, Finset.mem_image_of_mem _ hd, ?_⟩
          have hs := dominoToCode_spec d
          have hc := allDominoCodes_cases _ hs.1
          rw [← hs.2] at hmem
          simp only [codeToPairSet, hc.1, hc.2.1, and_self, dite_true, Finset.mem_insert,
            Finset.mem_singleton] at hmem
          rcases hmem with h1 | h2
          · left; have := congr_arg pairCell h1; rw [pairCell_cellPair, pairCell_cellPair] at this; exact this.symm
          · right; have := congr_arg pairCell h2; rw [pairCell_cellPair, pairCell_cellPair] at this; exact this.symm)
      rcases hcomp with ⟨t, ht_mem, ht_set⟩
      rw [← ht_set]
      exact List.mem_toFinset.mpr (List.mem_map_of_mem ht_mem)
    · intro pc1 _ pc2 _ heq
      dsimp only at heq
      cases pc1 with | mk s1 _ _ =>
      cases pc2 with | mk s2 _ _ =>
      simp only [PerfectCover.mk.injEq]
      ext d
      constructor
      · intro hd
        have : dominoToCode d ∈ s2.image dominoToCode := heq ▸ Finset.mem_image_of_mem _ hd
        rcases Finset.mem_image.mp this with ⟨d2, hd2, hd_eq⟩
        rwa [← domino_eq_of_code hd_eq]
      · intro hd
        have : dominoToCode d ∈ s1.image dominoToCode := heq.symm ▸ Finset.mem_image_of_mem _ hd
        rcases Finset.mem_image.mp this with ⟨d1, hd1, hd_eq⟩
        rwa [← domino_eq_of_code hd_eq]
    · intro S hS
      rcases List.mem_map.mp (List.mem_toFinset.mp hS) with ⟨t, ht_mem, rfl⟩
      have hv := List.all_eq_true.mp tilingList_valid t ht_mem
      simp only [isValidTiling, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq,
        List.all_eq_true, List.any_eq_true, Bool.or_eq_true, isValidCode] at hv
      rcases hv with ⟨⟨⟨hlen, hnodup⟩, hall⟩, hcov⟩
      let mkDom : (ab : ℕ × ℕ) → ab ∈ t.toFinset → Domino 3 2 := fun ab hab =>
        have hmem : ab ∈ allDominoCodes := hall ab (List.mem_toFinset.mp hab)
        ⟨codeToPairSet ab, (codeToDomino_props ab hmem).1, (codeToDomino_props ab hmem).2⟩
      let dset : Finset (Domino 3 2) := t.toFinset.attach.image fun x => mkDom x.1 x.2
      have hmk_inj : Function.Injective (fun x : {ab // ab ∈ t.toFinset} => mkDom x.1 x.2) := by
        intro x y hxy
        have hc : codeToPairSet x.1 = codeToPairSet y.1 := congr_arg Domino.carrier hxy
        exact Subtype.ext (codeToPairSet_inj x.1 (hall x.1 (List.mem_toFinset.mp x.2))
          y.1 (hall y.1 (List.mem_toFinset.mp y.2)) hc)
      have hdcard : dset.card = 3 * 2 := by
        rw [Finset.card_image_of_injective _ hmk_inj, Finset.card_attach,
          List.toFinset_card_of_nodup hnodup, hlen]
      have hdcov : ∀ p : Fin 3 × Fin 4, ∃ d ∈ dset, p ∈ d.carrier := by
        intro p
        rcases hcov (pairCell p) (List.mem_range.mpr (pairCell_lt p)) with ⟨ab, hab_t, hp_ab⟩
        have hab_fs : ab ∈ t.toFinset := List.mem_toFinset.mpr hab_t
        have hvalid_ab := hall ab hab_t
        have hc := allDominoCodes_cases ab hvalid_ab
        refine ⟨mkDom ab hab_fs, Finset.mem_image_of_mem _ (Finset.mem_attach _ ⟨ab, hab_fs⟩), ?_⟩
        simp only [mkDom, codeToPairSet, hc.1, hc.2.1, and_self, dite_true, Finset.mem_insert,
          Finset.mem_singleton]
        rcases hp_ab with h1 | h2
        · left; rw [← cellPair_pairCell p]; congr 1; exact h1.symm
        · right; rw [← cellPair_pairCell p]; congr 1; exact h2.symm
      refine ⟨⟨dset, hdcard, hdcov⟩, Finset.mem_univ _, ?_⟩
      dsimp only
      ext ab
      constructor
      · intro hab
        rcases Finset.mem_image.mp hab with ⟨d, hd, rfl⟩
        rcases Finset.mem_image.mp hd with ⟨⟨cd, hcd⟩, _, rfl⟩
        have heq : dominoToCode (mkDom cd hcd) = cd :=
          codeToPairSet_inj _ (dominoToCode_spec _).1 cd (hall cd (List.mem_toFinset.mp hcd))
            (dominoToCode_spec _).2
        rwa [heq]
      · intro hab
        have hmem_d : mkDom ab hab ∈ dset :=
          Finset.mem_image_of_mem _ (Finset.mem_attach _ ⟨ab, hab⟩)
        have heq : dominoToCode (mkDom ab hab) = ab :=
          codeToPairSet_inj _ (dominoToCode_spec _).1 ab (hall ab (List.mem_toFinset.mp hab))
            (dominoToCode_spec _).2
        rw [← heq]
        exact Finset.mem_image_of_mem _ hmem_d
  rw [← Finset.card_univ, hbij, htarget_card]
