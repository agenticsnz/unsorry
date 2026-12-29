import Mathlib

open Topology Filter Polynomial Set
abbrev putnam_2001_b6_solution : Prop := True

theorem putnam_2001_b6 :
  (∀ a : ℤ → ℝ,
    (∀ n ≥ 1, a n > 0 ∧ a n < a (n + 1)) →
    (Tendsto (fun n : ℤ => a (n + 1) / (n + 1)) atTop (𝓝 0)) →
    {n : ℤ | n > 0 ∧ (∀ i ∈ Set.Icc 1 (n - 1), a (n - i) + a (n + i) < 2 * a n)}.Infinite)
  ↔ putnam_2001_b6_solution := by
  classical
  refine iff_true_intro ?_
  intro a ha hlim
  have hm : MonotoneOn a (Ici 1) :=
    monotoneOn_of_le_add_one ordConnected_Ici fun i _ hi _ => (ha i hi).2.le
  apply Set.infinite_of_forall_exists_gt
  intro b
  let m := max b 1
  have hbm : b ≤ m := le_max_left _ _
  have hm1 : 1 ≤ m := le_max_right _ _
  have hm0 : 0 < (m : ℝ) := by exact_mod_cast (show 0 < m by omega)
  let t := (a (m + 1) - a m) / ((m : ℝ) + 1)
  have ht : 0 < t := div_pos (sub_pos.mpr (ha m hm1).2) (by positivity)
  let f (j : ℤ) := a j - t * j
  have he : f (m + 1) = a m := by
    unfold f t
    rw [Int.cast_add, Int.cast_one, div_mul_cancel₀ _ (by positivity), sub_sub_cancel]
  obtain ⟨N, hN⟩ := eventually_atTop.mp ((tendsto_order.mp hlim).2 t ht)
  let I := Finset.Icc 1 (max N (m + 1))
  have hI : m + 1 ∈ I := Finset.mem_Icc.mpr ⟨by omega, le_max_right _ _⟩
  obtain ⟨p, hp, hmax⟩ := I.exists_max_image f ⟨_, hI⟩
  have hpa : a m ≤ f p := he ▸ hmax _ hI
  have outside (j : ℤ) (hj : 1 ≤ j) (hout : j ∉ I) : f j < f p := by
    have hgt : max N (m + 1) < j := lt_of_not_ge fun u =>
      hout (Finset.mem_Icc.mpr ⟨hj, u⟩)
    have hbound := hN (j - 1) (by omega)
    simp only [sub_add_cancel, Int.cast_sub, Int.cast_one] at hbound
    have hj' : 0 < (j : ℝ) := by exact_mod_cast (show 0 < j by omega)
    exact (sub_neg.mpr ((div_lt_iff₀ hj').mp hbound)).trans_le
      ((ha m hm1).1.le.trans hpa)
  have hg (j : ℤ) (hj : 1 ≤ j) : f j ≤ f p := by
    by_cases h : j ∈ I
    · exact hmax j h
    · exact (outside j hj h).le
  let J := I.filter fun j => f j = f p
  have hJ : p ∈ J := Finset.mem_filter.mpr ⟨hp, rfl⟩
  obtain ⟨n, hn, hr⟩ := J.exists_max_image id ⟨_, hJ⟩
  obtain ⟨hnI, hnmax⟩ := Finset.mem_filter.mp hn
  have hn1 := (Finset.mem_Icc.mp hnI).1
  have hmn : m < n := by
    by_contra! h
    have hn0 : 0 < (n : ℝ) := by exact_mod_cast (show 0 < n by omega)
    have hlt : f n < a m := (sub_lt_self _ (mul_pos ht hn0)).trans_le (hm hn1 hm1 h)
    exact hlt.not_ge (hnmax.symm ▸ hpa)
  refine ⟨n, ⟨by omega, ?_⟩, hbm.trans_lt hmn⟩
  intro i hi
  obtain ⟨hi1, hi2⟩ := Set.mem_Icc.mp hi
  have left := hg (n - i) (by omega)
  have right : f (n + i) < f p := by
    apply lt_of_le_of_ne (hg (n + i) (by omega))
    intro h
    have hiI : n + i ∈ I := by
      by_contra hout
      exact (outside (n + i) (by omega) hout).ne h
    have hle : n + i ≤ n := hr _ (Finset.mem_filter.mpr ⟨hiI, h⟩)
    omega
  rw [← hnmax] at left right
  unfold f at left right
  rw [Int.cast_sub] at left
  rw [Int.cast_add] at right
  linarith
