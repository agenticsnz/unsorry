import Mathlib

open Nat Set MeasureTheory Topology Filter

theorem putnam_1973_a6 (nint : ℕ → (Fin 7 → (ℝ × ℝ)) → ℕ)
(h_nint : nint = fun n lines => {p : ℝ × ℝ | ∃! S : Set (Fin 7), S.ncard = n ∧ p ∈ ⋂ i ∈ S, {pts | pts.2 = (lines i).1 * pts.1 + (lines i).2}}.ncard)
: ¬ ∃ lines : Fin 7 → (ℝ × ℝ), (∀ i j : Fin 7, i ≠ j → lines i ≠ lines j) ∧ nint 3 lines ≥ 6 ∧ nint 2 lines ≥ 4 := by
  classical
  rintro ⟨L,distinct,h3,h2⟩
  let hits (p : ℝ × ℝ) (i : Fin 7) := p.2 = (L i).1 * p.1 + (L i).2
  let T (n : ℕ) := {p : ℝ × ℝ | ∃! S : Set (Fin 7), S.ncard = n ∧ ∀ i ∈ S, hits p i}
  have count (n) : nint n L = (T n).ncard := by
    simp only [h_nint, T, hits, Set.mem_iInter, Set.mem_setOf_eq]
  rw [count] at h3 h2
  let U := (Set.finite_of_ncard_pos (show 0 < (T 3).ncard by omega)).toFinset
  let V := (Set.finite_of_ncard_pos (show 0 < (T 2).ncard by omega)).toFinset
  have mu (p) : p ∈ U ↔ p ∈ T 3 := Set.Finite.mem_toFinset _
  have mv (p) : p ∈ V ↔ p ∈ T 2 := Set.Finite.mem_toFinset _
  have cu : 6 ≤ U.card := by
    exact h3.trans_eq (Set.ncard_eq_toFinset_card _ (Set.finite_of_ncard_pos (show 0 < (T 3).ncard by omega)))
  have cv : 4 ≤ V.card := by
    exact h2.trans_eq (Set.ncard_eq_toFinset_card _ (Set.finite_of_ncard_pos (show 0 < (T 2).ncard by omega)))
  let all := Finset.powersetCard 2 (Finset.univ : Finset (Fin 7))
  let pairs (p) := all.filter fun s => ∀ i ∈ s, hits p i
  have many (n) (p) (h : p ∈ T n) : n.choose 2 ≤ (pairs p).card := by
    obtain ⟨s, ⟨hs,g⟩,_⟩ := h
    rw [← hs, Set.ncard_eq_toFinset_card', ← Finset.card_powersetCard]
    apply Finset.card_le_card
    intro w hw
    obtain ⟨sub,card⟩ := Finset.mem_powersetCard.mp hw
    exact Finset.mem_filter.mpr ⟨Finset.mem_powersetCard.mpr ⟨Finset.subset_univ _,card⟩,
      fun i hi => g i (Set.mem_toFinset.mp (sub hi))⟩
  have few (p) (h : p ∈ V) : (pairs p).card ≤ 1 := by
    obtain ⟨s,_,uniq⟩ := (mv p).mp h
    have eq (w) (hw : w ∈ pairs p) : (↑w : Set (Fin 7)) = s := by
      obtain ⟨u,v⟩ := Finset.mem_filter.mp hw
      exact uniq _ ⟨by rw [Set.ncard_coe_finset]; exact (Finset.mem_powersetCard.mp u).2, v⟩
    exact Finset.card_le_one.mpr fun a ha b hb =>
      Finset.coe_injective ((eq a ha).trans (eq b hb).symm)
  have sep : Disjoint U V := by
    apply Finset.disjoint_left.mpr
    intro p hp hq
    have lo : 3 ≤ (pairs p).card := many 3 p ((mu _).mp hp)
    exact (show ¬ 3 ≤ 1 by decide) (lo.trans (few p hq))
  -- A pair of distinct lines cannot be counted at two different points.
  have disj : (↑(U ∪ V) : Set (ℝ × ℝ)).PairwiseDisjoint pairs := by
    intro p _ q _ hne
    apply Finset.disjoint_left.mpr
    intro w hw hw'
    obtain ⟨u,hp⟩ := Finset.mem_filter.mp hw
    have hq := (Finset.mem_filter.mp hw').2
    have card := (Finset.mem_powersetCard.mp u).2
    obtain ⟨i,hi,j,hj,e⟩ := Finset.one_lt_card.mp (show 1 < w.card by omega)
    have a := hp i hi
    have b := hp j hj
    have c := hq i hi
    have d := hq j hj
    unfold hits at a b c d
    have z : ((L i).1 - (L j).1)*(p.1-q.1) = 0 := by linarith
    rcases mul_eq_zero.mp z with s | t
    · apply distinct i j e
      have eq := sub_eq_zero.mp s
      rw [eq] at a
      exact Prod.ext eq (by linarith)
    · apply hne
      have eq := sub_eq_zero.mp t
      rw [eq] at a
      exact Prod.ext eq (by linarith)
  have bound : ((U ∪ V).biUnion pairs).card ≤ 21 := by
    have c : all.card = 21 := by rw [Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]; decide
    rw [← c]
    exact Finset.card_le_card (Finset.biUnion_subset.mpr fun p _ => Finset.filter_subset _ _)
  rw [Finset.card_biUnion disj, Finset.sum_union sep] at bound
  have loU : ∑ _p ∈ U, 3 ≤ ∑ p ∈ U, (pairs p).card :=
    Finset.sum_le_sum fun p hp => many 3 p ((mu _).mp hp)
  have loV : ∑ _p ∈ V, 1 ≤ ∑ p ∈ V, (pairs p).card :=
    Finset.sum_le_sum fun p hp => many 2 p ((mv _).mp hp)
  simp only [Finset.sum_const, smul_eq_mul, mul_one] at loU loV
  omega
