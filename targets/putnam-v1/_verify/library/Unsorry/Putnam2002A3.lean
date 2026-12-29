import Mathlib

section

open scoped Classical

private def centered (s : Finset ℤ) (k : ℤ) : Prop := ∑ i ∈ s, (i - k) = 0

private noncomputable def meanFamily (d : Finset ℤ) (k : ℤ) :=
  d.powerset.filter fun s => s.Nonempty ∧ centered s k

private lemma memMean {s d : Finset ℤ} {k : ℤ} :
    s ∈ meanFamily d k ↔ s ⊆ d ∧ s.Nonempty ∧ centered s k := by
  simp only [meanFamily, Finset.mem_filter, Finset.mem_powerset]

private lemma memExtended {s d : Finset ℤ} {k : ℤ} :
    s ∈ insert ∅ (meanFamily d k) ↔ s ⊆ d ∧ centered s k := by
  by_cases h : s = ∅
  · simp [h, centered]
  · simp [memMean, h, Finset.nonempty_iff_ne_empty]

private lemma uniqueMean {s : Finset ℤ} {k l : ℤ} (hs : s.Nonempty)
    (hk : centered s k) (hl : centered s l) : k = l := by
  have hc : (s.card : ℤ) ≠ 0 := by exact_mod_cast hs.card_pos.ne'
  simp only [centered, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, sub_eq_zero]
    at hk hl
  exact mul_left_cancel₀ hc (hk.symm.trans hl)

private lemma parityMean {d : Finset ℤ} {k : ℤ} (hk : k ∈ d) :
    Even (((meanFamily d k).card : ℤ) - 1) := by
  let F := insert ∅ (meanFamily d k)
  have eq : (F.filter fun s => k ∈ s).card = (F.filter fun s => k ∉ s).card := by
    refine Finset.card_bij' (fun s _ => s.erase k) (fun s _ => insert k s) ?_ ?_ ?_ ?_
    · intro s hs
      obtain ⟨hs, hks⟩ := Finset.mem_filter.mp hs
      obtain ⟨hsub, he⟩ := memExtended.mp hs
      refine Finset.mem_filter.mpr ⟨memExtended.mpr ⟨(Finset.erase_subset k s).trans hsub, ?_⟩,
        Finset.notMem_erase _ _⟩
      unfold centered at *
      rw [← Finset.sum_erase_add _ _ hks, sub_self, add_zero] at he
      exact he
    · intro s hs
      obtain ⟨hs, hks⟩ := Finset.mem_filter.mp hs
      obtain ⟨hsub, he⟩ := memExtended.mp hs
      refine Finset.mem_filter.mpr ⟨memExtended.mpr ⟨Finset.insert_subset_iff.mpr ⟨hk, hsub⟩, ?_⟩,
        Finset.mem_insert_self _ _⟩
      unfold centered
      rw [Finset.sum_insert hks, sub_self, zero_add]
      exact he
    · exact fun _ hs => Finset.insert_erase (Finset.mem_filter.mp hs).2
    · exact fun _ hs => Finset.erase_insert (Finset.mem_filter.mp hs).2
  have h := Finset.card_filter_add_card_filter_not (s := F) (fun s => k ∈ s)
  have hF : F.card = (meanFamily d k).card + 1 := Finset.card_insert_of_notMem (by simp [memMean])
  refine ⟨((F.filter fun s => k ∈ s).card : ℤ) - 1, ?_⟩
  omega

private lemma countMean (d : Finset ℤ) :
    Even (((d.biUnion (meanFamily d)).card : ℤ) - d.card) := by
  have hd : (d : Set ℤ).PairwiseDisjoint (meanFamily d) := by
    intro k _ l _ hkl
    apply Finset.disjoint_left.mpr
    intro s hs ht
    exact hkl (uniqueMean (memMean.mp hs).2.1 (memMean.mp hs).2.2 (memMean.mp ht).2.2)
  rw [Finset.card_biUnion hd, Nat.cast_sum]
  simpa only [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, mul_one] using
    Finset.even_sum (s := d) (fun k => ((meanFamily d k).card : ℤ) - 1) (fun _ hk => parityMean hk)

