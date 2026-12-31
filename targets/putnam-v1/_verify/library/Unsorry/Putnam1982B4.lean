import Mathlib

open Set Function Filter Topology Polynomial Real
abbrev putnam_1982_b4_solution : Prop × Prop := (True, True)

theorem putnam_1982_b4 (P : Finset ℤ → Prop)
    (P_def : ∀ n, P n ↔ n.Nonempty ∧ ∀ k, ∏ i ∈ n, i ∣ ∏ i ∈ n, (i + k)) :
    ((∀ n, P n → 1 ∈ n ∨ -1 ∈ n) ↔ putnam_1982_b4_solution.1) ∧
    ((∀ n, P n → (∀ i ∈ n, 0 < i) → n = Finset.Icc (1 : ℤ) n.card) ↔ putnam_1982_b4_solution.2) := by
  -- A translate avoiding zero cannot have smaller absolute product.
  have minimal (s : Finset ℤ) (hs : P s) (k : ℤ) (hk : k ∉ s) :
      (∏ i ∈ s, |i|) ≤ ∏ i ∈ s, |i-k| := by
    have h := ((P_def s).mp hs).2 (-k)
    simp only [← sub_eq_add_neg] at h
    have ne : (∏ i ∈ s, (i-k)) ≠ 0 := Finset.prod_ne_zero_iff.mpr fun i hi =>
      sub_ne_zero.mpr (fun e => hk (e ▸ hi))
    have e := Int.natAbs_le_of_dvd_ne_zero h ne
    rw [← Finset.abs_prod, ← Finset.abs_prod, ← Int.natCast_natAbs, ← Int.natCast_natAbs]
    exact_mod_cast e
  refine ⟨iff_of_true ?_ trivial, iff_of_true ?_ trivial⟩
  · intro s hs
    obtain ⟨hne,div⟩ := (P_def s).mp hs
    have nz (i) (hi : i ∈ s) : i ≠ 0 := by
      intro e
      have h := div (1-s.min' hne)
      rw [Finset.prod_eq_zero hi e, zero_dvd_iff] at h
      apply Finset.prod_ne_zero_iff.mpr _ h
      intro j hj
      have := s.min'_le j hj
      omega
    by_contra! miss
    have le := mul_le_mul (minimal s hs 1 miss.1) (minimal s hs (-1) miss.2)
      (Finset.prod_nonneg fun i _ => abs_nonneg i)
      (Finset.prod_nonneg fun i _ => abs_nonneg _)
    rw [← Finset.prod_mul_distrib, ← Finset.prod_mul_distrib] at le
    apply le.not_gt
    refine Finset.prod_lt_prod_of_nonempty ?_ ?_ hne
    · intro i hi
      exact mul_pos (abs_pos.mpr (sub_ne_zero.mpr (fun h => miss.1 (h ▸ hi))))
        (abs_pos.mpr (sub_ne_zero.mpr (fun h => miss.2 (h ▸ hi))))
    · intro i hi
      have he := nz i hi
      have h1 : i ≠ 1 := fun h => miss.1 (h ▸ hi)
      have h2 : i ≠ -1 := fun h => miss.2 (h ▸ hi)
      have hh : 0 ≤ (i-1)*(i- -1) := by
        rcases (by omega : i ≤ -2 ∨ 2 ≤ i) with h|h <;> nlinarith
      rw [← abs_mul, ← abs_mul, abs_of_nonneg hh, abs_of_nonneg (mul_self_nonneg i)]
      linarith
  · intro s hs pos
    have cover (k : ℕ) (hk : 1 ≤ k) (hcard : k ≤ s.card) : (k:ℤ) ∈ s := by
      induction k using Nat.strong_induction_on with
      | h k ih =>
        by_contra miss
        have earlier (i : ℤ) (hi : 1 ≤ i) (lt : i < k) : i ∈ s := by
          have h := ih i.toNat (by omega) (by omega) (by omega)
          rwa [Int.toNat_of_nonneg (by omega)] at h
        obtain ⟨j,hj,high⟩ : ∃ j ∈ s, (k:ℤ) < j := by
          by_contra! none
          have sub : s ⊆ Finset.Icc (1:ℤ) (k-1) := by
            intro i hi
            have ne : i ≠ k := fun h => miss (h ▸ hi)
            have := none i hi
            have := pos i hi
            rw [Finset.mem_Icc]
            omega
          have bound := Finset.card_le_card sub
          rw [Int.card_Icc] at bound
          omega
        -- Reflect the occupied initial interval about k/2 and fix all larger entries.
        let σ (i : ℤ) := if i < k then k-i else i
        have mem (i) (hi : i ∈ s) : σ i ∈ s := by
          have := pos i hi
          unfold σ
          split
          · exact earlier _ (by omega) (by omega)
          · exact hi
        have inv (i) (hi : i ∈ s) : σ (σ i) = i := by
          have := pos i hi
          unfold σ
          split_ifs <;> omega
        have perm : (∏ i ∈ s, |σ i - k|) = ∏ i ∈ s, |i - (k:ℤ)| :=
          Finset.prod_nbij' σ σ mem mem inv inv (fun _ _ => rfl)
        have h := minimal s hs k miss
        rw [← perm] at h
        apply h.not_gt
        refine Finset.prod_lt_prod ?_ ?_ ⟨j,hj,?_⟩
        · intro i hi
          exact abs_pos.mpr (sub_ne_zero.mpr fun e => miss (e ▸ mem i hi))
        · intro i hi
          have := pos i hi
          unfold σ
          rw [abs_of_pos this, abs_le]
          split <;> constructor <;> omega
        · unfold σ
          rw [if_neg high.not_gt, abs_of_pos (pos j hj), abs_lt]
          constructor <;> omega
    have sub : Finset.Icc (1:ℤ) s.card ⊆ s := by
      intro i hi
      rw [Finset.mem_Icc] at hi
      have h := cover i.toNat (by omega) (by omega)
      rwa [Int.toNat_of_nonneg (by omega)] at h
    exact (Finset.eq_of_subset_of_card_le sub (by rw [Int.card_Icc]; omega)).symm
