import Mathlib

theorem putnam_2006_b2 (n : ℕ)
(npos : n > 0)
(X : Finset ℝ)
(hXcard : X.card = n)
: (∃ S ⊆ X, S ≠ ∅ ∧ ∃ m : ℤ, |m + ∑ s ∈ S, s| ≤ 1 / (n + 1)) := by
  classical
  let A (i : ℕ) := (X.toList.take i).toFinset
  let t (i : ℕ) := ∑ x ∈ A i, x
  let z (i : ℕ) := Int.fract (t i) * (n + 1 : ℝ)
  have hn : 0 < (n + 1 : ℝ) := by positivity
  have hcard (i : ℕ) (hi : i ≤ n) : (A i).card = i := by
    unfold A
    rw [List.toFinset_card_of_nodup (X.nodup_toList.sublist (List.take_sublist _ _)),
      List.length_take, Finset.length_toList, hXcard, min_eq_left hi]
  have hsub (i : ℕ) : A i ⊆ X := by
    intro x hx
    exact Finset.mem_toList.mp ((List.take_sublist i X.toList).subset
      (List.mem_toFinset.mp hx))
  -- A fractional part near one already gives a suitable nonempty prefix.
  by_cases h : ∃ i ≤ n, (n : ℝ) ≤ z i
  · obtain ⟨i, hi, hz⟩ := h
    have hi0 : i ≠ 0 := by
      intro he
      subst i
      have : (0 : ℝ) < n := by exact_mod_cast npos
      simp [z, t, A, this.not_ge] at hz
    refine ⟨A i, hsub i, ?_, -⌊t i⌋ - 1, ?_⟩
    · intro he
      have := hcard i hi
      rw [he, Finset.card_empty] at this
      exact hi0 this.symm
    · change |((↑(-⌊t i⌋ - 1 : ℤ)) : ℝ) + t i| ≤ _
      rw [Int.cast_sub, Int.cast_neg, Int.cast_one, show -↑⌊t i⌋ - 1 + t i =
        Int.fract (t i) - 1 by linarith [Int.fract_add_floor (t i)],
        abs_of_neg (sub_neg.mpr (Int.fract_lt_one _)), le_div_iff₀ hn]
      unfold z at hz
      linarith
  -- All n+1 prefix sums now fall into just n bins of width 1/(n+1).
  push Not at h
  have maps : Set.MapsTo (fun i => ⌊z i⌋₊) (Finset.range (n + 1) : Set ℕ)
      (Finset.range n : Set ℕ) := by
    intro i hi
    apply Finset.mem_range.mpr
    exact (Nat.floor_lt (mul_nonneg (Int.fract_nonneg _) hn.le)).mpr
      (h i (Nat.le_of_lt_succ (Finset.mem_range.mp hi)))
  obtain ⟨i, hi, j, hj, hij, he⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to
    (by simp : (Finset.range n).card < (Finset.range (n + 1)).card) maps
  obtain ⟨i, j, hij, hj, he⟩ : ∃ i j, i < j ∧ j ≤ n ∧ ⌊z i⌋₊ = ⌊z j⌋₊ := by
    rcases lt_or_gt_of_ne hij with hlt | hgt
    · exact ⟨i, j, hlt, Nat.le_of_lt_succ (Finset.mem_range.mp hj), he⟩
    · exact ⟨j, i, hgt, Nat.le_of_lt_succ (Finset.mem_range.mp hi), he.symm⟩
  have hs : A i ⊆ A j := by
    intro x hx
    exact List.mem_toFinset.mpr (List.take_subset_take_left _ hij.le
      (List.mem_toFinset.mp hx))
  refine ⟨A j \ A i, (Finset.sdiff_subset.trans (hsub j)), ?_, ⌊t i⌋ - ⌊t j⌋, ?_⟩
  · have hp : 0 < (A j \ A i).card := by
      rw [Finset.card_sdiff_of_subset hs, hcard j hj, hcard i (hij.le.trans hj)]
      omega
    exact (Finset.card_pos.mp hp).ne_empty
  · have hsum : ∑ x ∈ A j \ A i, x = t j - t i :=
      eq_sub_of_add_eq (Finset.sum_sdiff hs)
    rw [Int.cast_sub, hsum, show (↑⌊t i⌋ : ℝ) - ↑⌊t j⌋ + (t j - t i) =
      Int.fract (t j) - Int.fract (t i) by
        linarith [Int.fract_add_floor (t j), Int.fract_add_floor (t i)]]
    rw [le_div_iff₀ hn, ← abs_of_pos hn, ← abs_mul, sub_mul, abs_le]
    have low (k : ℕ) := Nat.floor_le (show 0 ≤ z k from mul_nonneg (Int.fract_nonneg _) hn.le)
    change -1 ≤ z j - z i ∧ z j - z i ≤ 1
    have hi' := low i
    have hi'' := Nat.lt_floor_add_one (z i)
    rw [he] at hi' hi''
    constructor <;> linarith [low j, Nat.lt_floor_add_one (z j)]
