import Mathlib

section

open Multiset

private def binaryParts (n : ℕ) : Set (Multiset ℕ) :=
  {M | (∀ a ∈ M, ∃ k : ℕ, a = 2 ^ k) ∧ (∀ a, M.count a ≤ 3) ∧ M.sum = n}

private def inflate (r : ℕ) (M : Multiset ℕ) :=
  replicate r 1 + M.map (fun a => 2 * a)

private lemma inflate_inj (r : ℕ) : Function.Injective (inflate r) := by
  intro M N h
  exact map_injective (f := fun n : ℕ => 2 * n) (by intro a b hab; exact Nat.eq_of_mul_eq_mul_left (by decide : 0 < 2) hab)
    (add_left_cancel h)

private lemma inflate_ones (r : ℕ) (M : Multiset ℕ) : (inflate r M).count 1 = r := by
  have h : 1 ∉ M.map (fun a => 2 * a) := by
    simp only [mem_map]
    rintro ⟨a, _, ha⟩
    omega
  rw [inflate, count_add, count_replicate_self, count_eq_zero_of_notMem h, add_zero]

private lemma inflate_sum (r : ℕ) (M : Multiset ℕ) :
    (inflate r M).sum = r + 2 * M.sum := by
  rw [inflate, sum_add, sum_replicate, sum_map_mul_left (f := fun a : ℕ => a)]
  simp

