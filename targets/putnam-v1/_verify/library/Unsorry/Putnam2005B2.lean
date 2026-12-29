import Mathlib

section

open Set

private lemma lengthBound {n : ℕ} {k : ℕ → ℤ}
    (hp : ∀ i ∈ Finset.range n, k i > 0)
    (hs : ∑ i ∈ Finset.range n, k i = 5 * n - 4)
    (hr : ∑ i ∈ Finset.range n, (1 : ℝ) / k i = 1) :
    n ≤ 4 ∧ (n = 4 → ∀ i ∈ Finset.range n, k i = 4) := by
  let g (i : ℕ) := ((k i : ℝ) - 4) ^ 2 / k i
  have pos (i : ℕ) (hi : i ∈ Finset.range n) : (0 : ℝ) < k i := by
    exact_mod_cast hp i hi
  have hnn (i : ℕ) (hi : i ∈ Finset.range n) : 0 ≤ g i :=
    div_nonneg (sq_nonneg _) (pos i hi).le
  have ht : ∑ i ∈ Finset.range n, g i = 12 - 3 * (n : ℝ) := by
    have hs' : ∑ i ∈ Finset.range n, (k i : ℝ) = 5 * n - 4 := by exact_mod_cast hs
    calc
      _ = ∑ i ∈ Finset.range n, ((k i : ℝ) - 8 + 16 * (1 / k i)) := by
        refine Finset.sum_congr rfl fun i hi => ?_
        have h := pos i hi
        unfold g
        field_simp
        ring
      _ = _ := by
        rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, hs', hr,
          Finset.sum_const, Finset.card_range, nsmul_eq_mul]
        ring
  constructor
  · have h := Finset.sum_nonneg hnn
    rw [ht] at h
    have : (n : ℝ) ≤ 4 := by linarith
    exact_mod_cast this
  · intro he i hi
    have hzero : ∑ j ∈ Finset.range n, g j = 0 := by rw [ht, he]; norm_num
    have hg := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp hzero i hi
    have hz := (div_eq_zero_iff.mp hg).resolve_right (pos i hi).ne'
    have e : (k i : ℝ) = 4 := sub_eq_zero.mp (sq_eq_zero_iff.mp hz)
    exact_mod_cast e

private lemma possibleEntry {x y z : ℤ} (hx : 0 < x) (hy : 0 < y) (hz : 0 < z)
    (hs : x + y + z = 11) (hp : x * y + x * z + y * z = x * y * z) :
    x = 2 ∨ x = 3 ∨ x = 6 := by
  have hdiv : x - 1 ∣ 10 := by
    refine ⟨y * z + x - 10, ?_⟩
    nlinarith [congrArg (fun t => x * t) hs]
  have hx' : x ≤ 9 := by omega
  interval_cases x <;> first | (norm_num; done) | norm_num at hdiv

end

open Nat Set
abbrev putnam_2005_b2_solution : Set (ℕ × (ℕ → ℤ)) := {(n, k) : ℕ × (ℕ → ℤ) | (n = 1 ∧ k 0 = 1) ∨ (n = 3 ∧ (k '' {0, 1, 2} = {2, 3, 6})) ∨ (n = 4 ∧ (∀ i : Fin 4, k i = 4))}

theorem putnam_2005_b2 : {((n : ℕ), (k : ℕ → ℤ)) | (n > 0) ∧ (∀ i ∈ Finset.range n, k i > 0) ∧ (∑ i ∈ Finset.range n, k i = 5 * n - 4) ∧ (∑ i : Finset.range n, (1 : ℝ) / (k i) = 1)} = putnam_2005_b2_solution := by
  ext ⟨n, k⟩
  change (n > 0 ∧ (∀ i ∈ Finset.range n, k i > 0) ∧
    (∑ i ∈ Finset.range n, k i = 5 * n - 4) ∧
    (∑ i : Finset.range n, (1 : ℝ) / k i = 1)) ↔
    (n = 1 ∧ k 0 = 1) ∨ (n = 3 ∧ k '' {0, 1, 2} = {2, 3, 6}) ∨
    (n = 4 ∧ ∀ i : Fin 4, k i = 4)
  rw [Finset.sum_coe_sort (s := Finset.range n) (f := fun i => (1 : ℝ) / k i), image_insert_eq, image_insert_eq,
    image_singleton]
  constructor
  · rintro ⟨hn, hp, hs, hr⟩
    obtain ⟨hb, h4⟩ := lengthBound hp hs hr
    have h0 := hp 0 (Finset.mem_range.mpr hn)
    interval_cases n
    · left
      norm_num [Finset.sum_range_succ] at hs
      exact ⟨rfl, hs⟩
    · have h1 := hp 1 (by decide)
      norm_num [Finset.sum_range_succ] at hs
      simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add] at hr
      have e : k 0 + k 1 = k 0 * k 1 := by
        have h : (k 0 : ℝ) + k 1 = (k 0 : ℝ) * k 1 := by
          field_simp at hr
          linarith
        exact_mod_cast h
      have hlt : k 0 ≤ 5 := by omega
      interval_cases k 0 <;> norm_num at hs e <;> omega
    · right; left
      refine ⟨rfl, ?_⟩
      have h1 := hp 1 (by decide)
      have h2 := hp 2 (by decide)
      norm_num [Finset.sum_range_succ] at hs
      simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add] at hr
      have e : k 0 * k 1 + k 0 * k 2 + k 1 * k 2 = k 0 * k 1 * k 2 := by
        have h : (k 0 : ℝ) * k 1 + k 0 * k 2 + k 1 * k 2 = (k 0 : ℝ) * k 1 * k 2 := by
          field_simp at hr
          linarith
        exact_mod_cast h
      have a := possibleEntry h0 h1 h2 hs e
      have b := possibleEntry h1 h0 h2 (by linarith) (by linarith)
      have c := possibleEntry h2 h0 h1 (by linarith) (by linarith)
      ext x
      simp only [mem_insert_iff, mem_singleton_iff]
      omega
    · exact Or.inr (Or.inr ⟨rfl, fun i => h4 rfl i (Finset.mem_range.mpr i.isLt)⟩)
  · rintro (⟨rfl, h⟩ | ⟨rfl, h⟩ | ⟨rfl, h⟩)
    · norm_num [Finset.sum_range_succ, Finset.range_add_one, h]
    · have him : (Finset.range 3).image k = {2, 3, 6} := by
        apply Finset.coe_injective
        rw [Finset.coe_image, show Finset.range 3 = {0, 1, 2} by decide]
        simpa only [Finset.coe_insert, Finset.coe_singleton, image_insert_eq, image_singleton]
          using h
      have hi : InjOn k (Finset.range 3) := Finset.card_image_iff.mp (by rw [him]; decide)
      refine ⟨by decide, ?_, ?_, ?_⟩
      · intro i hmem
        have hi' := Finset.mem_image_of_mem k hmem
        rw [him] at hi'
        simp only [Finset.mem_insert, Finset.mem_singleton] at hi'
        omega
      · have e := Finset.sum_image (f := fun x : ℤ => x) hi
        rw [him] at e
        norm_num at e ⊢
        exact e.symm
      · have e := Finset.sum_image (f := fun x : ℤ => (1 : ℝ) / x) hi
        rw [him] at e
        norm_num at e ⊢
        exact e.symm
    · have a : k 0 = 4 := h 0
      have b : k 1 = 4 := h 1
      have c : k 2 = 4 := h 2
      have d : k 3 = 4 := h 3
      norm_num [Finset.sum_range_succ, Finset.range_add_one, a, b, c, d]
