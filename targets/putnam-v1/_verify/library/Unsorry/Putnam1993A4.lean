import Mathlib

theorem putnam_1993_a4 (x : Fin 19 → ℤ)
  (y : Fin 93 → ℤ)
  (hx : ∀ i, 0 < x i ∧ x i ≤ 93)
  (hy : ∀ j, 0 < y j ∧ y j ≤ 19) :
  ∃ (is : Finset (Fin 19)) (js : Finset (Fin 93)),
    is ≠ ∅ ∧ (∑ i : is, x i) = (∑ j : js, y j) := by
  let pre (m k : ℕ) := Finset.univ.filter (fun i : Fin m => i.val < k)
  have sub (m : ℕ) {i j : ℕ} (h : i ≤ j) : pre m i ⊆ pre m j := by
    intro t ht
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, lt_of_lt_of_le (Finset.mem_filter.mp ht).2 h⟩
  have step (m i : ℕ) (hi : i < m) :
      pre m (i + 1) = insert ⟨i, hi⟩ (pre m i) := by
    ext k
    simp only [pre, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert, Fin.ext_iff]
    omega
  have full (m : ℕ) : pre m m = Finset.univ := by
    ext k
    simp [pre]
  -- Orient the two rows so that the first total is the smaller one.
  have matchSums (m n : ℕ) (hm : 0 < m) (u : Fin m → ℤ) (v : Fin n → ℤ)
      (hu : ∀ i, 0 < u i) (hv : ∀ i, v i ≤ m) (ht : ∑ i, u i ≤ ∑ j, v j) :
      ∃ I : Finset (Fin m), ∃ J : Finset (Fin n),
        I ≠ ∅ ∧ J ≠ ∅ ∧ ∑ i ∈ I, u i = ∑ j ∈ J, v j := by
    let U (i : Fin (m + 1)) := ∑ t ∈ pre m i.val, u t
    let V (j : ℕ) := ∑ t ∈ pre n j, v t
    have mon : Monotone U := by
      intro i j h
      exact Finset.sum_le_sum_of_subset_of_nonneg (sub m h) (fun t _ _ => (hu t).le)
    let fits (i : Fin (m + 1)) := (Finset.range (n + 1)).filter (fun j => V j ≤ U i)
    have ok (i : Fin (m + 1)) : (fits i).Nonempty := by
      refine ⟨0, Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by omega), ?_⟩⟩
      have e : V 0 = 0 := by simp [V, pre]
      rw [e]
      exact Finset.sum_nonneg (fun t _ => (hu t).le)
    let j (i : Fin (m + 1)) := (fits i).max' (ok i)
    have valid (i) : j i ∈ fits i := Finset.max'_mem _ _
    let gap (i) := U i - V (j i)
    have small (i) : gap i ∈ Finset.Ico (0 : ℤ) m := by
      obtain ⟨hn, hvu⟩ := Finset.mem_filter.mp (valid i)
      refine Finset.mem_Ico.mpr ⟨sub_nonneg.mpr hvu, ?_⟩
      rw [Finset.mem_range] at hn
      unfold gap
      by_cases h : j i < n
      · have hnext : U i < V (j i + 1) := by
          by_contra! h'
          have hmem : j i + 1 ∈ fits i :=
            Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by omega), h'⟩
          exact (Nat.not_succ_le_self _) (Finset.le_max' _ _ hmem)
        have add : V (j i + 1) = v ⟨j i, h⟩ + V (j i) := by
          unfold V
          rw [step n _ h, Finset.sum_insert (by simp [pre])]
        linarith [hv ⟨j i, h⟩]
      · rw [show j i = n by omega]
        have hle : U i ≤ ∑ t, u t :=
          Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) (fun t _ _ => (hu t).le)
        unfold V
        rw [full]
        omega
    -- Among m+1 gaps with only m possible integer values, two are equal.
    have card : (Finset.Ico (0 : ℤ) m).card < (Finset.univ : Finset (Fin (m + 1))).card := by
      simp
    obtain ⟨i, _, k, _, hne, he⟩ :=
      Finset.exists_ne_map_eq_of_card_lt_of_maps_to card (f := gap) (fun i _ => small i)
    obtain ⟨i, k, hik, he⟩ : ∃ i k, i < k ∧ gap i = gap k := by
      rcases lt_or_gt_of_ne hne with h | h
      · exact ⟨i, k, h, he⟩
      · exact ⟨k, i, h, he.symm⟩
    have hj : j i ≤ j k := by
      obtain ⟨hr, hle⟩ := Finset.mem_filter.mp (valid i)
      exact Finset.le_max' (fits k) _ (Finset.mem_filter.mpr ⟨hr, hle.trans (mon hik.le)⟩)
    let I := pre m k.val \ pre m i.val
    let J := pre n (j k) \ pre n (j i)
    have hi : I.Nonempty := by
      have hlt : i.val < k.val := hik
      exact ⟨⟨i.val, by omega⟩, by simp [I, pre, hlt]⟩
    have hI : (∑ t ∈ I, u t) + U i = U k := Finset.sum_sdiff (sub m hik.le)
    have hJ : (∑ t ∈ J, v t) + V (j i) = V (j k) := Finset.sum_sdiff (sub n hj)
    unfold gap at he
    have eq : ∑ t ∈ I, u t = ∑ t ∈ J, v t := by linarith
    refine ⟨I, J, hi.ne_empty, ?_, eq⟩
    intro hempty
    have hp := Finset.sum_pos (s := I) (f := u) (fun t _ => hu t) hi
    rw [eq, hempty, Finset.sum_empty] at hp
    exact lt_irrefl _ hp
  rcases le_total (∑ i, x i) (∑ j, y j) with h | h
  · obtain ⟨I, J, hi, _, he⟩ := matchSums 19 93 (by decide) x y
      (fun i => (hx i).1) (fun j => (hy j).2) h
    exact ⟨I, J, hi, by rw [Finset.sum_coe_sort I x, Finset.sum_coe_sort J y, he]⟩
  · obtain ⟨J, I, _, hi, he⟩ := matchSums 93 19 (by decide) y x
      (fun j => (hy j).1) (fun i => (hx i).2) h
    exact ⟨I, J, hi, by rw [Finset.sum_coe_sort I x, Finset.sum_coe_sort J y, he]⟩
