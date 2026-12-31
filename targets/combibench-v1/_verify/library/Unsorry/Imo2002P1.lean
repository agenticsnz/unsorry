import Mathlib

open Finset
def S (n : ℕ) : Finset (Fin n × Fin n) :=
  { (h, k) | h + k < n }
structure Coloring (n : ℕ) where
  is_red: S n → Bool
  coloring_condition: ∀ hk hk' : S n,
    match hk.val, hk'.val with
    | (h, k), (h', k') => is_red hk ∧ h' ≤ h ∧ k' ≤ k → is_red hk'
def is_type_1 {n : ℕ} (c : Coloring n) (subset: Finset (S n)) : Bool :=
  let blueElements := subset.filter (λ x => ¬ c.is_red x)
  let firstMembersOfBlueElements : Finset (Fin n) := blueElements.image (λ x : S n => x.val.1)
  firstMembersOfBlueElements.card = n
def is_type_2 {n : ℕ} (c : Coloring n) (subset: Finset (S n)) : Bool :=
  let blueElements := subset.filter (λ x => ¬ c.is_red x)
  let secondMembersOfBlueElements : Finset (Fin n) := blueElements.image (λ x : S n => x.val.2)
  secondMembersOfBlueElements.card = n

private lemma mem_S_iff {n : ℕ} (p : Fin n × Fin n) : p ∈ S n ↔ p.1.val + p.2.val < n := by
  rcases p with ⟨h, k⟩
  simp [S]

