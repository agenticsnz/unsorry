import Mathlib

open Filter Topology
abbrev putnam_1994_b1_solution : Set ℤ := {n : ℤ | (315 ≤ n ∧ n ≤ 325) ∨ (332 ≤ n ∧ n ≤ 350)}

theorem putnam_1994_b1 (n : ℤ) :
    n ∈ putnam_1994_b1_solution ↔
    (0 < n ∧ {m : ℕ | |n - m ^ 2| ≤ 250}.encard = 15) := by
  let S := {m : ℕ | |n - (m : ℤ) ^ 2| ≤ 250}
  have hex : ∃ m : ℕ, n - 250 ≤ (m : ℤ) ^ 2 := by
    refine ⟨n.toNat, ?_⟩
    nlinarith [show n ≤ (n.toNat : ℤ) by omega, sq_nonneg ((n.toNat : ℤ) - 1)]
  let k := Nat.find hex
  have low (m : ℕ) : k ≤ m ↔ n - 250 ≤ (m : ℤ) ^ 2 := by
    refine ⟨fun h => ?_, Nat.find_min' hex⟩
    have hk : n - 250 ≤ (k : ℤ) ^ 2 := Nat.find_spec hex
    exact hk.trans (pow_le_pow_left₀ (by positivity) (by exact_mod_cast h) 2)
  have mem (m : ℕ) : m ∈ S ↔ k ≤ m ∧ (m : ℤ) ^ 2 ≤ n + 250 := by
    rw [low]
    simp only [S, Set.mem_setOf_eq, abs_le]
    omega
  have count (j : ℕ) : (Set.Ico k (k + j)).encard = j := by
    rw [← Finset.coe_Ico, Set.encard_coe_eq_coe_finsetCard, Nat.card_Ico, Nat.add_sub_cancel_left]
  -- Exactly fifteen squares means that k+14 is included but k+15 is not.
  have cut : S.encard = 15 ↔
      ((k : ℤ) + 14) ^ 2 ≤ n + 250 ∧ n + 250 < ((k : ℤ) + 15) ^ 2 := by
    constructor
    · intro hc
      constructor
      · by_contra! h
        have sub : S ⊆ Set.Ico k (k + 14) := by
          intro m hm
          obtain ⟨h1, h2⟩ := (mem m).mp hm
          refine ⟨h1, ?_⟩
          by_contra! h3
          have : (k : ℤ) + 14 ≤ m := by exact_mod_cast h3
          nlinarith
        have h' := Set.encard_le_encard sub
        rw [hc, count] at h'
        norm_num at h'
      · by_contra! h
        have sub : Set.Ico k (k + 16) ⊆ S := by
          rintro m ⟨h1, h2⟩
          apply (mem m).mpr
          have : (m : ℤ) ≤ k + 15 := by omega
          exact ⟨h1, by nlinarith⟩
        have h' := Set.encard_le_encard sub
        rw [hc, count] at h'
        norm_num at h'
    · rintro ⟨hl, hu⟩
      have e : S = Set.Ico k (k + 15) := by
        ext m
        rw [mem, Set.mem_Ico]
        apply and_congr_right
        intro _
        constructor
        · intro h
          by_contra! h'
          have : (k : ℤ) + 15 ≤ m := by omega
          nlinarith
        · intro h
          have : (m : ℤ) ≤ k + 14 := by omega
          nlinarith
      rw [e, count]
      rfl
  change ((315 ≤ n ∧ n ≤ 325) ∨ (332 ≤ n ∧ n ≤ 350)) ↔ 0 < n ∧ S.encard = 15
  rw [cut]
  constructor
  · intro h
    have h8 := low 8
    have h9 := low 9
    have h10 := low 10
    norm_num at h8 h9 h10
    rcases h with h | h
    · rw [show k = 9 by omega]
      norm_num
      omega
    · rw [show k = 10 by omega]
      norm_num
      omega
  · rintro ⟨hn, hl, hu⟩
    have hk := (low k).mp le_rfl
    have hk0 : 1 ≤ k := by
      by_contra! h
      rw [show k = 0 by omega] at hu
      norm_num at hu
      omega
    have hp : (↑(k - 1 : ℕ) : ℤ) ^ 2 < n - 250 :=
      lt_of_not_ge (mt (low (k - 1)).mpr (by omega))
    rw [Nat.cast_sub hk0, Nat.cast_one] at hp
    have h1 : (8 : ℤ) < k := by linarith
    have h2 : (k : ℤ) < 11 := by linarith
    rcases (show k = 9 ∨ k = 10 by omega) with he | he <;>
      rw [he] at hp hk hl hu <;> norm_num at hp hk hl hu <;> omega
