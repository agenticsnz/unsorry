import Mathlib

theorem putnam_1966_a1_sum_closed (n : ℤ) (hn : 0 ≤ n) : (∑ m ∈ Finset.Icc 0 n, (if Even m then m / 2 else (m - 1) / 2)) = n ^ 2 / 4 := by
  have key : ∀ j : ℤ, 0 ≤ j → (∑ m ∈ Finset.Icc 0 j, (if Even m then m / 2 else (m - 1) / 2)) = j ^ 2 / 4 :=
    Int.le_induction (m := 0)
      (motive := fun j _ => (∑ m ∈ Finset.Icc 0 j, (if Even m then m / 2 else (m - 1) / 2)) = j ^ 2 / 4)
      (base := by simp [Finset.Icc_self])
      (succ := by
        intro j hj ih
        have hnotin : (j + 1 : ℤ) ∉ Finset.Icc 0 j := by
          simp only [Finset.mem_Icc]; omega
        have hsplit : Finset.Icc 0 (j + 1) = insert (j + 1) (Finset.Icc 0 j) := by
          ext m; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
        rw [hsplit, Finset.sum_insert hnotin, ih]
        rcases Int.emod_two_eq_zero_or_one j with h | h
        · -- j чётное: else-ветка, j = 2k
          have he : ¬Even (j + 1) := by
            have h1 : (j + 1) % 2 = 1 := by omega
            rw [Int.even_iff]
            omega
          rw [if_neg he]
          have hr : j + 1 - 1 = j := by ring
          rw [hr]
          obtain ⟨k, hk⟩ : ∃ k, j = 2 * k := ⟨j / 2, by omega⟩
          subst hk
          have hq : (2 * k) ^ 2 = 4 * k ^ 2 := by ring
          have e1 : (2 * k) ^ 2 / 4 = k ^ 2 := by rw [hq]; omega
          have hq2 : (2 * k + 1) ^ 2 = 4 * (k ^ 2 + k) + 1 := by ring
          have e2 : (2 * k + 1) ^ 2 / 4 = k ^ 2 + k := by rw [hq2]; omega
          rw [e1, e2]
          omega
        · -- j нечётное: then-ветка, j = 2k+1
          have he : Even (j + 1) := by
            have h0 : (j + 1) % 2 = 0 := by omega
            rw [Int.even_iff]
            omega
          rw [if_pos he]
          obtain ⟨k, hk⟩ : ∃ k, j = 2 * k + 1 := ⟨(j - 1) / 2, by omega⟩
          subst hk
          have hq : (2 * k + 1) ^ 2 = 4 * (k ^ 2 + k) + 1 := by ring
          have e1 : (2 * k + 1) ^ 2 / 4 = k ^ 2 + k := by rw [hq]; omega
          have hq2 : (2 * k + 2) ^ 2 = 4 * (k ^ 2 + 2 * k + 1) := by ring
          have e2 : (2 * k + 2) ^ 2 / 4 = k ^ 2 + 2 * k + 1 := by rw [hq2]; omega
          have e3 : (2 * k + 2) / 2 = k + 1 := by omega
          have e4 : 2 * k + 1 + 1 = 2 * k + 2 := by ring
          rw [e4, e1, e2, e3]
          omega)
  exact key n hn
