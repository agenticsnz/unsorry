import Mathlib

open Set Function Metric

theorem putnam_1998_a5 (k : ℕ)
  (c : Fin k → (EuclideanSpace ℝ (Fin 2)))
  (r : Fin k → ℝ)
  (hr : ∀ i, r i > 0)
  (E : Set (EuclideanSpace ℝ (Fin 2)))
  (hE : E ⊆ ⋃ i, ball (c i) (r i)) :
  ∃ (n : ℕ) (t : Fin n → Fin k),
    (∀ i j, i ≠ j → (ball (c (t i)) (r (t i)) ∩ ball (c (t j)) (r (t j)) = ∅)) ∧
    E ⊆ ⋃ i : Fin n, ball (c (t i)) (3 * (r (t i))) := by
  classical
  let B := fun i => ball (c i) (r i)
  have chooseBalls (s : Finset (Fin k)) : ∃ u : Finset (Fin k), u ⊆ s ∧
      (∀ i ∈ u, ∀ j ∈ u, i ≠ j → B i ∩ B j = ∅) ∧
      ∀ i ∈ s, ∃ j ∈ u, B i ⊆ ball (c j) (3 * r j) := by
    induction s using Finset.strongInductionOn with
    | _ s ih =>
      rcases s.eq_empty_or_nonempty with hs | hs
      · subst s
        exact ⟨∅, by simp⟩
      obtain ⟨m, hm, hmax⟩ := s.exists_max_image r hs
      let v := s.filter (fun i => B m ∩ B i = ∅)
      have hv : v ⊂ s := by
        refine ⟨Finset.filter_subset _ _, fun h => ?_⟩
        have he := (Finset.mem_filter.mp (h hm)).2
        have hc : c m ∈ B m ∩ B m := ⟨mem_ball_self (hr m), mem_ball_self (hr m)⟩
        rw [he] at hc
        exact hc
      obtain ⟨u, hu, hd, hcov⟩ := ih v hv
      have hmj (j) (hj : j ∈ u) := (Finset.mem_filter.mp (hu hj)).2
      refine ⟨insert m u, Finset.insert_subset hm (hu.trans hv.1), ?_, ?_⟩
      · intro i hi0 j hj0 hij
        rcases Finset.mem_insert.mp hi0 with rfl | hi <;>
          rcases Finset.mem_insert.mp hj0 with rfl | hj
        · exact (hij rfl).elim
        · exact hmj j hj
        · rw [inter_comm]
          exact hmj i hi
        · exact hd i hi j hj hij
      · intro i hi
        by_cases h : B m ∩ B i = ∅
        · obtain ⟨j,hj,hsub⟩ := hcov i (Finset.mem_filter.mpr ⟨hi,h⟩)
          exact ⟨j, Finset.mem_insert_of_mem hj, hsub⟩
        obtain ⟨y, hym, hyi⟩ := Set.nonempty_iff_ne_empty.mpr h
        refine ⟨m, Finset.mem_insert_self _ _, ?_⟩
        intro x hx
        have h1 := mem_ball.mp hx
        have h2 := mem_ball.mp hyi
        have h3 := mem_ball.mp hym
        apply mem_ball.mpr
        linarith [dist_triangle x (c i) y, dist_triangle x y (c m),
          dist_comm (c i) y, hmax i hi]
  obtain ⟨u, _, hd, hcov⟩ := chooseBalls Finset.univ
  let e := u.equivFin.symm
  refine ⟨u.card, fun i => (e i).val, ?_, ?_⟩
  · intro i j hij
    exact hd _ (e i).property _ (e j).property
      (fun h => hij (e.injective (Subtype.ext h)))
  · intro x hx
    obtain ⟨i, hi⟩ := mem_iUnion.mp (hE hx)
    obtain ⟨j,hj,hs⟩ := hcov i (Finset.mem_univ i)
    obtain ⟨t, ht⟩ := e.surjective ⟨j,hj⟩
    apply mem_iUnion.mpr
    refine ⟨t, ?_⟩
    simp only [ht]
    exact hs hi
