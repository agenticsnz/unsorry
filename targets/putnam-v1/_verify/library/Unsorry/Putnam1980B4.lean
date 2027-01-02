import Mathlib

theorem putnam_1980_b4 {T : Type}
(X : Finset T)
(A : Fin 1066 → Finset T)
(hX : X.card ≥ 10)
(hA : ∀ i : Fin 1066, A i ⊆ X ∧ (A i).card > ((1 : ℚ)/2) * X.card)
: ∃ Y : Finset T, Y ⊆ X ∧ Y.card = 10 ∧ ∀ i : Fin 1066, ∃ y ∈ Y, y ∈ A i := by
  classical
  let hit (s : Finset (Fin 1066)) (x : T) := s.filter fun i => x ∈ A i
  have many (s : Finset (Fin 1066)) (hs : s.Nonempty) :
      ∃ x ∈ X, s.card < 2 * (hit s x).card := by
    by_contra! h
    have first (i : Fin 1066) (_hi : i ∈ s) : (1:ℚ)/2 * X.card <
        (X.bipartiteAbove (fun j x => x ∈ A j) i).card := by
      have e : X.bipartiteAbove (fun j x => x ∈ A j) i = A i := by
        ext x
        exact (Finset.mem_bipartiteAbove _).trans
          (and_iff_right_of_imp (fun hx => (hA i).1 hx))
      rw [e]
      exact (hA i).2
    have second (x : T) (hx : x ∈ X) :
        ((hit s x).card : ℚ) ≤ (1:ℚ)/2 * s.card := by
      have hu : 2 * ((hit s x).card : ℚ) ≤ s.card := by exact_mod_cast h x hx
      linarith
    have imposs := Finset.card_nsmul_lt_card_nsmul_of_lt_of_le
      (fun i x => x ∈ A i) hs first second
    simp only [nsmul_eq_mul] at imposs
    linarith
  -- With k choices left one can cover up to 2^(k+1)-2 remaining sets.
  have cover (k : ℕ) (s : Finset (Fin 1066)) (hk : s.card + 2 ≤ 2^(k+1)) :
      ∃ Y : Finset T, Y ⊆ X ∧ Y.card ≤ k ∧ ∀ i ∈ s, ∃ y ∈ Y, y ∈ A i := by
    induction k generalizing s with
    | zero =>
      have he : s = ∅ := Finset.card_eq_zero.mp (by change s.card + 2 ≤ 2 at hk; omega)
      exact ⟨∅,by simp [he]⟩
    | succ k ih =>
      rcases s.eq_empty_or_nonempty with he | hn
      · exact ⟨∅, by simp [he]⟩
      obtain ⟨x,hx,hm⟩ := many s hn
      have bound : (s \ hit s x).card + 2 ≤ 2^(k+1) := by
        rw [Finset.card_sdiff_of_subset (show hit s x ⊆ s from Finset.filter_subset _ _)]
        rw [pow_succ _ (k+1)] at hk
        omega
      obtain ⟨Y,hY,hc,hy⟩ := ih _ bound
      refine ⟨insert x Y, Finset.insert_subset hx hY,
        (Finset.card_insert_le x Y).trans (Nat.succ_le_succ hc), ?_⟩
      intro i hi
      by_cases h : x ∈ A i
      · exact ⟨x,Finset.mem_insert_self _ _,h⟩
      obtain ⟨y,hy',hya⟩ := hy i (Finset.mem_sdiff.mpr
        ⟨hi, fun ht => h (Finset.mem_filter.mp ht).2⟩)
      exact ⟨y,Finset.mem_insert_of_mem hy',hya⟩
  obtain ⟨Y,hY,hc,hy⟩ := cover 10 Finset.univ (by rw [Finset.card_univ,Fintype.card_fin]; decide)
  obtain ⟨Z,hyz,hzx,hz⟩ := Finset.exists_subsuperset_card_eq hY hc hX
  refine ⟨Z,hzx,hz,fun i => ?_⟩
  obtain ⟨y,hy',hya⟩ := hy i (Finset.mem_univ i)
  exact ⟨y,hyz hy',hya⟩
