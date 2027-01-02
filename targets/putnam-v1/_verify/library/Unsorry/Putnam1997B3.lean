import Mathlib

open Filter Topology Bornology Set
abbrev putnam_1997_b3_solution : Set ℕ := {n | (1 ≤ n ∧ n ≤ 4) ∨ (20 ≤ n ∧ n ≤ 24) ∨ (100 ≤ n ∧ n ≤ 104) ∨ (120 ≤ n ∧ n ≤ 124)}

theorem putnam_1997_b3 (n : ℕ)
(hn : n > 0)
: n ∈ putnam_1997_b3_solution ↔ ¬5 ∣ (∑ m ∈ Finset.Icc 1 n, 1/m : ℚ).den := by
  let H : ℕ → ℚ := Nat.rec (0:ℚ) fun k q => q + (1:ℚ)/↑(k+1)
  have step (k : ℕ) : H (k+1) = H k + (1:ℚ)/↑(k+1) := rfl
  have hs (k : ℕ) : (∑ m ∈ Finset.Icc 1 k, (1:ℚ)/m) = H k := by
    induction k with
    | zero => simp [H]
    | succ k ih =>
      have e : Finset.Icc 1 (k+1) = insert (k+1) (Finset.Icc 1 k) := by
        ext m
        simp only [Finset.mem_Icc, Finset.mem_insert]
        omega
      rw [step, e, Finset.sum_insert (by simp), ih, add_comm]
  rw [hs]
  let good (q : ℚ) := ¬5 ∣ q.den
  have mul {a b : ℚ} (ha : good a) (hb : good b) {c : ℚ} (hc : c.den ∣ a.den*b.den) :
      good c := fun h => ((show Nat.Prime 5 by decide).dvd_mul.mp (h.trans hc)).elim ha hb
  -- Terms whose indices are not multiples of five do not introduce a factor five.
  have rest (k : ℕ) : good (H k - H (k/5)/5) := by
    induction k with
    | zero => unfold H good; norm_num
    | succ k ih =>
      rw [step]
      by_cases hd : 5 ∣ k+1
      · have e : (k+1)/5 = k/5 + 1 := by omega
        have eq : k+1 = 5*(k/5+1) := by omega
        rw [e, step, eq]
        push_cast
        convert ih using 1
        rw [div_mul_eq_div_div_swap]
        ring
      · rw [show (k+1)/5 = k/5 by omega, add_sub_right_comm]
        refine mul ih ?_ (Rat.add_den_dvd _ _)
        unfold good
        rw [one_div, Rat.inv_natCast_den_of_pos (Nat.succ_pos k)]
        exact hd
  have reduce (k : ℕ) : good (H k) ↔ good (H (k/5)/5) := by
    constructor
    · intro h
      have h' := mul h (rest k) (Rat.sub_den_dvd _ _)
      rwa [sub_sub_cancel] at h'
    · intro h
      have h' := mul (rest k) h (Rat.add_den_dvd _ _)
      rwa [sub_add_cancel] at h'
  -- Only these four short blocks can occur as a parent in the recursion.
  have table (k : ℕ) (hk : k ≤ 4 ∨ (20 ≤ k ∧ k ≤ 24) ∨
      (100 ≤ k ∧ k ≤ 104) ∨ (120 ≤ k ∧ k ≤ 124)) :
      good (H k/5) ↔ k=0 ∨ k=4 ∨ k=20 ∨ k=24 := by
    unfold good H
    rcases hk with h | ⟨h,g⟩ | ⟨h,g⟩ | ⟨h,g⟩ <;> interval_cases k <;> decide +kernel
  change n ∈ putnam_1997_b3_solution ↔ good (H n)
  induction n using Nat.strong_induction_on with
  | h n ih =>
    rw [reduce]
    simp only [putnam_1997_b3_solution, Set.mem_setOf_eq] at ih ⊢
    have cand (h : good (H (n/5)/5)) :
        n/5 ≤ 4 ∨ (20 ≤ n/5 ∧ n/5 ≤ 24) ∨
        (100 ≤ n/5 ∧ n/5 ≤ 104) ∨ (120 ≤ n/5 ∧ n/5 ≤ 124) := by
      by_cases e : n/5 = 0
      · omega
      have mul5 : good (5:ℚ) := by unfold good; norm_num
      have h' := mul h mul5 (Rat.mul_den_dvd _ _)
      rw [div_mul_cancel₀ _ (by norm_num : (5:ℚ) ≠ 0)] at h'
      have := (ih (n/5) (by omega) (by omega)).mpr h'
      omega
    constructor
    · intro h
      exact (table (n/5) (by omega)).mpr (by omega)
    · intro h
      have := (table (n/5) (cand h)).mp h
      omega