private lemma inflate_ok {r m n : ℕ} (hr : r ≤ 3) (he : r + 2 * m = n) :
    inflate r '' binaryParts m ⊆ binaryParts n := by
  rintro _ ⟨M, ⟨hp, hc, hs⟩, rfl⟩
  refine ⟨?_, ?_, by rw [inflate_sum, hs, he]⟩
  · intro a ha
    rcases mem_add.mp ha with h | h
    · exact ⟨0, by simpa using (mem_replicate.mp h).2⟩
    obtain ⟨x, hx, rfl⟩ := mem_map.mp h
    obtain ⟨k, rfl⟩ := hp x hx
    exact ⟨k + 1, (pow_succ' _ _).symm⟩
  · intro a
    by_cases h : a = 1
    · rw [h, inflate_ones]
      exact hr
    rw [inflate, count_add, count_replicate, if_neg (Ne.symm h), zero_add]
    by_cases hm : a ∈ M.map (fun x => 2 * x)
    · obtain ⟨x, _, rfl⟩ := mem_map.mp hm
      rw [count_map_eq_count' _ _ (by intro a b hab; exact Nat.eq_of_mul_eq_mul_left (by decide : 0 < 2) hab)]
      exact hc x
    rw [count_eq_zero_of_notMem hm]
    omega

-- Peel off the ones, then halve each remaining entry.
private lemma peel {n : ℕ} {M : Multiset ℕ} (h : M ∈ binaryParts n) :
    ∃ r ≤ 3, ∃ N : Multiset ℕ, N ∈ binaryParts N.sum ∧
      r + 2 * N.sum = n ∧ M = inflate r N := by
  obtain ⟨hp, hc, hs⟩ := h
  let L := M.filter (fun x => ¬x = 1)
  let N := L.map (fun x => x / 2)
  have even (x : ℕ) (hx : x ∈ L) : ∃ k : ℕ, x = 2 * 2 ^ k := by
    obtain ⟨hxM, hne⟩ := mem_filter.mp hx
    obtain ⟨k, rfl⟩ := hp x hxM
    cases k with
    | zero => exact (hne (pow_zero _)).elim
    | succ k => exact ⟨k, pow_succ' _ _⟩
  have back : N.map (fun x => 2 * x) = L := by
    unfold N
    rw [map_map]
    calc
      _ = L.map id := by
        refine map_congr rfl fun x hx => ?_
        obtain ⟨k, rfl⟩ := even x hx
        simp
      _ = L := map_id L
  have heq : M = inflate (M.count 1) N := by
    rw [inflate, back, ← filter_eq']
    exact (filter_add_not (· = 1) M).symm
  refine ⟨M.count 1, hc 1, N, ⟨?_, ?_, rfl⟩, ?_, heq⟩
  · intro x hx
    obtain ⟨a, ha, rfl⟩ := mem_map.mp hx
    obtain ⟨k, rfl⟩ := even a ha
    exact ⟨k, by simp⟩
  · intro x
    have hcount := count_map_eq_count' (fun a : ℕ => 2 * a) N
      (by intro a b hab; exact Nat.eq_of_mul_eq_mul_left (by decide : 0 < 2) hab) x
    rw [back] at hcount
    rw [← hcount]
    exact (count_le_of_le _ (filter_le _ M)).trans (hc _)
  · rw [← inflate_sum, ← heq, hs]

private lemma binary_count (n : ℕ) : (binaryParts n).ncard = n / 2 + 1 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hn : n < 2
    · have hset : binaryParts n = {inflate n 0} := by
        ext M
        constructor
        · intro hM
          obtain ⟨r, _, N, hN, he, rfl⟩ := peel hM
          have hsum : N.sum = 0 := by omega
          have h0 : N = 0 := by
            refine eq_zero_of_forall_notMem fun x hx => ?_
            obtain ⟨k, rfl⟩ := hN.1 x hx
            exact (pow_ne_zero k (by decide : (2 : ℕ) ≠ 0))
              (Multiset.sum_eq_zero_iff.mp hsum _ hx)
          have hr : r = n := by omega
          exact Set.mem_singleton_iff.mpr (by rw [h0, hr])
        · rintro (rfl : M = inflate n 0)
          exact inflate_ok (r := n) (m := 0) (by omega) (by omega)
            ⟨0, by simp [binaryParts], rfl⟩
      rw [hset, Set.ncard_singleton]
      omega
    let j := n / 2
    let r := n % 2
    have hj : j = n / 2 := rfl
    have hr : r = n % 2 := rfl
    have split : binaryParts n =
        inflate r '' binaryParts j ∪ inflate (r + 2) '' binaryParts (j - 1) := by
      apply Set.Subset.antisymm
      · intro M hM
        obtain ⟨a, ha, N, hN, he, rfl⟩ := peel hM
        rcases (show a = r ∨ a = r + 2 by omega) with h | h
        · left
          exact ⟨N, (show N.sum = j by omega) ▸ hN, by rw [h]⟩
        · right
          exact ⟨N, (show N.sum = j - 1 by omega) ▸ hN, by rw [h]⟩
      · exact Set.union_subset (inflate_ok (by omega) (by omega))
          (inflate_ok (by omega) (by omega))
    have disj : Disjoint (inflate r '' binaryParts j)
        (inflate (r + 2) '' binaryParts (j - 1)) := by
      apply Set.disjoint_left.mpr
      rintro _ ⟨M, _, rfl⟩ ⟨N, _, he⟩
      have := congrArg (Multiset.count 1) he
      rw [inflate_ones, inflate_ones] at this
      omega
    have hl := ih j (by omega)
    have hu := ih (j - 1) (by omega)
    have fl := Set.finite_of_ncard_pos (show 0 < (binaryParts j).ncard by omega)
    have fu := Set.finite_of_ncard_pos (show 0 < (binaryParts (j - 1)).ncard by omega)
    rw [split, Set.ncard_union_eq disj (fl.image _) (fu.image _),
      Set.ncard_image_of_injective _ (inflate_inj _),
      Set.ncard_image_of_injective _ (inflate_inj _), hl, hu]
    omega

end

open Nat Filter Topology Real
abbrev putnam_1983_b2_solution : Prop := True

theorem putnam_1983_b2 (f : ℕ+ → ℕ)
    (hf : f = fun (n : ℕ+) ↦
      Set.ncard {M : Multiset ℕ |
        (∀ m ∈ M, ∃ k : ℕ, m = (2 ^ k : ℤ)) ∧
        (∀ m ∈ M, M.count m ≤ 3) ∧
        (M.sum : ℤ) = n}) :
    putnam_1983_b2_solution ↔
      (∃ p : Polynomial ℝ, ∀ n : ℕ+, ⌊p.eval (n : ℝ)⌋ = f n) := by
  refine iff_of_true trivial ⟨Polynomial.X * Polynomial.C (2 : ℝ)⁻¹ + 1, ?_⟩
  intro n
  have hset : {M : Multiset ℕ |
      (∀ m ∈ M, ∃ k : ℕ, m = (2 ^ k : ℤ)) ∧ (∀ m ∈ M, M.count m ≤ 3) ∧
      (M.sum : ℤ) = n} = binaryParts n := by
    ext M
    simp only [Set.mem_setOf_eq, binaryParts]
    have eq : ∀ m : ℕ, (∃ k : ℕ, (m : ℤ) = 2 ^ k) ↔ ∃ k : ℕ, m = 2 ^ k := by
      intro m
      exact exists_congr fun k => by exact_mod_cast Iff.rfl
    simp only [eq]
    constructor
    · rintro ⟨h, c, s⟩
      refine ⟨h, fun a => ?_, by exact_mod_cast s⟩
      by_cases ha : a ∈ M
      · exact c a ha
      · simp [Multiset.count_eq_zero_of_notMem ha]
    · rintro ⟨h, c, s⟩
      exact ⟨h, fun a _ => c a, by exact_mod_cast s⟩
  rw [hf]
  dsimp only
  rw [hset, binary_count, Polynomial.eval_add, Polynomial.eval_one, Polynomial.eval_mul,
    Polynomial.eval_X, Polynomial.eval_C, ← div_eq_mul_inv, Int.floor_add_one]
  rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Int.floor_div_natCast,
    Int.floor_natCast]
  omega
