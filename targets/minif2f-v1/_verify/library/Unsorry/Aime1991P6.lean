import Mathlib

/-!
Goal `aime-1991-p6` (AIME 1991, Problem 6):
If `∑ k ∈ Finset.Icc 19 91, ⌊r + k / 100⌋ = 546`, then `⌊100 * r⌋ = 743`.
Splitting the 73-term sum at `k = 56` and `k = 57` forces `r + 56 / 100 < 8 ≤ r + 57 / 100`.
-/

theorem aime_1991_p6 (r : ℝ)
    (h₀ : (∑ k ∈ Finset.Icc (19 : ℕ) 91, Int.floor (r + k / 100)) = 546) :
    Int.floor (100 * r) = 743 := by
  have hupper : r + (56 : ℝ) / 100 < 8 := by
    by_contra h
    push_neg at h
    have hsplit : Finset.Icc (19 : ℕ) 91 = Finset.Icc 19 55 ∪ Finset.Icc 56 91 := by
      ext k; simp only [Finset.mem_union, Finset.mem_Icc]; omega
    have hdisj : Disjoint (Finset.Icc (19 : ℕ) 55) (Finset.Icc 56 91) := by
      rw [Finset.disjoint_left]; intro k h1 h2
      simp only [Finset.mem_Icc] at h1 h2; omega
    have hsum1 : ∑ k ∈ Finset.Icc (19 : ℕ) 55, (7 : ℤ) ≤
        ∑ k ∈ Finset.Icc (19 : ℕ) 55, Int.floor (r + k / 100) := by
      refine Finset.sum_le_sum fun k hk => ?_
      simp only [Finset.mem_Icc] at hk
      apply Int.le_floor.mpr
      have hk' : (19 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk.1
      push_cast; linarith
    have hsum2 : ∑ k ∈ Finset.Icc (56 : ℕ) 91, (8 : ℤ) ≤
        ∑ k ∈ Finset.Icc (56 : ℕ) 91, Int.floor (r + k / 100) := by
      refine Finset.sum_le_sum fun k hk => ?_
      simp only [Finset.mem_Icc] at hk
      apply Int.le_floor.mpr
      have hk' : (56 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk.1
      push_cast; linarith
    rw [hsplit, Finset.sum_union hdisj] at h₀
    simp only [Finset.sum_const, Nat.card_Icc, nsmul_eq_mul] at hsum1 hsum2
    norm_num at hsum1 hsum2
    omega
  have hlower : (8 : ℝ) ≤ r + (57 : ℝ) / 100 := by
    by_contra h
    push_neg at h
    have hsplit : Finset.Icc (19 : ℕ) 91 = Finset.Icc 19 57 ∪ Finset.Icc 58 91 := by
      ext k; simp only [Finset.mem_union, Finset.mem_Icc]; omega
    have hdisj : Disjoint (Finset.Icc (19 : ℕ) 57) (Finset.Icc 58 91) := by
      rw [Finset.disjoint_left]; intro k h1 h2
      simp only [Finset.mem_Icc] at h1 h2; omega
    have hsum1 : ∑ k ∈ Finset.Icc (19 : ℕ) 57, Int.floor (r + k / 100) ≤
        ∑ k ∈ Finset.Icc (19 : ℕ) 57, (7 : ℤ) := by
      refine Finset.sum_le_sum fun k hk => ?_
      simp only [Finset.mem_Icc] at hk
      have hlt : Int.floor (r + (k : ℝ) / 100) < (8 : ℤ) := by
        apply Int.floor_lt.mpr
        have hk' : (k : ℝ) ≤ 57 := by exact_mod_cast hk.2
        push_cast; linarith
      omega
    have hsum2 : ∑ k ∈ Finset.Icc (58 : ℕ) 91, Int.floor (r + k / 100) ≤
        ∑ k ∈ Finset.Icc (58 : ℕ) 91, (8 : ℤ) := by
      refine Finset.sum_le_sum fun k hk => ?_
      simp only [Finset.mem_Icc] at hk
      have hlt : Int.floor (r + (k : ℝ) / 100) < (9 : ℤ) := by
        apply Int.floor_lt.mpr
        have hk' : (k : ℝ) ≤ 91 := by exact_mod_cast hk.2
        push_cast; linarith
      omega
    rw [hsplit, Finset.sum_union hdisj] at h₀
    simp only [Finset.sum_const, Nat.card_Icc, nsmul_eq_mul] at hsum1 hsum2
    norm_num at hsum1 hsum2
    omega
  rw [Int.floor_eq_iff]
  constructor <;> norm_num <;> linarith
