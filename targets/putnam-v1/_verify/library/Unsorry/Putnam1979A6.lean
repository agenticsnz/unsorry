import Mathlib

open Set

theorem putnam_1979_a6 (n : ℕ)
(p : ℕ → ℝ)
(hp : ∀ i ∈ Finset.range n, p i ∈ Icc 0 1)
: ∃ x ∈ Icc 0 1, (∀ i ∈ Finset.range n, x ≠ p i) ∧ ∑ i ∈ Finset.range n, 1/|x - p i| ≤ 8*n*∑ i ∈ Finset.range n, (1 : ℝ)/(2*i + 1) := by
  by_cases hz : n = 0
  · subst n
    exact ⟨0, by simp⟩
  have hn : (0:ℝ) < n := by exact_mod_cast Nat.pos_of_ne_zero hz
  let I := Finset.range n
  let w (k : ℕ) := (1:ℝ)/(2*k+1)
  let H := ∑ k ∈ I, w k
  -- Distinct ranks contribute at most the first equally many odd reciprocals.
  have ranks (s : Finset ℕ) : ∑ k ∈ s, w k ≤ ∑ k ∈ Finset.range s.card, w k := by
    refine Finset.induction_on_max s (by simp) ?_
    intro k t ht ih
    have hk : k ∉ t := fun h => lt_irrefl _ (ht k h)
    have hc : t.card ≤ k := by
      simpa using Finset.card_le_card (show t ⊆ Finset.range k from
        fun j hj => Finset.mem_range.mpr (ht j hj))
    rw [Finset.sum_insert hk, Finset.card_insert_of_notMem hk, Finset.sum_range_succ, add_comm]
    refine add_le_add ih (one_div_le_one_div_of_le (by positivity) ?_)
    gcongr
  -- Keep n of the 2n midpoints after deleting the bin of each given point.
  let b (i : ℕ) := ⌊2*(n:ℝ)*p i⌋₊
  let x (j : ℕ) := (2*(j:ℝ)+1)/(4*n)
  have hnI : I.card = n := Finset.card_range _
  have enough : n ≤ ((Finset.range (2*n)) \ I.image b).card := by
    refine le_trans ?_ (Finset.le_card_sdiff _ _)
    rw [Finset.card_range]
    have := Finset.card_image_le (s := I) (f := b)
    omega
  obtain ⟨U, hU, hcard⟩ := Finset.exists_subset_card_eq enough
  have out (i) (hi : i ∈ I) (j) (hj : j ∈ U) : j ≠ b i := by
    rintro rfl
    exact (Finset.mem_sdiff.mp (hU hj)).2 (Finset.mem_image_of_mem b hi)
  let d (i j : ℕ) := if j < b i then b i - j - 1 else j - b i - 1
  have dist (i) (hi : i ∈ I) (j) (hj : j ∈ U) :
      (2*(d i j:ℝ)+1)/(4*n) ≤ |x j - p i| := by
    have low : (b i:ℝ) ≤ 2*n*p i := Nat.floor_le (by have := (hp i hi).1; positivity)
    have high : 2*(n:ℝ)*p i < b i + 1 := Nat.lt_floor_add_one _
    have hne := out i hi j hj
    unfold x d
    by_cases e : j < b i
    · rw [if_pos e, Nat.cast_sub (by omega), Nat.cast_sub (by omega), Nat.cast_one]
      refine le_trans ?_ (neg_le_abs _)
      rw [neg_sub, le_sub_iff_add_le, ← add_div, div_le_iff₀ (by positivity)]
      linarith
    · rw [if_neg e, Nat.cast_sub (by omega), Nat.cast_sub (by omega), Nat.cast_one]
      refine le_trans ?_ (le_abs_self _)
      rw [le_sub_comm, div_sub_div_same]
      rw [le_div_iff₀ (by positivity)]
      linarith
  have side (i : ℕ) (s : Finset ℕ) (hs : s ⊆ U) (hin : Set.InjOn (d i) s) :
      ∑ j ∈ s, w (d i j) ≤ H := by
    rw [← Finset.sum_image hin]
    refine (ranks _).trans (Finset.sum_le_sum_of_subset_of_nonneg
      (Finset.range_mono ?_) (by intros; unfold w; positivity))
    exact Finset.card_image_le.trans ((Finset.card_le_card hs).trans_eq hcard)
  have row (i) (hi : i ∈ I) : ∑ j ∈ U, 1/|x j-p i| ≤ 8*n*H := by
    have hd : ∑ j ∈ U, w (d i j) ≤ H + H := by
      rw [← Finset.sum_filter_add_sum_filter_not U (fun j => j < b i)]
      apply add_le_add
      · apply side i _ (Finset.filter_subset _ _)
        intro u hu v hv e
        obtain ⟨_, h⟩ := Finset.mem_filter.mp hu
        obtain ⟨_, g⟩ := Finset.mem_filter.mp hv
        simp only [d, if_pos h, if_pos g] at e
        omega
      · apply side i _ (Finset.filter_subset _ _)
        intro u hu v hv e
        obtain ⟨hu, h⟩ := Finset.mem_filter.mp hu
        obtain ⟨hv, g⟩ := Finset.mem_filter.mp hv
        have := out i hi u hu
        have hv' := out i hi v hv
        simp only [d, if_neg h, if_neg g] at e
        omega
    calc
      _ ≤ ∑ j ∈ U, 4*n*w (d i j) := by
        refine Finset.sum_le_sum fun j hj => ?_
        refine (one_div_le_one_div_of_le (by positivity) (dist i hi j hj)).trans_eq ?_
        unfold w
        field_simp
      _ = 4*n*∑ j ∈ U, w (d i j) := (Finset.mul_sum ..).symm
      _ ≤ 4*n*(H+H) := by gcongr
      _ = 8*n*H := by ring
  have av : ∑ j ∈ U, ∑ i ∈ I, 1/|x j-p i| ≤ ∑ _j ∈ U, 8*n*H := by
    rw [Finset.sum_comm]
    refine (Finset.sum_le_sum row).trans_eq ?_
    rw [Finset.sum_const, Finset.sum_const, hcard, hnI]
  obtain ⟨j, hj, hj'⟩ := Finset.exists_le_of_sum_le
    (Finset.card_pos.mp (by omega)) av
  have hjn : j < 2*n := Finset.mem_range.mp (Finset.mem_sdiff.mp (hU hj)).1
  have hreal : (j:ℝ)+1 ≤ 2*n := by exact_mod_cast (show j+1 ≤ 2*n from hjn)
  refine ⟨x j, ⟨by unfold x; positivity, ?_⟩, ?_, hj'⟩
  · unfold x
    rw [div_le_iff₀ (by positivity)]
    linarith
  · intro i hi e
    have g := dist i hi j hj
    rw [e, sub_self, abs_zero] at g
    exact (not_lt.mpr g) (by positivity)