private lemma meanBounds {n k : ℤ} {s : Finset ℤ} (hd : s ⊆ Finset.Icc 1 n)
    (hs : s.Nonempty) (he : centered s k) : k ∈ Finset.Icc 1 n := by
  unfold centered at he
  apply Finset.mem_Icc.mpr
  constructor
  · by_contra! hh
    have h : 0 < ∑ i ∈ s, (i - k) := Finset.sum_pos
      (fun i hi => sub_pos.mpr (hh.trans_le (Finset.mem_Icc.mp (hd hi)).1)) hs
    exact h.ne he.symm
  · by_contra! hh
    have h : (∑ i ∈ s, (i - k)) < 0 := Finset.sum_neg
      (fun i hi => sub_neg.mpr (lt_of_le_of_lt (Finset.mem_Icc.mp (hd hi)).2 hh)) hs
    exact h.ne he

private lemma meanFormula (s : Finset ℤ) (hs : s.Nonempty) (k : ℤ) :
    (k = ((1 : ℝ) / (s : Set ℤ).ncard) * (∑' i : (s : Set ℤ), i.1)) ↔ centered s k := by
  have hc : (s.card : ℝ) ≠ 0 := by exact_mod_cast hs.card_pos.ne'
  rw [Set.ncard_coe_finset, tsum_fintype, one_div, inv_mul_eq_div, eq_div_iff hc, mul_comm (k : ℝ)]
  simp only [centered, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, sub_eq_zero]
  have hsum : (∑ i : (s : Set ℤ), i.1) = ∑ i ∈ s, i :=
    (Finset.sum_subtype (p := fun i => i ∈ (s : Set ℤ)) s (fun _ => Iff.rfl) (fun x => x)).symm
  rw [hsum, eq_comm]
  norm_cast

end

open Nat

theorem putnam_2002_a3 (n Tn : ℤ)
(hn : n ≥ 2)
(hTn : Tn = Set.ncard {S : Set ℤ | S ⊆ Set.Icc 1 n ∧ Nonempty S ∧ ∃ k : ℤ, k = ((1 : ℝ) / S.ncard) * (∑' s : S, s.1)})
: Even (Tn - n) := by
  classical
  let d := Finset.Icc 1 n
  let U := d.biUnion (meanFamily d)
  have heq : {S : Set ℤ | S ⊆ Set.Icc 1 n ∧ Nonempty S ∧
      ∃ k : ℤ, k = ((1 : ℝ) / S.ncard) * (∑' s : S, s.1)} =
      (fun s : Finset ℤ => (s : Set ℤ)) '' (U : Set (Finset ℤ)) := by
    ext S
    constructor
    · rintro ⟨hd, hs, k, hk⟩
      have hf := (Set.finite_Icc 1 n).subset hd
      let s := hf.toFinset
      have he : (s : Set ℤ) = S := hf.coe_toFinset
      have hs' : s.Nonempty := hf.toFinset_nonempty.mpr (Set.nonempty_coe_sort.mp hs)
      have hd' : s ⊆ d := by
        intro i hi
        exact Finset.mem_Icc.mpr (hd (hf.mem_toFinset.mp hi))
      have hk' : centered s k := (meanFormula s hs' k).mp (by rw [he]; exact hk)
      exact ⟨s, Finset.mem_biUnion.mpr
        ⟨k, meanBounds hd' hs' hk', memMean.mpr ⟨hd', hs', hk'⟩⟩, he⟩
    · rintro ⟨s, hu, rfl⟩
      obtain ⟨k, _, hk⟩ := Finset.mem_biUnion.mp hu
      obtain ⟨hd, hs, he⟩ := memMean.mp hk
      exact ⟨fun _ hi => Finset.mem_Icc.mp (hd hi), Finset.nonempty_coe_sort.mpr hs,
        k, (meanFormula s hs k).mpr he⟩
  have hn' : (d.card : ℤ) = n := by
    unfold d
    rw [Int.card_Icc]
    omega
  rw [hTn, heq, Set.ncard_image_of_injective _ Finset.coe_injective,
    Set.ncard_coe_finset]
  simpa only [hn'] using countMean d
