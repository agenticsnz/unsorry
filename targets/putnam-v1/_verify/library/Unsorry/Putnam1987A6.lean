import Mathlib

open MvPolynomial Real Nat
abbrev putnam_1987_a6_solution : Set ℝ := {x : ℝ | x > 0 ∧ x < 25}

theorem putnam_1987_a6 (a : ℕ → ℕ)
(ha : a = fun n ↦ {i | (digits 3 n).get i = 0}.ncard)
: ({x : ℝ | x > 0 ∧ Summable (fun n ↦ x ^ (a n) / (n ^ 3))} = putnam_1987_a6_solution) := by
  ext x
  change (0 < x ∧ Summable (fun n : ℕ => x ^ a n / (n:ℝ)^3)) ↔ 0 < x ∧ x < 25
  refine and_congr_right fun hx => ?_
  let zeros (s : List ℕ) := {i | s.get i = 0}.ncard
  have count (s : List ℕ) : zeros s = ∑ i : Fin s.length, if s.get i = 0 then 1 else 0 := by
    simp [zeros, Set.ncard_eq_toFinset_card', Finset.sum_boole]
  have digit (b n : ℕ) (hb : b < 3) (h : b ≠ 0 ∨ n ≠ 0) :
      a (3*n+b) = (if b = 0 then 1 else 0) + a n := by
    have form (j : ℕ) : a j = zeros (digits 3 j) := by rw [ha]
    rw [form, form, add_comm (3*n), digits_add 3 (by decide) b n hb h, count, count]
    change (∑ i : Fin ((digits 3 n).length+1), if (b :: digits 3 n).get i = 0 then 1 else 0) = _
    rw [Fin.sum_univ_succ]
    simp
  let w (n : ℕ) := x ^ a n
  have triple (n : ℕ) (hn : n ≥ 1) : w (3*n) + w (3*n+1) + w (3*n+2) = (x+2)*w n := by
    have h0 := digit 0 n (by decide) (by omega)
    have h1 := digit 1 n (by decide) (by omega)
    have h2 := digit 2 n (by decide) (by omega)
    simp at h0 h1 h2
    unfold w
    rw [h0,h1,h2,pow_add]
    ring
  have expand (u v : ℕ) (hu : 1 ≤ u) (huv : u ≤ v) :
      (∑ n ∈ Finset.Ico (3*u) (3*v), w n) = (x+2)*∑ n ∈ Finset.Ico u v, w n := by
    induction v, huv using Nat.le_induction with
    | base => simp
    | succ v hv ih =>
      rw [show 3*(v+1) = 3*v+2+1 by omega,
        Finset.sum_Ico_succ_top (by omega : 3*u ≤ 3*v+2),
        Finset.sum_Ico_succ_top (by omega : 3*u ≤ 3*v+1),
        Finset.sum_Ico_succ_top (by omega : 3*u ≤ 3*v), ih,
        Finset.sum_Ico_succ_top hv]
      linarith [triple v (by omega)]
  -- A block of numbers of a fixed ternary length has an explicit total weight.
  have weight (k : ℕ) :
      (∑ n ∈ Finset.Ico (3^k) (3^(k+1)), w n) = 2*(x+2)^k := by
    induction k with
    | zero =>
      have z : a 0 = 0 := by
        rw [ha]
        change zeros (digits 3 0) = 0
        rw [digits_zero, count]
        simp
      have h1 := digit 1 0 (by decide) (by decide)
      have h2 := digit 2 0 (by decide) (by decide)
      simp [z] at h1 h2
      rw [show Finset.Ico (3^0) (3^(0+1)) = {1,2} by decide]
      simp [w,h1,h2]
      ring
    | succ k ih =>
      have e := expand (3^k) (3^(k+1)) (one_le_pow₀ (by decide)) (by rw [pow_succ]; omega)
      rw [← pow_succ' 3 k, ← pow_succ' 3 (k+1), ih] at e
      rw [e, pow_succ]
      ring
  let f (n : ℕ) := w n / (n:ℝ)^3
  have nonneg (n : ℕ) : 0 ≤ f n := by unfold f w; positivity
  let B (k : ℕ) := ∑ n ∈ Finset.Ico (3^k) (3^(k+1)), f n
  let r := (x+2)/27
  have cube (k : ℕ) : ((3:ℝ)^k)^3 = 27^k := by
    rw [← pow_mul, mul_comm, pow_mul]
    norm_num
  have upper (k : ℕ) : B k ≤ 2*r^k := by
    unfold B r
    rw [div_pow, ← mul_div_assoc, ← weight, Finset.sum_div]
    refine Finset.sum_le_sum fun n hn => ?_
    have hl : (3:ℝ)^k ≤ n := by exact_mod_cast (Finset.mem_Ico.mp hn).1
    unfold f
    apply div_le_div_of_nonneg_left (by unfold w; positivity) (by positivity)
    rw [← cube]
    gcongr
  have lower (k : ℕ) : 2/27*r^k ≤ B k := by
    have he : 2/27*r^k = (2*(x+2)^k)/27^(k+1) := by
      unfold r
      rw [div_pow, pow_succ]
      ring
    unfold B
    rw [he, ← weight, Finset.sum_div]
    refine Finset.sum_le_sum fun n hn => ?_
    obtain ⟨lo,hi⟩ := Finset.mem_Ico.mp hn
    have hu : (n:ℝ) ≤ 3^(k+1) := by exact_mod_cast hi.le
    have hn' : 0 < n := lt_of_lt_of_le (by positivity) lo
    unfold f
    apply div_le_div_of_nonneg_left (by unfold w; positivity) (by positivity)
    rw [← cube]
    gcongr
  have groupSum (k : ℕ) :
      (∑ n ∈ Finset.range (3^k), f n) = ∑ j ∈ Finset.range k, B j := by
    induction k with
    | zero => simp [f]
    | succ k ih =>
      rw [Finset.sum_range_succ B, ← ih]
      exact (Finset.sum_range_add_sum_Ico f (by rw [pow_succ]; omega : 3^k ≤ 3^(k+1))).symm
  change Summable f ↔ _
  constructor
  · intro hs
    by_contra! h
    have hr : 1 ≤ r := by unfold r; linarith
    obtain ⟨k,hk⟩ := exists_nat_gt (27 * ∑' n, f n)
    have bound := hs.sum_le_tsum (Finset.range (3^k)) (fun i _ => nonneg i)
    rw [groupSum] at bound
    have e : ∑ _j ∈ Finset.range k, (2/27:ℝ) ≤ ∑ j ∈ Finset.range k, B j := by
      refine Finset.sum_le_sum fun j _ => le_trans ?_ (lower j)
      exact le_mul_of_one_le_right (by norm_num) (one_le_pow₀ hr)
    simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul] at e
    linarith
  · intro small
    have hr : 0 ≤ r := by unfold r; positivity
    have hs := summable_geometric_of_lt_one hr (by unfold r; linarith)
    apply summable_of_sum_range_le (c := 2 * ∑' j : ℕ, r^j) nonneg
    intro k
    calc
      _ ≤ ∑ n ∈ Finset.range (3^k), f n :=
        Finset.sum_le_sum_of_subset_of_nonneg
          (Finset.range_mono (Nat.lt_pow_self (by decide : 1 < 3)).le) (fun n _ _ => nonneg n)
      _ = _ := groupSum k
      _ ≤ ∑ j ∈ Finset.range k, 2*r^j := Finset.sum_le_sum fun j _ => upper j
      _ ≤ _ := by
        rw [← Finset.mul_sum]
        exact mul_le_mul_of_nonneg_left
          (hs.sum_le_tsum _ (fun j _ => pow_nonneg hr j)) (by norm_num)
