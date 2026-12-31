import Mathlib

section

open Finset Equiv.Perm

-- Integrating the expansion of (1-x)^m supplies the reciprocal weight.
private lemma subsetWeights {α : Type*} (s : Finset α) :
    (∑ t ∈ s.powerset, (-1 : ℝ) ^ t.card / (t.card + 1 : ℝ)) = 1 / (s.card + 1 : ℝ) := by
  classical
  have single (m : ℕ) : (∫ x : ℝ in (0)..1, (-x) ^ m) =
      (-1 : ℝ) ^ m / (m + 1 : ℝ) := by
    rw [show (fun x : ℝ => (-x) ^ m) = (fun x : ℝ => (-1 : ℝ) ^ m * x ^ m) by
      funext x; rw [← mul_pow, neg_one_mul]]
    rw [intervalIntegral.integral_const_mul, integral_pow]
    simp [div_eq_mul_inv]
  have exp (x : ℝ) : (∑ t ∈ s.powerset, (-x) ^ t.card) = (1 - x) ^ s.card := by
    simpa [sub_eq_add_neg] using (Finset.prod_one_add (f := fun _ => -x) s).symm
  simp_rw [← single]
  rw [← intervalIntegral.integral_finset_sum
    (f := fun t : Finset α => fun x : ℝ => (-x) ^ t.card)
    (fun _ _ => Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp_rw [exp]
  rw [intervalIntegral.integral_comp_sub_left (fun x => x ^ s.card) 1, integral_pow]
  simp

-- The signed count of permutations fixing s pointwise. If two letters
-- remain free, right multiplication by their transposition cancels the sum.
private lemma fixedSignedCount {n : ℕ} (s : Finset (Fin n)) :
    (∑ p : Equiv.Perm (Fin n), if ∀ i ∈ s, p i = i then ((signAux p : ℤ) : ℝ) else 0) =
      if n ≤ s.card + 1 then 1 else 0 := by
  classical
  by_cases hs : n ≤ s.card + 1
  · rw [if_pos hs]
    have hc : sᶜ.card ≤ 1 := by rw [Finset.card_compl, Fintype.card_fin]; omega
    have fixed (p : Equiv.Perm (Fin n)) : (∀ i ∈ s, p i = i) ↔ p = 1 := by
      constructor
      · intro hp
        apply Equiv.ext
        intro i
        by_cases hi : i ∈ s
        · exact hp i hi
        have hpi : p i ∉ s := fun h => hi (p.injective (hp (p i) h) ▸ h)
        exact Finset.card_le_one.mp hc _ (Finset.mem_compl.mpr hpi) _ (Finset.mem_compl.mpr hi)
      · rintro rfl
        exact fun _ _ => rfl
    simp_rw [fixed]
    simp [signAux_one]
  · rw [if_neg hs]
    have hc : 1 < sᶜ.card := by rw [Finset.card_compl, Fintype.card_fin]; omega
    obtain ⟨a, ha, b, hb, hab⟩ := Finset.one_lt_card.mp hc
    let f (p : Equiv.Perm (Fin n)) : ℝ :=
      if ∀ i ∈ s, p i = i then ((signAux p : ℤ) : ℝ) else 0
    have neg (p : Equiv.Perm (Fin n)) : f (p * Equiv.swap a b) = -f p := by
      have test : (∀ i ∈ s, (p * Equiv.swap a b) i = i) ↔ ∀ i ∈ s, p i = i := by
        apply forall_congr'
        intro i
        apply forall_congr'
        intro hi
        rw [Equiv.Perm.mul_apply, Equiv.swap_apply_of_ne_of_ne
          (show i ≠ a from fun e => Finset.mem_compl.mp ha (e ▸ hi))
          (show i ≠ b from fun e => Finset.mem_compl.mp hb (e ▸ hi))]
      unfold f
      rw [if_congr test rfl rfl, signAux_mul, signAux_swap hab]
      split <;> simp
    have h := Equiv.sum_comp (Equiv.mulRight (Equiv.swap a b)) f
    change (∑ p, f (p * Equiv.swap a b)) = ∑ p, f p at h
    simp_rw [neg] at h
    rw [Finset.sum_neg_distrib] at h
    change ∑ p, f p = 0
    linarith

private lemma lastTwoWeights (n : ℕ) (hn : 1 ≤ n) :
    (∑ s : Finset (Fin n), (if n ≤ s.card + 1 then (1 : ℝ) else 0) *
      ((-1 : ℝ) ^ s.card / (s.card + 1 : ℝ))) =
      (-1) ^ (n + 1) * (n / (n + 1 : ℝ)) := by
  rw [← Finset.powerset_univ, Finset.sum_powerset_apply_card
    (fun k => (if n ≤ k + 1 then (1 : ℝ) else 0) * ((-1 : ℝ) ^ k / (k + 1 : ℝ))),
    Finset.card_univ, Fintype.card_fin]
  obtain _ | k := n
  · omega
  rw [Finset.sum_range_succ, Finset.sum_range_succ]
  have zero : (∑ j ∈ Finset.range k, (k + 1).choose j •
      ((if k + 1 ≤ j + 1 then (1 : ℝ) else 0) * ((-1 : ℝ) ^ j / (j + 1 : ℝ)))) = 0 := by
    apply Finset.sum_eq_zero
    intro j hj
    simp [show ¬ k + 1 ≤ j + 1 by have := Finset.mem_range.mp hj; omega]
  rw [zero, zero_add, show (k + 1).choose k = k + 1 by
    simp]
  simp only [if_pos (show k + 1 ≤ k + 1 by omega), if_pos (show k + 1 ≤ k + 1 + 1 by omega),
    one_mul, Nat.choose_self, one_smul, nsmul_eq_mul, Nat.cast_add, Nat.cast_one, pow_succ]
  field_simp
  ring

end

open Nat Set

theorem putnam_2005_b6 (n : ℕ)
(v : Equiv.Perm (Fin n) → ℕ)
(npos : n ≥ 1)
(hv : ∀ p : Equiv.Perm (Fin n), v p = Set.encard {i : Fin n | p i = i})
: (∑ p : Equiv.Perm (Fin n), (Equiv.Perm.signAux p : ℤ) / (v p + 1 : ℝ)) = (-1) ^ (n + 1) * (n / (n + 1 : ℝ)) := by
  classical
  let F (p : Equiv.Perm (Fin n)) := Finset.univ.filter fun i => p i = i
  let w (s : Finset (Fin n)) := (-1 : ℝ) ^ s.card / (s.card + 1 : ℝ)
  have weights (p : Equiv.Perm (Fin n)) :
      (Equiv.Perm.signAux p : ℤ) / (v p + 1 : ℝ) =
        ∑ s : Finset (Fin n), (if ∀ i ∈ s, p i = i then
          ((Equiv.Perm.signAux p : ℤ) : ℝ) else 0) * w s := by
    have hset : {i : Fin n | p i = i} = (F p : Set (Fin n)) := by
      ext i
      simp [F]
    have hp := hv p
    rw [hset, Set.encard_coe_eq_coe_finsetCard] at hp
    have hc : v p = (F p).card := by exact_mod_cast hp
    have hpowers : (F p).powerset =
        Finset.univ.filter (fun s : Finset (Fin n) => ∀ i ∈ s, p i = i) := by
      ext s
      simp [F, Finset.subset_iff]
    have hw : ∑ s ∈ (F p).powerset, w s = 1 / (v p + 1 : ℝ) := by
      rw [hc]
      exact subsetWeights (F p)
    rw [← mul_one_div, ← hw, hpowers, Finset.sum_filter, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro s _
    split <;> simp
  simp_rw [weights]
  rw [Finset.sum_comm]
  simp_rw [← Finset.sum_mul, fixedSignedCount]
  exact lastTwoWeights n npos
