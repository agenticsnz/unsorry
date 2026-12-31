import Mathlib

section

open Finset Filter Topology Real

private noncomputable def S76 (n m : ℕ) : ℝ :=
  ∑ k ∈ Icc 1 m, ((n/k:ℕ):ℝ)

private lemma line76 (n m k : ℕ) (hk : 0 < k) :
    (∑ j ∈ Icc 1 m, if k*j ≤ n then (1:ℝ) else 0) = (min m (n/k) : ℕ) := by
  rw [sum_boole]
  have h : {j ∈ Icc 1 m | k*j ≤ n} = Icc 1 (min m (n/k)) := by
    ext j
    simp only [mem_filter, mem_Icc, le_min_iff, Nat.le_div_iff_mul_le hk, mul_comm j k,
      and_assoc]
  rw [h, Nat.card_Icc]
  simp

private lemma swap76 (n m : ℕ) :
    S76 n m = ∑ k ∈ Icc 1 n, ((min m (n/k) : ℕ):ℝ) := by
  unfold S76
  calc
    _ = ∑ i ∈ Icc 1 m, ∑ j ∈ Icc 1 n, if i*j ≤ n then (1:ℝ) else 0 := by
        refine sum_congr rfl (fun i hi => ?_)
        rw [line76 n n i (mem_Icc.mp hi).1, min_eq_right (Nat.div_le_self _ _)]
    _ = _ := by
        rw [sum_comm]
        refine sum_congr rfl (fun k hk => ?_)
        simp_rw [mul_comm _ k]
        exact line76 n m k (mem_Icc.mp hk).1

private lemma expand76 (n m : ℕ) (hm : m ≤ n) (f : ℕ → ℝ) :
    ∑ i ∈ Icc 1 m, f i = ∑ i ∈ Icc 1 n, if i ≤ m then f i else 0 := by
  rw [← sum_filter, show {i ∈ Icc 1 n | i ≤ m} = Icc 1 m by
    ext i
    simp only [mem_filter, mem_Icc]
    omega]

-- Count the lattice points on either side of the diagonal and remove the overlap.
private lemma hyper76 (n : ℕ) :
    S76 n n = 2 * S76 n n.sqrt - (n.sqrt:ℝ)^2 := by
  have hm := Nat.sqrt_le_self n
  have hc : (n.sqrt:ℝ)^2 = ∑ _i ∈ Icc 1 n.sqrt, (n.sqrt:ℝ) := by
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp [sq]
  rw [two_mul]
  conv_rhs => lhs; rhs; rw [swap76]
  rw [hc, S76, S76, expand76 n n.sqrt hm, expand76 n n.sqrt hm, ← sum_add_distrib,
    ← sum_sub_distrib]
  apply sum_congr rfl
  intro i hi
  have hip : 0 < i := (mem_Icc.mp hi).1
  by_cases h : i ≤ n.sqrt
  · have he : n.sqrt ≤ n/i := (Nat.le_div_iff_mul_le hip).mpr
      ((Nat.mul_le_mul_left _ h).trans (Nat.sqrt_le n))
    rw [if_pos h, if_pos h, min_eq_left he]
    ring
  · have he : n/i ≤ n.sqrt := by
      by_contra hh
      have hle := (Nat.le_div_iff_mul_le hip).mp (Nat.lt_of_not_ge hh)
      exact (Nat.lt_succ_sqrt n).not_ge ((Nat.mul_le_mul_left _ (Nat.lt_of_not_ge h)).trans hle)
    rw [if_neg h, if_neg h, min_eq_right he]
    ring

private lemma err76 (n m : ℕ) :
    0 ≤ (n:ℝ) * harmonic m - S76 n m ∧
      (n:ℝ) * harmonic m - S76 n m ≤ m := by
  simp only [S76, harmonic_eq_sum_Icc, Rat.cast_sum, Rat.cast_inv, Rat.cast_natCast,
    Finset.mul_sum, ← div_eq_mul_inv, ← sum_sub_distrib]
  constructor
  · apply sum_nonneg
    intro i _
    rw [← Nat.floor_div_eq_div (K := ℝ)]
    exact sub_nonneg.mpr (Nat.floor_le (by positivity))
  · calc
      _ ≤ ∑ _i ∈ Icc 1 m, (1:ℝ) := by
        apply sum_le_sum
        intro i _
        rw [← Nat.floor_div_eq_div (K := ℝ)]
        linarith [Nat.lt_floor_add_one ((n:ℝ)/i)]
      _ = _ := by simp

