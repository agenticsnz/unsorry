import Mathlib

open SimpleGraph Finset
abbrev Ladies := Fin 100

theorem balticway_2015_p7 (had_tea: SimpleGraph (Ladies)) [DecidableRel had_tea.Adj]
    (h_had_tea_with_56: ∀ l : Ladies, had_tea.degree l = 56)
    (h_board: ∃ board : Finset Ladies, board.card = 50 ∧ had_tea.IsClique board) :
    ∃ group1 group2: Finset Ladies,
      group1 ∪ group2 = Finset.univ
      ∧ Disjoint group1 group2
      ∧ had_tea.IsClique group1
      ∧ had_tea.IsClique group2 := by
  obtain ⟨s, hs, hc⟩ := h_board
  have ht : sᶜ.card = 50 := by rw [card_compl, hs]; rfl
  let count (x : Ladies) (u : Finset Ladies) := (u.filter (had_tea.Adj x)).card
  have total (x : Ladies) : count x s + count x sᶜ = 56 := by
    rw [← h_had_tea_with_56 x, ← card_neighborFinset_eq_degree, neighborFinset_eq_filter]
    unfold count
    rw [← card_union_of_disjoint (Disjoint.mono (filter_subset _ _) (filter_subset _ _)
      disjoint_compl_right), ← filter_union, union_compl]
  have inside (x : Ladies) (hx : x ∈ s) : count x sᶜ = 7 := by
    have h : s.filter (had_tea.Adj x) = s.erase x := by
      ext y
      rw [mem_filter, mem_erase]
      exact ⟨fun h => ⟨h.2.ne.symm, h.1⟩, fun h => ⟨h.2, hc hx h.2 h.1.symm⟩⟩
    have h' := total x
    unfold count at *
    rw [h, card_erase_of_mem hx, hs] at h'
    omega
  have sub (x : Ladies) :
      sᶜ.filter (had_tea.Adj x) ⊆ sᶜ.erase x := by
    intro y hy
    obtain ⟨hy, hxy⟩ := mem_filter.mp hy
    exact mem_erase.mpr ⟨hxy.ne.symm, hy⟩
  have outside (x : Ladies) (hx : x ∈ sᶜ) : 7 ≤ count x s := by
    have h := card_le_card (sub x)
    rw [card_erase_of_mem hx, ht] at h
    have h' := total x
    unfold count at *
    omega
  -- Count cross edges from both sides. Every lower bound on the outside is tight.
  have balance : (∑ _x ∈ sᶜ, (7 : ℕ)) = ∑ x ∈ sᶜ, count x s := by
    calc
      _ = ∑ _x ∈ s, (7 : ℕ) := by simp [ht, hs]
      _ = ∑ x ∈ s, count x sᶜ := sum_congr rfl fun x hx => (inside x hx).symm
      _ = _ := by
        simp only [count, card_filter]
        rw [sum_comm]
        exact sum_congr rfl fun x _ => sum_congr rfl fun y _ => by simp only [adj_comm]
  have tight := (sum_eq_sum_iff_of_le outside).mp balance
  refine ⟨s, sᶜ, union_compl s, disjoint_compl_right, hc, ?_⟩
  intro x hx y hy hne
  have he : sᶜ.filter (had_tea.Adj x) = sᶜ.erase x := by
    apply eq_of_subset_of_card_le (sub x)
    rw [card_erase_of_mem hx, ht]
    have h := total x
    rw [← tight x hx] at h
    unfold count at h
    omega
  exact (mem_filter.mp (he.symm ▸ mem_erase.mpr ⟨hne.symm, hy⟩)).2
