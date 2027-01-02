import Mathlib

open BigOperators Real Nat Topology Rat

private lemma sumIntInterval2010 (a b : ℤ) :
    (∑ k ∈ Finset.Icc a b, (k : ℝ)) =
      ((Finset.Icc a b).card : ℝ) * ((a : ℝ) + b) / 2 := by
  have h (k : ℤ) (hk : k ∈ Finset.Icc a b) : a + b - k ∈ Finset.Icc a b := by
    rw [Finset.mem_Icc] at hk ⊢
    omega
  have hr : (∑ k ∈ Finset.Icc a b, ((a + b - k : ℤ) : ℝ)) =
      ∑ k ∈ Finset.Icc a b, (k : ℝ) := by
    exact Finset.sum_bij' (fun k _ => a + b - k) (fun k _ => a + b - k) h h
      (fun _ _ => sub_sub_cancel _ _) (fun _ _ => sub_sub_cancel _ _) (fun _ _ => rfl)
  simp only [Int.cast_sub, Int.cast_add, Finset.sum_sub_distrib,
    Finset.sum_const, nsmul_eq_mul] at hr
  linarith

theorem amc12a_2010_p22 (x : ℝ) : 49 ≤ ∑ k ∈ (Finset.Icc (1:ℤ) (119:ℤ)), abs (k * x - 1) := by
  have hu : Finset.Icc (1 : ℤ) 119 = Finset.Icc 1 84 ∪ Finset.Icc 85 119 := by
    ext k
    simp only [Finset.mem_union, Finset.mem_Icc]
    omega
  have hd : Disjoint (Finset.Icc (1 : ℤ) 84) (Finset.Icc 85 119) := by
    rw [Finset.disjoint_left]
    intro k hk hk'
    rw [Finset.mem_Icc] at hk hk'
    omega
  rw [hu, Finset.sum_union hd]
  calc
    (49 : ℝ) = (∑ k ∈ Finset.Icc (1 : ℤ) 84, (1 - (k : ℝ) * x)) +
        ∑ k ∈ Finset.Icc (85 : ℤ) 119, ((k : ℝ) * x - 1) := by
      simp only [Finset.sum_sub_distrib, ← Finset.sum_mul, sumIntInterval2010,
        Finset.sum_const, nsmul_eq_mul, Int.card_Icc]
      norm_num [show (84 : ℤ).toNat = 84 by rfl, show (35 : ℤ).toNat = 35 by rfl]
    _ ≤ _ := by
      apply _root_.add_le_add
      · apply Finset.sum_le_sum
        intro k _
        rw [← neg_sub]
        exact neg_le_abs _
      · exact Finset.sum_le_sum (fun _ _ => le_abs_self _)
