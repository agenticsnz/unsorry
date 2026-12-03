import Unsorry.Putnam1966B4S1
import Unsorry.Putnam1966B4S2
import Unsorry.Putnam1966B4S3

/-- A set of `m * n + 1` positive integers contains a divisibility antichain of
size `m + 1` or a divisibility chain of size `n + 1`. -/
theorem putnam_1966_b4 (m n : ℕ) (S : Finset ℕ)
    (hS : (∀ i ∈ S, i > 0) ∧ S.card = m * n + 1) :
    ∃ T ⊆ S, (T.card = m + 1 ∧ ∀ j ∈ T, ∀ i ∈ T, i ≠ j → ¬(j ∣ i)) ∨
      (T.card = n + 1 ∧ ∀ i ∈ T, ∀ j ∈ T, j < i → j ∣ i) := by
  obtain ⟨g, hpos, hstrict, hstep⟩ := putnam_1966_b4_labeling S
  by_cases htall : ∃ i ∈ S, n < g i
  · obtain ⟨i, hi, hgt⟩ := htall
    obtain ⟨C, hCS, _, hcard, _, hchain⟩ := putnam_1966_b4_chain S hS.1 g hstep i hi
    obtain ⟨T, hTC, hT⟩ := Finset.exists_subset_card_eq (hcard.symm ▸ hgt : n + 1 ≤ C.card)
    exact ⟨T, hTC.trans hCS, Or.inr ⟨hT, fun a ha b hb => hchain a (hTC ha) b (hTC hb)⟩⟩
  · have hbound (i) (hi : i ∈ S) : g i ∈ Finset.Icc 1 n :=
      Finset.mem_Icc.mpr ⟨hpos i hi, Nat.le_of_not_gt (fun h => htall ⟨i, hi, h⟩)⟩
    obtain ⟨v, _, hv⟩ := putnam_1966_b4_pigeonhole m n S g hS.2 hbound
    obtain ⟨T, hTf, hT⟩ := Finset.exists_subset_card_eq hv
    refine ⟨T, hTf.trans (Finset.filter_subset _ _), Or.inl ⟨hT, ?_⟩⟩
    intro j hj i hi hne hdvd
    obtain ⟨hjS, hjv⟩ := Finset.mem_filter.mp (hTf hj)
    obtain ⟨hiS, hiv⟩ := Finset.mem_filter.mp (hTf hi)
    exact (hstrict i hiS j hjS hdvd hne.symm).ne (hjv.trans hiv.symm)
