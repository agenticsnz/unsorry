import Mathlib

section

open Finset
open scoped Classical

private def light (n : ℕ) : Prop :=
  if h : n = 0 then True else if n % 2 = 0 then light (n / 2) else ¬light (n / 2)
termination_by n
decreasing_by all_goals omega

private noncomputable def shade (i : ℕ) : ℤ := if light i then 1 else -1

private lemma shadeEven (i : ℕ) : shade (2 * i) = shade i := by
  by_cases h : i = 0
  · subst i
    rfl
  · have e : light (2 * i) ↔ light i := by
      rw [light]
      simp [h]
    simp only [shade, e]

private lemma shadeOdd (i : ℕ) : shade (2 * i + 1) = -shade i := by
  have e : light (2 * i + 1) ↔ ¬light i := by
    rw [light]
    simp [show (2 * i + 1) % 2 = 1 by omega, show (2 * i + 1) / 2 = i by omega]
  by_cases h : light i <;> simp [shade, e, h]

private lemma shadePairs (k : ℕ) : ∑ i ∈ range (2 * k), shade i = 0 := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.mul_succ, sum_range_succ, sum_range_succ, shadeOdd, shadeEven, ih]
    ring

private noncomputable def signedEntry (i j : ℕ) : ℤ := if i = j then 0 else shade i

private lemma shadeTotal (n : ℕ) : ∑ i ∈ range (n + 1), signedEntry i (n - i) = 0 := by
  rcases Nat.even_or_odd n with ⟨k, rfl⟩ | ⟨k, rfl⟩
  · rw [← two_mul]
    have e (i : ℕ) (hi : i ∈ range (2 * k + 1)) :
        signedEntry i (2 * k - i) = shade i - if i = k then shade i else 0 := by
      have h := mem_range.mp hi
      have he : i = 2 * k - i ↔ i = k := by omega
      unfold signedEntry
      simp only [he]
      split <;> ring
    rw [sum_congr rfl e, sum_sub_distrib, sum_range_succ, shadePairs, shadeEven,
      sum_ite_eq' _ k, if_pos (mem_range.mpr (by omega))]
    ring
  · have e (i : ℕ) (_ : i ∈ range (2 * k + 1 + 1)) :
        signedEntry i (2 * k + 1 - i) = shade i := by
      unfold signedEntry
      rw [if_neg (by omega)]
    rw [sum_congr rfl e, show 2 * k + 1 + 1 = 2 * (k + 1) by omega, shadePairs]

private noncomputable def pairEntry (S : Set ℕ) (i j : ℕ) : ℕ :=
  if i ∈ S ∧ j ∈ S ∧ i ≠ j then 1 else 0

private lemma finitePairs (S : Set ℕ) (n : ℕ) :
    (∑' i : S, ∑' j : S, if (i ≠ j ∧ i + j = n) then (1 : ℕ) else 0) =
      ∑ i ∈ range (n + 1), pairEntry S i (n - i) := by
  let f (i j : ℕ) : ℕ := if i ≠ j ∧ i + j = n then 1 else 0
  have e (i j : S) : (if (i ≠ j ∧ i + j = n) then (1 : ℕ) else 0) = f i j := by
    simp [f, Subtype.val_inj]
  simp_rw [e]
  have inner (i : ℕ) : (∑' j : S, f i j) = S.indicator (f i) (n - i) := by
    rw [tsum_subtype S (f i)]
    refine tsum_eq_single (n - i) fun j hj => ?_
    have h : i + j ≠ n := by omega
    simp [Set.indicator, f, h]
  simp_rw [inner]
  rw [tsum_subtype S (fun i => S.indicator (f i) (n - i))]
  rw [tsum_eq_sum (s := range (n + 1))]
  · refine sum_congr rfl fun i hi => ?_
    have h : i + (n - i) = n := by have := mem_range.mp hi; omega
    by_cases ha : i ∈ S <;> by_cases hb : n - i ∈ S <;>
      simp [Set.indicator, pairEntry, f, ha, hb, h]
  · intro i hi
    have h : i + (n - i) ≠ n := by rw [mem_range] at hi; omega
    simp [Set.indicator, f, h]

private lemma pairBalance (i j : ℕ) :
    2 * ((pairEntry {k | light k} i j : ℤ) - pairEntry {k | ¬light k} i j) =
      signedEntry i j + signedEntry j i := by
  by_cases h : i = j
  · subst j
    simp [pairEntry, signedEntry]
  · by_cases hi : light i <;> by_cases hj : light j <;>
      norm_num [pairEntry, signedEntry, shade, h, Ne.symm h, hi, hj]

end

open MvPolynomial Set
abbrev putnam_2003_a6_solution : Prop := True

theorem putnam_2003_a6 (r : Set ℕ → ℕ → ℕ)
(hr : ∀ S n, r S n = ∑' s1 : S, ∑' s2 : S, if (s1 ≠ s2 ∧ s1 + s2 = n) then 1 else 0)
: (∃ A B : Set ℕ, A ∪ B = (Set.univ : Set ℕ) ∧ A ∩ B = ∅ ∧ (∀ n : ℕ, r A n = r B n)) ↔ putnam_2003_a6_solution := by
  refine ⟨fun _ => trivial, fun _ => ?_⟩
  refine ⟨{i | light i}, {i | ¬light i}, ?_, ?_, ?_⟩
  · ext i
    simp [em]
  · ext i
    simp
  · intro n
    rw [hr, hr, finitePairs, finitePairs]
    have h := Finset.sum_congr (s₁ := Finset.range (n + 1)) rfl
      (fun i _ => pairBalance i (n - i))
    rw [← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_add_distrib, shadeTotal] at h
    have e : (∑ i ∈ Finset.range (n + 1), signedEntry (n - i) i) = 0 := by
      have ref := Finset.sum_range_reflect (fun i => signedEntry i (n - i)) (n + 1)
      rw [shadeTotal] at ref
      refine Eq.trans (Finset.sum_congr rfl fun i hi => ?_) ref
      have := Finset.mem_range.mp hi
      rw [Nat.add_sub_cancel, Nat.sub_sub_self (by omega : i ≤ n)]
    rw [e, zero_add] at h
    have hv := sub_eq_zero.mp ((mul_eq_zero.mp h).resolve_left (by decide))
    exact_mod_cast hv
