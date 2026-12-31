import Mathlib

open EuclideanGeometry Filter Topology Set MeasureTheory Metric

private lemma small_tail (z : ℂ) (hz : ‖z‖ < (Real.sqrt 5 - 1)/2)
    (s t : Finset ℕ) (hs : ∀ i ∈ s, 2 ≤ i) (ht : ∀ i ∈ t, 2 ≤ i) :
    1 + ((∑ i ∈ s, z^i) - ∑ i ∈ t, z^i) ≠ 0 := by
  have h₀ := norm_nonneg z
  have hr : ‖z‖^2 + ‖z‖ < 1 := by
    have hsq : (2 * ‖z‖ + 1)^2 < (Real.sqrt 5)^2 := by
      apply pow_lt_pow_left₀ (by linarith) (by positivity) (by decide)
    rw [Real.sq_sqrt (by norm_num)] at hsq
    nlinarith
  have h₁ : ‖z‖ < 1 := by nlinarith
  have miss (i : ℕ) (hi : i < 2) : i ∉ s ∪ t := by
    intro h
    rcases Finset.mem_union.mp h with h | h
    · exact hi.not_ge (hs i h)
    · exact hi.not_ge (ht i h)
  have bound : (∑ i ∈ s ∪ t, ‖z‖^i) < 1 := by
    have h := (summable_geometric_of_lt_one h₀ h₁).sum_le_tsum
      (insert 0 (insert 1 (s ∪ t))) (fun i _ => pow_nonneg h₀ i)
    rw [tsum_geometric_of_lt_one h₀ h₁, Finset.sum_insert (by simp [miss 0 (by decide)]),
      Finset.sum_insert (miss 1 (by decide)), pow_zero, pow_one] at h
    have hu : (1 - ‖z‖)⁻¹ < 2 + ‖z‖ := by
      rw [← one_div]
      exact (div_lt_iff₀ (by linarith : 0 < 1 - ‖z‖)).mpr (by nlinarith)
    linarith
  let a (i : ℕ) : ℂ := (if i ∈ s then z^i else 0) - (if i ∈ t then z^i else 0)
  have hnorm : ‖∑ i ∈ s ∪ t, a i‖ < 1 := by
    refine lt_of_le_of_lt ((norm_sum_le _ _).trans (Finset.sum_le_sum ?_)) bound
    intro i _
    unfold a
    split_ifs <;> simp [norm_pow, pow_nonneg h₀]
  have he : ∑ i ∈ s ∪ t, a i = (∑ i ∈ s, z^i) - ∑ i ∈ t, z^i := by
    unfold a
    rw [Finset.sum_sub_distrib, Finset.sum_ite_mem, Finset.sum_ite_mem,
      Finset.union_inter_cancel_left, Finset.union_inter_cancel_right]
  rw [← he]
  intro h
  rw [eq_neg_of_add_eq_zero_right h, norm_neg, norm_one] at hnorm
  exact (lt_irrefl _) hnorm

theorem putnam_1972_b6 (k : ℕ)
(hk : k ≥ 1)
(n : Fin k → ℤ)
(hn : ∀ i : Fin k, n i > 0)
(hn' : ∀ i j : Fin k, i < j → n i < n j)
(zpoly : ℂ → ℂ)
(hzpoly : zpoly = fun z => 1 + ∑ i : Fin k, z^(n i))
: ∀ z : ℂ, z ∈ ball 0 ((Real.sqrt 5 - 1)/2) → zpoly z ≠ 0 := by
  intro z hz
  rw [Metric.mem_ball, dist_zero_right] at hz
  let m (i : Fin k) := (n i).toNat
  have hm (i : Fin k) : (m i : ℤ) = n i := Int.toNat_of_nonneg (hn i).le
  have inc : StrictMono m := by
    intro i j hij
    have h := hn' i j hij
    rw [← hm i, ← hm j] at h
    exact_mod_cast h
  let s := Finset.univ.image m
  have pos : ∀ j ∈ s, 0 < j := by
    intro j hj
    obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hj
    have h := hn i
    unfold m
    omega
  have eval : zpoly z = 1 + ∑ j ∈ s, z^j := by
    rw [hzpoly]
    dsimp only [s]
    rw [Finset.sum_image inc.injective.injOn]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    rw [← zpow_natCast, hm]
  rw [eval]
  let first : Fin k := ⟨0, hk⟩
  by_cases hfirst : m first = 1
  · have hone : 1 ∈ s := Finset.mem_image.mpr ⟨first, Finset.mem_univ _, hfirst⟩
    let t := s.image (fun j => j + 1)
    have ht : ∀ j ∈ t, 2 ≤ j := by
      intro j hj
      obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hj
      have := pos i hi
      omega
    have hs : ∀ j ∈ s.erase 1, 2 ≤ j := by
      intro j hj
      obtain ⟨hne, hj⟩ := Finset.mem_erase.mp hj
      have := pos j hj
      omega
    have shift : (∑ j ∈ t, z^j) = (∑ j ∈ s, z^j) * z := by
      unfold t
      rw [Finset.sum_image (by intro i _ j _ h; exact Nat.add_right_cancel h), Finset.sum_mul]
      simp only [pow_succ]
    intro h
    apply small_tail z hz _ _ hs ht
    have hsum := Finset.add_sum_erase s (fun j => z^j) hone
    simp only [pow_one] at hsum
    rw [shift]
    linear_combination (1 - z) * h + hsum
  · have hs : ∀ j ∈ s, 2 ≤ j := by
      intro j hj
      obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hj
      have hle := inc.monotone (show first ≤ i from Nat.zero_le i.val)
      have hp := pos (m first) (Finset.mem_image.mpr ⟨first, Finset.mem_univ _, rfl⟩)
      omega
    simpa using small_tail z hz s ∅ hs (by simp)