private lemma main76 :
    Tendsto (fun n : ℕ => S76 n n / n - log n) atTop (𝓝 (2 * eulerMascheroniConstant - 1)) := by
  have ht : Tendsto (fun n : ℕ => sqrt n) atTop atTop :=
    tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop
  have hs : Tendsto (fun n : ℕ => n.sqrt) atTop atTop := by
    simpa only [Function.comp_def, nat_floor_real_sqrt_eq_nat_sqrt] using
      tendsto_nat_floor_atTop.comp ht
  have hm : Tendsto (fun n : ℕ => (n.sqrt:ℝ) / sqrt n) atTop (𝓝 1) := by
    simpa only [Function.comp_def, nat_floor_real_sqrt_eq_nat_sqrt] using
      tendsto_nat_floor_div_atTop.comp ht
  have hr : Tendsto (fun n : ℕ => (n.sqrt:ℝ) / n) atTop (𝓝 0) := by
    have hh := hm.mul ht.inv_tendsto_atTop
    rw [mul_zero] at hh
    refine hh.congr' (Eventually.of_forall (fun n => ?_))
    rw [Pi.inv_apply, ← div_eq_mul_inv, div_div, ← sq, sq_sqrt (by positivity)]
  let E (n : ℕ) := ((n:ℝ) * harmonic n.sqrt - S76 n n.sqrt) / n
  have he : Tendsto E atTop (𝓝 0) := squeeze_zero
    (fun n => div_nonneg (err76 _ _).1 (by positivity))
    (fun n => div_le_div_of_nonneg_right (err76 _ _).2 (by positivity)) hr
  have he' := (((tendsto_harmonic_sub_log.comp hs).add
    (hm.log one_ne_zero)).sub he).const_mul 2
  have h := he'.sub (hm.pow 2)
  rw [log_one, add_zero, sub_zero, one_pow] at h
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
  have hn' : 0 < (n:ℝ) := by positivity
  have hq : 0 < (n.sqrt:ℝ) := by exact_mod_cast Nat.sqrt_pos.mpr hn
  simp only [Function.comp_apply, E]
  rw [hyper76, log_div hq.ne' (by positivity), log_sqrt hn'.le, div_pow,
    sq_sqrt hn'.le]
  field_simp
  ring

private lemma trunc76 (n : ℕ) : S76 (2*n) n = S76 (2*n) (2*n) - n := by
  have h : S76 (2*n) (2*n) = S76 (2*n) n + ∑ _i ∈ Icc (n+1) (2*n), (1:ℝ) := by
    unfold S76
    rw [expand76 (2*n) n (by omega)]
    have he : Icc (n+1) (2*n) = {i ∈ Icc 1 (2*n) | ¬i ≤ n} := by
      ext i
      simp only [mem_Icc, mem_filter]
      omega
    rw [he, sum_filter, ← sum_add_distrib]
    refine sum_congr rfl (fun i hi => ?_)
    by_cases hh : i ≤ n
    · simp [hh]
    have h₁ := (mem_Icc.mp hi).2
    have hl : 1 ≤ 2*n/i := (Nat.le_div_iff_mul_le (by omega)).mpr (by omega)
    have hu : 2*n/i < 2 := (Nat.div_lt_iff_lt_mul (by omega)).mpr (by omega)
    simp [hh, show 2*n/i = 1 by omega]
  rw [h]
  simp only [sum_const, nsmul_eq_mul, Nat.card_Icc, show 2*n+1-(n+1) = n by omega]
  ring

end

open Polynomial Filter Topology
abbrev putnam_1976_b1_solution : ℕ × ℕ := (4, 1)

theorem putnam_1976_b1 : Tendsto (fun n : ℕ => ((1 : ℝ)/n)*∑ k ∈ Finset.Icc (1 : ℤ) n, (Int.floor ((2*n)/k) - 2*Int.floor (n/k))) atTop
(𝓝 (Real.log putnam_1976_b1_solution.1 - putnam_1976_b1_solution.2)) := by
  have ht : Tendsto (fun n : ℕ => 2*n) atTop atTop :=
    tendsto_atTop_mono (f := id) (fun n => by dsimp; omega) tendsto_id
  have h := (((main76.comp ht).sub main76).const_mul 2).add_const (2 * Real.log 2 - 1)
  rw [sub_self, mul_zero, zero_add] at h
  rw [← show 2 * Real.log 2 - 1 =
      Real.log putnam_1976_b1_solution.1 - putnam_1976_b1_solution.2 by
        norm_num [putnam_1976_b1_solution]
        have := Real.log_mul (by norm_num : (2:ℝ) ≠ 0) (by norm_num : (2:ℝ) ≠ 0)
        norm_num at this
        linarith]
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
  have hs : (∑ k ∈ Finset.Icc (1 : ℤ) n, (Int.floor ((2*n)/k) - 2*Int.floor (n/k)) : ℝ)
      = S76 (2*n) n - 2 * S76 n n := by
    unfold S76
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    symm
    refine Finset.sum_bij (fun i _ => (i:ℤ)) ?_ ?_ ?_ ?_
    · intro i hi
      simpa [Finset.mem_Icc] using hi
    · exact fun _ _ _ _ he => Int.ofNat_injective he
    · intro k hk
      rw [Finset.mem_Icc] at hk
      exact ⟨k.toNat, Finset.mem_Icc.mpr ⟨by omega, by omega⟩, Int.toNat_of_nonneg (by omega)⟩
    · intro i _
      simp [← Int.natCast_ediv]
      rw [show (2:ℤ) * n = ((2*n:ℕ):ℤ) by simp, ← Int.natCast_ediv, Int.cast_natCast]
  simp only [Function.comp_apply, Int.cast_sum, Int.cast_sub, Int.cast_mul, Int.cast_ofNat,
    hs, trunc76, Nat.cast_mul, Nat.cast_ofNat]
  rw [Real.log_mul (by norm_num) (by positivity)]
  field_simp
  ring
