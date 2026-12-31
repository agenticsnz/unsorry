import Mathlib

open Filter Topology Real

theorem putnam_1995_a4 (n : ℕ)
(hn : n > 0)
(necklace : Fin n → ℤ)
(hnecklacesum : ∑ i : Fin n, necklace i = n - 1)
: ∃ cut, ∀ k, ∑ i : {j : Fin n | j.1 ≤ k}, necklace (cut + i) ≤ k := by
  haveI : NeZero n := ⟨by omega⟩
  let b : Fin n → ℤ := fun j => necklace j - 1
  have hbsum : ∑ j : Fin n, b j = -1 := by
    dsimp only [b]
    rw [Finset.sum_sub_distrib, hnecklacesum, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, mul_one]
    ring
  let P : Fin n → ℤ := fun m => ∑ j : Fin n, if j < m then b j else 0
  let Q : Fin n → ℤ := fun m => (n : ℤ) * P m + (m.1 : ℤ)
  obtain ⟨cut, _, hcut_max⟩ :=
    Finset.exists_max_image (Finset.univ : Finset (Fin n)) Q Finset.univ_nonempty
  have hP_le : ∀ m : Fin n, P m ≤ P cut := by
    intro m
    have hq : Q m ≤ Q cut := hcut_max m (Finset.mem_univ m)
    dsimp only [Q] at hq
    have hm : (m.1 : ℤ) < (n : ℤ) := by exact_mod_cast m.2
    have hc : (cut.1 : ℤ) < (n : ℤ) := by exact_mod_cast cut.2
    have hm0 : (0 : ℤ) ≤ (m.1 : ℤ) := Nat.cast_nonneg m.1
    have hc0 : (0 : ℤ) ≤ (cut.1 : ℤ) := Nat.cast_nonneg cut.1
    by_contra h
    have hge : P cut + 1 ≤ P m := by omega
    nlinarith
  have hP_lt : ∀ m : Fin n, cut.1 < m.1 → P m ≤ P cut - 1 := by
    intro m hlt
    have hq : Q m ≤ Q cut := hcut_max m (Finset.mem_univ m)
    dsimp only [Q] at hq
    have hlt' : (cut.1 : ℤ) < (m.1 : ℤ) := by exact_mod_cast hlt
    have hn1 : (1 : ℤ) ≤ (n : ℤ) := by exact_mod_cast hn
    by_contra h
    have hge : P cut ≤ P m := by omega
    nlinarith
  have hsub_val : ∀ a x : Fin n,
      (a - x).1 = if x.1 ≤ a.1 then a.1 - x.1 else n + a.1 - x.1 := by
    intro a x
    have hadd : ((a - x).1 + x.1) % n = a.1 := by
      have h := congrArg Fin.val (sub_add_cancel a x)
      rwa [Fin.val_add] at h
    by_cases hlt : (a - x).1 + x.1 < n
    · rw [Nat.mod_eq_of_lt hlt] at hadd
      split_ifs <;> omega
    · have h1 : (a - x).1 + x.1 = n + ((a - x).1 + x.1 - n) := by omega
      rw [h1, Nat.add_mod_left, Nat.mod_eq_of_lt (by omega)] at hadd
      split_ifs <;> omega
  refine ⟨cut, fun k => ?_⟩
  have hsub_eq : (∑ i : {j : Fin n | j.1 ≤ k}, necklace (cut + (i : Fin n))) =
      ∑ j : Fin n, if j.1 ≤ k then necklace (cut + j) else 0 := by
    rw [← Finset.sum_filter]
    refine Finset.sum_bij (fun (x : {j : Fin n | j.1 ≤ k}) _ => (x : Fin n)) ?_ ?_ ?_ ?_
    · intro x _
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, x.2⟩
    · intro x _ y _ hxy
      exact Subtype.ext hxy
    · intro y hy
      exact ⟨⟨y, (Finset.mem_filter.mp hy).2⟩, Finset.mem_univ _, rfl⟩
    · intro _ _
      rfl
  rw [hsub_eq]
  by_cases hk : n - 1 ≤ k
  · have hall : (∑ j : Fin n, if j.1 ≤ k then necklace (cut + j) else 0) =
        ∑ j : Fin n, necklace (cut + j) := by
      refine Finset.sum_congr rfl fun j _ => ?_
      have hj : j.1 ≤ k := by omega
      simp [hj]
    have hsum_rot : (∑ j : Fin n, necklace (cut + j)) = ∑ j : Fin n, necklace j :=
      Equiv.sum_comp (Equiv.addLeft cut) necklace
    rw [hall, hsum_rot, hnecklacesum]
    omega
  · have hk1 : k + 1 < n := by omega
    have hcount : (∑ j : Fin n, if j.1 ≤ k then (1 : ℤ) else 0) = (k : ℤ) + 1 := by
      rw [← Finset.sum_filter]
      have heq : (∑ j ∈ Finset.univ.filter (fun j : Fin n => j.1 ≤ k), (1 : ℤ)) =
          ∑ _i ∈ Finset.range (k + 1), (1 : ℤ) := by
        refine Finset.sum_bij (fun j _ => j.1) ?_ ?_ ?_ ?_
        · intro j hj
          rw [Finset.mem_filter] at hj
          rw [Finset.mem_range]
          dsimp only
          omega
        · intro j₁ _ j₂ _ h
          exact Fin.ext h
        · intro m hm
          rw [Finset.mem_range] at hm
          exact ⟨⟨m, by omega⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by dsimp only; omega⟩, rfl⟩
        · intro _ _
          rfl
      rw [heq, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one]
      push_cast
      rfl
    have hshift : (∑ j : Fin n, if j.1 ≤ k then necklace (cut + j) else 0) - ((k : ℤ) + 1) =
        ∑ j : Fin n, if j.1 ≤ k then b (cut + j) else 0 := by
      rw [← hcount, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      split_ifs <;> simp [b]
    have hreindex : (∑ j : Fin n, if j.1 ≤ k then b (cut + j) else 0) =
        ∑ i : Fin n, if (i - cut).1 ≤ k then b i else 0 := by
      have h := Equiv.sum_comp (Equiv.addLeft cut)
        (fun i : Fin n => if (i - cut).1 ≤ k then b i else 0)
      rw [← h]
      refine Finset.sum_congr rfl fun j _ => ?_
      simp [Equiv.addLeft]
    suffices hle : (∑ i : Fin n, if (i - cut).1 ≤ k then b i else 0) ≤ -1 by
      linarith
    let r : Fin n := cut + ⟨k + 1, hk1⟩
    by_cases hwrap : cut.1 + k + 1 < n
    · have hr_val : r.1 = cut.1 + k + 1 := by
        dsimp only [r]
        rw [Fin.val_add]
        dsimp only
        exact Nat.mod_eq_of_lt (by omega)
      have hsum_eq : (∑ i : Fin n, if (i - cut).1 ≤ k then b i else 0) = P r - P cut := by
        dsimp only [P]
        rw [← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun i _ => ?_
        have hs := hsub_val i cut
        change (if (i - cut).1 ≤ k then b i else 0) =
            (if i.1 < r.1 then b i else 0) - (if i.1 < cut.1 then b i else 0)
        rw [hs, hr_val]
        split_ifs <;> omega
      rw [hsum_eq]
      have := hP_lt r (by omega)
      omega
    · have hr_val : r.1 = cut.1 + k + 1 - n := by
        dsimp only [r]
        rw [Fin.val_add]
        dsimp only
        have h1 : cut.1 + (k + 1) = n + (cut.1 + k + 1 - n) := by omega
        rw [h1, Nat.add_mod_left, Nat.mod_eq_of_lt (by omega)]
      have hsum_eq :
          (∑ i : Fin n, if (i - cut).1 ≤ k then b i else 0) = (∑ i : Fin n, b i) + P r - P cut := by
        dsimp only [P]
        rw [← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun i _ => ?_
        have hs := hsub_val i cut
        change (if (i - cut).1 ≤ k then b i else 0) =
            b i + (if i.1 < r.1 then b i else 0) - (if i.1 < cut.1 then b i else 0)
        rw [hs, hr_val]
        split_ifs <;> omega
      rw [hsum_eq, hbsum]
      have := hP_le r
      omega
