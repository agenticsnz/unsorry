import Mathlib

open Polynomial Real Complex Matrix Filter Topology Multiset

private lemma strict_amgm (s : Finset ℕ) (z : ℕ → ℝ) (d : ℝ) (hd : 0 < d)
    (count : (s.card : ℝ) = d) (hz : ∀ i ∈ s, 0 ≤ z i)
    (hne : ∃ j ∈ s, ∃ k ∈ s, z j ≠ z k) :
    d * (∏ i ∈ s, z i) ^ (1 / d) < ∑ i ∈ s, z i := by
  have hw : ∑ _i ∈ s, (1 : ℝ) / d = 1 := by
    rw [Finset.sum_const, nsmul_eq_mul, count]
    field_simp
  have h := (Real.geom_mean_lt_arith_mean_weighted_iff_of_pos s
    (fun _ => 1 / d) z (fun _ _ => by positivity) hw hz).mpr hne
  rw [Real.finset_prod_rpow s z hz, ← Finset.mul_sum] at h
  calc
    _ < d * (1 / d * ∑ i ∈ s, z i) := mul_lt_mul_of_pos_left h hd
    _ = _ := by field_simp

private lemma prod_plus (n : ℕ) :
    (∏ i ∈ Finset.Icc 1 n, (1 + 1 / (i : ℝ))) = (n : ℝ) + 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.prod_Icc_succ_top (by omega), ih]
    push_cast
    field_simp

private lemma prod_minus (n : ℕ) (hn : 1 ≤ n) :
    (∏ i ∈ Finset.Icc 2 n, (1 - 1 / (i : ℝ))) = (n : ℝ)⁻¹ := by
  induction n, hn using Nat.le_induction with
  | base => norm_num
  | succ n hn ih =>
    rw [Finset.prod_Icc_succ_top (by omega), ih]
    have hp : (0 : ℝ) < n := by exact_mod_cast hn
    push_cast
    field_simp
    ring

theorem putnam_1975_b6 (s : ℕ → ℝ)
(hs : s = fun (n : ℕ) => ∑ i ∈ Finset.Icc 1 n, 1/(i : ℝ))
: (∀ n : ℕ, n > 1 → n * (n+1 : ℝ)^(1/(n : ℝ)) < n + s n) ∧ (∀ n : ℕ, n > 2 → ((n : ℝ) - 1)*((n : ℝ)^(-1/(n-1 : ℝ))) < n - s n) := by
  rw [hs]
  constructor
  · intro n hn
    have hn' : 0 < (n : ℝ) := by positivity
    have h := strict_amgm (Finset.Icc 1 n) (fun i => 1 + 1 / (i : ℝ)) n hn'
      (by simp [Nat.card_Icc]) (by intros; positivity)
      ⟨1, Finset.mem_Icc.mpr (by omega), 2, Finset.mem_Icc.mpr (by omega), by norm_num⟩
    rw [prod_plus, Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul] at h
    simpa [Nat.card_Icc] using h
  · intro n hn
    have hn₁ : 1 ≤ n := by omega
    have hn' : 1 < (n : ℝ) := by exact_mod_cast (show 1 < n by omega)
    have hcard : ((Finset.Icc 2 n).card : ℝ) = n - 1 := by
      rw [Nat.card_Icc, show n + 1 - 2 = n - 1 by omega, Nat.cast_sub hn₁, Nat.cast_one]
    have hz : ∀ i ∈ Finset.Icc 2 n, 0 ≤ 1 - 1 / (i : ℝ) := by
      intro i hi
      have hi' : 1 ≤ (i : ℝ) := by exact_mod_cast le_trans (by decide : 1 ≤ 2) (Finset.mem_Icc.mp hi).1
      exact sub_nonneg.mpr (div_le_self (by norm_num) hi')
    have h := strict_amgm (Finset.Icc 2 n) (fun i => 1 - 1 / (i : ℝ)) (n - 1)
      (sub_pos.mpr hn') hcard hz
      ⟨2, Finset.mem_Icc.mpr (by omega), 3, Finset.mem_Icc.mpr (by omega), by norm_num⟩
    rw [prod_minus n hn₁, Real.inv_rpow (by positivity), Finset.sum_sub_distrib,
      Finset.sum_const, nsmul_eq_mul, hcard, mul_one] at h
    dsimp only
    rw [neg_div, Real.rpow_neg (by positivity), ← Finset.insert_Icc_add_one_left_eq_Icc hn₁,
      Finset.sum_insert (by simp)]
    simpa only [Nat.cast_one, div_one, sub_add_eq_sub_sub] using h