private lemma coloring_mono {n : ℕ} (c : Coloring n) {hk hk' : S n}
    (hred : c.is_red hk = true) (h1 : hk'.val.1 ≤ hk.val.1) (h2 : hk'.val.2 ≤ hk.val.2) :
    c.is_red hk' = true := by
  have hc := c.coloring_condition hk hk'
  rcases hk with ⟨⟨h, k⟩, hm⟩
  rcases hk' with ⟨⟨h', k'⟩, hm'⟩
  exact hc ⟨hred, h1, h2⟩

private def redSet {n : ℕ} (c : Coloring n) : Finset (S n) :=
  Finset.univ.filter (fun x => c.is_red x = true)

private def blueSet {n : ℕ} (c : Coloring n) : Finset (S n) :=
  Finset.univ.filter (fun x => c.is_red x = false)

private def blueRow {n : ℕ} (c : Coloring n) (h : Fin n) : Finset (S n) :=
  (blueSet c).filter (fun x => x.val.1 = h)

private def blueCol {n : ℕ} (c : Coloring n) (k : Fin n) : Finset (S n) :=
  (blueSet c).filter (fun x => x.val.2 = k)

private lemma blueRow_multiset_eq_blueCol_multiset (n : ℕ) :
    ∀ (m : ℕ) (c : Coloring n), (redSet c).card = m →
      (Finset.univ : Finset (Fin n)).val.map (fun h => (blueRow c h).card) =
      (Finset.univ : Finset (Fin n)).val.map (fun k => (blueCol c k).card) := by
  intro m
  induction m with
  | zero =>
    intro c hcard
    have hall_blue : ∀ x : S n, c.is_red x = false := by
      intro x
      cases hx : c.is_red x with
      | false => rfl
      | true =>
        have hmem : x ∈ redSet c := by simp [redSet, hx]
        have hpos : 0 < (redSet c).card := Finset.card_pos.mpr ⟨x, hmem⟩
        omega
    have hrc : ∀ h : Fin n, (blueRow c h).card = (blueCol c h).card := by
      intro h
      refine Finset.card_bij
        (fun x _ => (⟨(x.val.2, x.val.1), (mem_S_iff _).mpr (by
          have hx := (mem_S_iff x.val).mp x.property
          dsimp only
          omega)⟩ : S n)) ?_ ?_ ?_
      · intro x hx
        simp only [blueRow, blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and] at hx ⊢
        exact ⟨hall_blue _, hx.2⟩
      · intro x₁ _ x₂ _ hEq
        apply Subtype.ext
        have h1 : x₁.val.2 = x₂.val.2 := congrArg (fun z : S n => z.val.1) hEq
        have h2 : x₁.val.1 = x₂.val.1 := congrArg (fun z : S n => z.val.2) hEq
        exact Prod.ext h2 h1
      · intro y hy
        simp only [blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and] at hy
        let x : S n := ⟨(y.val.2, y.val.1), (mem_S_iff _).mpr (by
          have hy' := (mem_S_iff y.val).mp y.property
          dsimp only
          omega)⟩
        refine ⟨x, ?_, ?_⟩
        · simp only [blueRow, blueSet, Finset.mem_filter, Finset.mem_univ, true_and, x]
          exact ⟨hall_blue _, hy.2⟩
        · apply Subtype.ext
          exact Prod.ext rfl rfl
    exact Multiset.map_congr rfl fun h _ => hrc h
  | succ m ih =>
    intro c hcard
    have hne : (redSet c).Nonempty := Finset.card_pos.mp (by omega)
    obtain ⟨x₀, hx₀_mem, hx₀_max⟩ :=
      Finset.exists_max_image (redSet c) (fun x : S n => x.val.1.val + x.val.2.val) hne
    have hx₀_red : c.is_red x₀ = true := (Finset.mem_filter.mp hx₀_mem).2
    let h₀ : Fin n := x₀.val.1
    let k₀ : Fin n := x₀.val.2
    have hrow_col_eq : (blueRow c h₀).card = (blueCol c k₀).card := by
      have hrow_gt : ∀ x ∈ blueRow c h₀, k₀.val < x.val.2.val := by
        intro x hx
        simp only [blueRow, blueSet, Finset.mem_filter, Finset.mem_univ, true_and] at hx
        by_contra hle
        push_neg at hle
        have hred : c.is_red x = true :=
          coloring_mono c hx₀_red (le_of_eq hx.2) hle
        rw [hred] at hx
        exact Bool.false_ne_true hx.1.symm
      have hcol_gt : ∀ y ∈ blueCol c k₀, h₀.val < y.val.1.val := by
        intro y hy
        simp only [blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and] at hy
        by_contra hle
        push_neg at hle
        have hred : c.is_red y = true :=
          coloring_mono c hx₀_red hle (le_of_eq hy.2)
        rw [hred] at hy
        exact Bool.false_ne_true hy.1.symm
      refine Finset.card_bij
        (fun x hx =>
          have hxlt := (mem_S_iff x.val).mp x.property
          have hxh : x.val.1 = h₀ := (Finset.mem_filter.mp hx).2
          have hxk : k₀.val < x.val.2.val := hrow_gt x hx
          (⟨(⟨h₀.val + (x.val.2.val - k₀.val), by rw [hxh] at hxlt; omega⟩, k₀),
            (mem_S_iff _).mpr (by dsimp only; rw [hxh] at hxlt; omega)⟩ : S n))
        ?_ ?_ ?_
      · intro x hx
        have hxk : k₀.val < x.val.2.val := hrow_gt x hx
        simp only [blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and]
        refine ⟨?_, trivial⟩
        set y : S n :=
          ⟨(⟨h₀.val + (x.val.2.val - k₀.val), by
              have hxlt := (mem_S_iff x.val).mp x.property
              have hxh : x.val.1 = h₀ := (Finset.mem_filter.mp hx).2
              rw [hxh] at hxlt; omega⟩, k₀),
            (mem_S_iff _).mpr (by
              have hxlt := (mem_S_iff x.val).mp x.property
              have hxh : x.val.1 = h₀ := (Finset.mem_filter.mp hx).2
              dsimp only; rw [hxh] at hxlt; omega)⟩
        cases hred : c.is_red y with
        | false => rfl
        | true =>
          exfalso
          have hmem : y ∈ redSet c := by simp [redSet, hred]
          have hle := hx₀_max y hmem
          dsimp only [y] at hle
          omega
      · intro x₁ hx₁ x₂ hx₂ hEq
        have hx₁h : x₁.val.1 = h₀ := (Finset.mem_filter.mp hx₁).2
        have hx₂h : x₂.val.1 = h₀ := (Finset.mem_filter.mp hx₂).2
        have hx₁k : k₀.val < x₁.val.2.val := hrow_gt x₁ hx₁
        have hx₂k : k₀.val < x₂.val.2.val := hrow_gt x₂ hx₂
        have hval : h₀.val + (x₁.val.2.val - k₀.val) = h₀.val + (x₂.val.2.val - k₀.val) :=
          congrArg (fun z : S n => z.val.1.val) hEq
        apply Subtype.ext
        apply Prod.ext
        · rw [hx₁h, hx₂h]
        · apply Fin.ext
          omega
      · intro y hy
        have hylt := (mem_S_iff y.val).mp y.property
        have hyk : y.val.2 = k₀ := (Finset.mem_filter.mp hy).2
        have hyh : h₀.val < y.val.1.val := hcol_gt y hy
        let x : S n :=
          ⟨(h₀, ⟨k₀.val + (y.val.1.val - h₀.val), by rw [hyk] at hylt; omega⟩),
            (mem_S_iff _).mpr (by dsimp only; rw [hyk] at hylt; omega)⟩
        have hx_mem : x ∈ blueRow c h₀ := by
          simp only [blueRow, blueSet, Finset.mem_filter, Finset.mem_univ, true_and]
          refine ⟨?_, rfl⟩
          cases hred : c.is_red x with
          | false => rfl
          | true =>
            exfalso
            have hmem : x ∈ redSet c := by simp [redSet, hred]
            have hle := hx₀_max x hmem
            dsimp only [x] at hle
            omega
        refine ⟨x, hx_mem, ?_⟩
        apply Subtype.ext
        apply Prod.ext
        · apply Fin.ext
          dsimp only [x]
          omega
        · exact hyk.symm
    let c' : Coloring n :=
      { is_red := fun x => if x = x₀ then false else c.is_red x
        coloring_condition := by
          intro hk hk'
          rcases hk with ⟨⟨h, k⟩, hm⟩
          rcases hk' with ⟨⟨h', k'⟩, hm'⟩
          rintro ⟨hred, hh, hk_le⟩
          have hne0 : (⟨(h, k), hm⟩ : S n) ≠ x₀ := by
            intro heq
            rw [if_pos heq] at hred
            exact Bool.false_ne_true hred
          rw [if_neg hne0] at hred
          have hred' : c.is_red ⟨(h', k'), hm'⟩ = true :=
            coloring_mono c hred hh hk_le
          have hne0' : (⟨(h', k'), hm'⟩ : S n) ≠ x₀ := by
            intro heq
            have hmem : (⟨(h, k), hm⟩ : S n) ∈ redSet c := by simp [redSet, hred]
            have hmax := hx₀_max ⟨(h, k), hm⟩ hmem
            have hh' : h₀ = h' := congrArg (fun z : S n => z.val.1) heq.symm
            have hk' : k₀ = k' := congrArg (fun z : S n => z.val.2) heq.symm
            have hh_le : h₀.val ≤ h.val := by rw [hh']; exact hh
            have hk_le' : k₀.val ≤ k.val := by rw [hk']; exact hk_le
            have hsum_le : h.val + k.val ≤ h₀.val + k₀.val := hmax
            apply hne0
            apply Subtype.ext
            apply Prod.ext
            · apply Fin.ext; change h.val = h₀.val; omega
            · apply Fin.ext; change k.val = k₀.val; omega
          rw [if_neg hne0']
          exact hred' }
    have hred_c' : redSet c' = (redSet c).erase x₀ := by
      ext x
      simp only [redSet, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_erase, c']
      by_cases hx : x = x₀
      · simp [hx]
      · simp [hx]
    have hcard_c' : (redSet c').card = m := by
      rw [hred_c', Finset.card_erase_of_mem hx₀_mem, hcard]
      omega
    have ih_eq := ih c' hcard_c'
    have hrow_h0 : (blueRow c' h₀).card = (blueRow c h₀).card + 1 := by
      have hsub : blueRow c' h₀ = insert x₀ (blueRow c h₀) := by
        ext x
        simp only [blueRow, blueSet, Finset.mem_filter, Finset.mem_univ, true_and,
          Finset.mem_insert, c']
        by_cases hx : x = x₀
        · subst hx
          simp [h₀]
        · simp [hx]
      have hnot : x₀ ∉ blueRow c h₀ := by
        simp [blueRow, blueSet, hx₀_red]
      rw [hsub, Finset.card_insert_of_notMem hnot]
    have hcol_k0 : (blueCol c' k₀).card = (blueCol c k₀).card + 1 := by
      have hsub : blueCol c' k₀ = insert x₀ (blueCol c k₀) := by
        ext x
        simp only [blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and,
          Finset.mem_insert, c']
        by_cases hx : x = x₀
        · subst hx
          simp [k₀]
        · simp [hx]
      have hnot : x₀ ∉ blueCol c k₀ := by
        simp [blueCol, blueSet, hx₀_red]
      rw [hsub, Finset.card_insert_of_notMem hnot]
    have hrow_other : ∀ h ∈ (Finset.univ : Finset (Fin n)).erase h₀,
        (blueRow c' h).card = (blueRow c h).card := by
      intro h hh
      have hne_h : h ≠ h₀ := (Finset.mem_erase.mp hh).1
      congr 1
      ext x
      simp only [blueRow, blueSet, Finset.mem_filter, Finset.mem_univ, true_and, c']
      by_cases hx : x = x₀
      · subst hx
        simp [h₀, hne_h.symm]
      · simp [hx]
    have hcol_other : ∀ k ∈ (Finset.univ : Finset (Fin n)).erase k₀,
        (blueCol c' k).card = (blueCol c k).card := by
      intro k hk
      have hne_k : k ≠ k₀ := (Finset.mem_erase.mp hk).1
      congr 1
      ext x
      simp only [blueCol, blueSet, Finset.mem_filter, Finset.mem_univ, true_and, c']
      by_cases hx : x = x₀
      · subst hx
        simp [k₀, hne_k.symm]
      · simp [hx]
    have hcons_r : h₀ ::ₘ ((Finset.univ : Finset (Fin n)).erase h₀).val =
        (Finset.univ : Finset (Fin n)).val := by
      rw [Finset.erase_val]
      exact Multiset.cons_erase (Finset.mem_univ h₀)
    have hcons_c : k₀ ::ₘ ((Finset.univ : Finset (Fin n)).erase k₀).val =
        (Finset.univ : Finset (Fin n)).val := by
      rw [Finset.erase_val]
      exact Multiset.cons_erase (Finset.mem_univ k₀)
    have hL' : (Finset.univ : Finset (Fin n)).val.map (fun h => (blueRow c' h).card) =
        ((blueRow c h₀).card + 1) ::ₘ
          ((Finset.univ : Finset (Fin n)).erase h₀).val.map (fun h => (blueRow c h).card) := by
      rw [← hcons_r, Multiset.map_cons, hrow_h0]
      congr 1
      exact Multiset.map_congr rfl fun h hh => hrow_other h hh
    have hR' : (Finset.univ : Finset (Fin n)).val.map (fun k => (blueCol c' k).card) =
        ((blueCol c k₀).card + 1) ::ₘ
          ((Finset.univ : Finset (Fin n)).erase k₀).val.map (fun k => (blueCol c k).card) := by
      rw [← hcons_c, Multiset.map_cons, hcol_k0]
      congr 1
      exact Multiset.map_congr rfl fun k hk => hcol_other k hk
    rw [hL', hR', hrow_col_eq] at ih_eq
    have htail :
        ((Finset.univ : Finset (Fin n)).erase h₀).val.map (fun h => (blueRow c h).card) =
        ((Finset.univ : Finset (Fin n)).erase k₀).val.map (fun k => (blueCol c k).card) :=
      (Multiset.cons_inj_right ((blueCol c k₀).card + 1)).mp ih_eq
    conv_lhs => rw [← hcons_r]
    conv_rhs => rw [← hcons_c]
    rw [Multiset.map_cons, Multiset.map_cons, hrow_col_eq, htail]

private lemma card_subsets_covering_proj {n : ℕ} (c : Coloring n) (proj : S n → Fin n) :
    (Finset.univ.filter (fun s : Finset (S n) =>
      ((s.filter (fun x => ¬ c.is_red x)).image proj).card = n)).card =
    2 ^ (redSet c).card * ∏ i : Fin n, (2 ^ ((blueSet c).filter (fun x => proj x = i)).card - 1) := by
  let R := redSet c
  let B := blueSet c
  let Bi : Fin n → Finset (S n) := fun i => B.filter (fun x => proj x = i)
  have hiff : ∀ s : Finset (S n),
      ((s.filter (fun x => ¬ c.is_red x)).image proj).card = n ↔
      ∀ i : Fin n, (s ∩ Bi i).Nonempty := by
    intro s
    constructor
    · intro hcard i
      have huniv : (s.filter (fun x => ¬ c.is_red x)).image proj = Finset.univ :=
        Finset.eq_univ_of_card _ (by simpa [Fintype.card_fin] using hcard)
      have hi : i ∈ (s.filter (fun x => ¬ c.is_red x)).image proj := by
        rw [huniv]
        exact Finset.mem_univ i
      obtain ⟨x, hx, hpx⟩ := Finset.mem_image.mp hi
      refine ⟨x, Finset.mem_inter.mpr ⟨(Finset.mem_filter.mp hx).1, ?_⟩⟩
      have hxblue : c.is_red x = false := Bool.eq_false_iff.mpr (Finset.mem_filter.mp hx).2
      simp [Bi, B, blueSet, hxblue, hpx]
    · intro hne
      have huniv : (s.filter (fun x => ¬ c.is_red x)).image proj = Finset.univ := by
        apply Finset.eq_univ_iff_forall.mpr
        intro i
        obtain ⟨x, hx⟩ := hne i
        rcases Finset.mem_inter.mp hx with ⟨hxs, hxBi⟩
        simp only [Bi, B, blueSet, Finset.mem_filter, Finset.mem_univ, true_and] at hxBi
        exact Finset.mem_image.mpr ⟨x, Finset.mem_filter.mpr ⟨hxs, by simp [hxBi.1]⟩, hxBi.2⟩
      rw [huniv, Finset.card_univ, Fintype.card_fin]
  have hfilt : Finset.univ.filter (fun s : Finset (S n) =>
      ((s.filter (fun x => ¬ c.is_red x)).image proj).card = n) =
      Finset.univ.filter (fun s : Finset (S n) => ∀ i : Fin n, (s ∩ Bi i).Nonempty) := by
    ext s
    simp only [Finset.mem_filter, Finset.mem_univ, true_and]
    exact hiff s
  rw [hfilt, ← Fintype.card_subtype]
  let equiv : {s : Finset (S n) // ∀ i : Fin n, (s ∩ Bi i).Nonempty} ≃
      {t : Finset (S n) // t ∈ R.powerset} ×
      (∀ i : Fin n, {u : Finset (S n) // u ∈ (Bi i).powerset.erase ∅}) :=
    { toFun := fun ⟨s, hs⟩ =>
        (⟨s ∩ R, Finset.mem_powerset.mpr Finset.inter_subset_right⟩,
         fun i => ⟨s ∩ Bi i, Finset.mem_erase.mpr
           ⟨(hs i).ne_empty, Finset.mem_powerset.mpr Finset.inter_subset_right⟩⟩)
      invFun := fun ⟨⟨t, ht⟩, u⟩ =>
        ⟨t ∪ Finset.univ.biUnion (fun i => (u i).val), by
          intro i
          have hu_ne : ((u i).val).Nonempty :=
            Finset.nonempty_iff_ne_empty.mpr (Finset.mem_erase.mp (u i).property).1
          have hu_sub : (u i).val ⊆ Bi i :=
            Finset.mem_powerset.mp (Finset.mem_erase.mp (u i).property).2
          obtain ⟨x, hx⟩ := hu_ne
          refine ⟨x, Finset.mem_inter.mpr ⟨Finset.mem_union_right _ ?_, hu_sub hx⟩⟩
          exact Finset.mem_biUnion.mpr ⟨i, Finset.mem_univ i, hx⟩⟩
      left_inv := fun ⟨s, _⟩ => by
        apply Subtype.ext
        ext x
        simp only [Finset.mem_union, Finset.mem_inter, Finset.mem_biUnion, Finset.mem_univ,
          true_and]
        constructor
        · rintro (⟨hxs, _⟩ | ⟨_, hxs, _⟩) <;> exact hxs
        · intro hxs
          cases hred : c.is_red x with
          | true =>
            left
            exact ⟨hxs, by simp [R, redSet, hred]⟩
          | false =>
            right
            exact ⟨proj x, hxs, by simp [Bi, B, blueSet, hred]⟩
      right_inv := fun ⟨⟨t, ht⟩, u⟩ => by
        have ht_sub : t ⊆ R := Finset.mem_powerset.mp ht
        apply Prod.ext
        · apply Subtype.ext
          ext x
          simp only [Finset.mem_inter, Finset.mem_union, Finset.mem_biUnion, Finset.mem_univ,
            true_and]
          constructor
          · rintro ⟨hxt | ⟨i, hxu⟩, hxR⟩
            · exact hxt
            · exfalso
              have hxBi : x ∈ Bi i :=
                (Finset.mem_powerset.mp (Finset.mem_erase.mp (u i).property).2) hxu
              have htrue : c.is_red x = true := (Finset.mem_filter.mp hxR).2
              have hfalse : c.is_red x = false :=
                (Finset.mem_filter.mp (Finset.mem_filter.mp hxBi).1).2
              rw [htrue] at hfalse
              exact Bool.false_ne_true hfalse.symm
          · intro hxt
            exact ⟨Or.inl hxt, ht_sub hxt⟩
        · funext i
          apply Subtype.ext
          ext x
          simp only [Finset.mem_inter, Finset.mem_union, Finset.mem_biUnion, Finset.mem_univ,
            true_and]
          constructor
          · rintro ⟨hxt | ⟨j, hxu⟩, hxBi⟩
            · exfalso
              have hxR : x ∈ R := ht_sub hxt
              have htrue : c.is_red x = true := (Finset.mem_filter.mp hxR).2
              have hfalse : c.is_red x = false :=
                (Finset.mem_filter.mp (Finset.mem_filter.mp hxBi).1).2
              rw [htrue] at hfalse
              exact Bool.false_ne_true hfalse.symm
            · have hxBj : x ∈ Bi j :=
                (Finset.mem_powerset.mp (Finset.mem_erase.mp (u j).property).2) hxu
              have hji : j = i := by
                have h1 : proj x = j := (Finset.mem_filter.mp hxBj).2
                have h2 : proj x = i := (Finset.mem_filter.mp hxBi).2
                rw [← h1, h2]
              subst hji
              exact hxu
          · intro hxu
            have hxBi : x ∈ Bi i :=
              (Finset.mem_powerset.mp (Finset.mem_erase.mp (u i).property).2) hxu
            exact ⟨Or.inr ⟨i, hxu⟩, hxBi⟩ }
  rw [Fintype.card_congr equiv, Fintype.card_prod, Fintype.card_pi]
  simp only [Fintype.card_coe, Finset.card_powerset]
  congr 1
  refine Finset.prod_congr rfl fun i _ => ?_
  rw [Finset.card_erase_of_mem (Finset.empty_mem_powerset _), Finset.card_powerset]

theorem imo_2002_p1 (n : ℕ) (c : Coloring n):
    #{ s | is_type_1 c s }.toFinset = #{ s | is_type_2 c s }.toFinset := by
  have h1 : { s | is_type_1 c s }.toFinset =
      Finset.univ.filter (fun s : Finset (S n) =>
        ((s.filter (fun x => ¬ c.is_red x)).image (fun x : S n => x.val.1)).card = n) := by
    ext s
    simp [is_type_1]
  have h2 : { s | is_type_2 c s }.toFinset =
      Finset.univ.filter (fun s : Finset (S n) =>
        ((s.filter (fun x => ¬ c.is_red x)).image (fun x : S n => x.val.2)).card = n) := by
    ext s
    simp [is_type_2]
  rw [h1, h2, card_subsets_covering_proj c (fun x => x.val.1),
    card_subsets_covering_proj c (fun x => x.val.2)]
  congr 1
  change (∏ h : Fin n, (2 ^ (blueRow c h).card - 1)) =
    (∏ k : Fin n, (2 ^ (blueCol c k).card - 1))
  have hm := blueRow_multiset_eq_blueCol_multiset n (redSet c).card c rfl
  rw [Finset.prod_eq_multiset_prod, Finset.prod_eq_multiset_prod]
  have hL : ((Finset.univ : Finset (Fin n)).val.map (fun h => 2 ^ (blueRow c h).card - 1)) =
      ((Finset.univ : Finset (Fin n)).val.map (fun h => (blueRow c h).card)).map (fun d => 2 ^ d - 1) := by
    rw [Multiset.map_map]
    rfl
  have hR : ((Finset.univ : Finset (Fin n)).val.map (fun k => 2 ^ (blueCol c k).card - 1)) =
      ((Finset.univ : Finset (Fin n)).val.map (fun k => (blueCol c k).card)).map (fun d => 2 ^ d - 1) := by
    rw [Multiset.map_map]
    rfl
  rw [hL, hR, hm]
