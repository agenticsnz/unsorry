import Mathlib

section

open Finset

private noncomputable def alternatingSum {ι : Type} (x : ι → ℝ) (s : Finset ι) (k : ℕ) :=
  ∑ t ∈ s.powerset, (-1 : ℝ) ^ (s.card - t.card) * (∑ j ∈ t, x j) ^ k

private lemma differencePower (u v : ℝ) (k : ℕ) :
    (u + v) ^ k - u ^ k = ∑ i ∈ range k, u ^ i * v ^ (k - i) * k.choose i := by
  rw [add_pow, sum_range_succ, Nat.sub_self, pow_zero, Nat.choose_self]
  simp

private lemma alternatingStep {ι : Type} [DecidableEq ι] (x : ι → ℝ)
    {s : Finset ι} {a : ι} (ha : a ∉ s) (k : ℕ) :
    alternatingSum x (insert a s) k =
      ∑ i ∈ range k, alternatingSum x s i * x a ^ (k - i) * k.choose i := by
  unfold alternatingSum
  rw [card_insert_of_notMem ha, sum_powerset_insert ha, ← sum_add_distrib]
  simp only [sum_mul]
  rw [Finset.sum_comm (s := range k)]
  refine sum_congr rfl fun t ht => ?_
  have hts := mem_powerset.mp ht
  have hat : a ∉ t := fun h => ha (hts h)
  rw [card_insert_of_notMem hat, sum_insert hat, Nat.succ_sub_succ_eq_sub,
    Nat.succ_sub (card_le_card hts), pow_succ, add_comm (x a)]
  calc
    _ = (-1 : ℝ) ^ (s.card - t.card) *
        (((∑ j ∈ t, x j) + x a) ^ k - (∑ j ∈ t, x j) ^ k) := by ring
    _ = _ := by
      rw [differencePower, mul_sum]
      exact sum_congr rfl fun _ _ => by ring

private lemma alternatingValue {ι : Type} [DecidableEq ι] (x : ι → ℝ)
    (s : Finset ι) (k : ℕ) (hk : k ≤ s.card) :
    alternatingSum x s k =
      if k = s.card then (Nat.factorial k : ℝ) * ∏ j ∈ s, x j else 0 := by
  induction s using Finset.induction_on generalizing k with
  | empty =>
    have : k = 0 := by simpa using hk
    subst k
    simp [alternatingSum]
  | @insert a s ha ih =>
    rw [card_insert_of_notMem ha] at hk
    rw [alternatingStep x ha, card_insert_of_notMem ha]
    have hz (i : ℕ) (hi : i ∈ range k) (hne : i ≠ s.card) : alternatingSum x s i = 0 := by
      have hlt := mem_range.mp hi
      rw [ih i (by omega), if_neg hne]
    split
    · next he =>
        subst k
        rw [sum_eq_single s.card, ih s.card le_rfl, if_pos rfl, prod_insert ha,
          Nat.choose_succ_self_right, Nat.factorial_succ, Nat.add_sub_cancel_left, pow_one]
        · push_cast
          ring
        · intro i hi hne
          rw [hz i hi hne, zero_mul, zero_mul]
        · simp
    · next he =>
        refine sum_eq_zero fun i hi => ?_
        have hlt := mem_range.mp hi
        rw [hz i hi (by omega), zero_mul, zero_mul]

end

open Nat Topology Filter

theorem putnam_2004_a4 (n : ℕ) (npos : n > 0)
  (x : Fin n → ℝ)
  (avals : ℕ → (ℕ → Fin n → ℝ) → Prop)
  (havals : ∀ N a, avals N a ↔ ∀ (i : Fin N) (j : Fin n), (a i j = -1 ∨ a i j = 0 ∨ a i j = 1)) :
  ∃ (N : ℕ) (c : Fin N → ℚ) (a : ℕ → Fin n → ℝ),
    avals N a ∧
    (∏ i : Fin n, x i) = ∑ i : Fin N, c i * (∑ j : Fin n, a i j * x j) ^ n := by
  classical
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero npos.ne'
  let N := Fintype.card (Finset (Fin m.succ))
  let e : Fin N ≃ Finset (Fin m.succ) := (Fintype.equivFin _).symm
  let c (i : Fin N) : ℚ := (-1 : ℚ) ^ (m.succ - (e i).card) / Nat.factorial m.succ
  let a (i : ℕ) (j : Fin m.succ) : ℝ :=
    if h : i < N then if j ∈ e ⟨i, h⟩ then 1 else 0 else 0
  refine ⟨N, c, a, (havals N a).mpr ?_, ?_⟩
  · intro i j
    by_cases h : j ∈ e i <;> simp [a, i.isLt, h]
  have form (i : Fin N) : ∑ j : Fin m.succ, a i j * x j = ∑ j ∈ e i, x j := by
    simp only [a, dif_pos i.isLt, Fin.eta, ite_mul, one_mul, zero_mul,
      Finset.sum_ite_mem, Finset.univ_inter]
  have h := alternatingValue x Finset.univ m.succ (by simp)
  simp only [alternatingSum, Finset.card_univ, Fintype.card_fin, Finset.powerset_univ,
    if_pos True.intro] at h
  have hp : (Nat.factorial m.succ : ℝ) ≠ 0 := by positivity
  calc
    _ = (∑ t : Finset (Fin m.succ), (-1 : ℝ) ^ (m.succ - t.card) * (∑ j ∈ t, x j) ^ m.succ) / Nat.factorial m.succ := by
      rw [h, mul_div_cancel_left₀ _ hp]
    _ = _ := by
      rw [Finset.sum_div]
      symm
      refine Fintype.sum_equiv e _ _ fun i => ?_
      rw [form]
      unfold c
      push_cast
      ring
