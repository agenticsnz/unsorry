import Mathlib

open RingHom Set Nat Filter Topology
noncomputable abbrev putnam_1977_b1_solution : ℝ := 2 / 3

private lemma cubicPartialProduct (N : ℤ) (hN : 1 ≤ N) :
    (∏ n ∈ Finset.Icc (2 : ℤ) N, ((n : ℝ) ^ 3 - 1) / (n ^ 3 + 1)) =
      2 / 3 + (2 / 3) / ((N : ℝ) * (N + 1)) := by
  induction N, hN using Int.le_induction with
  | base => norm_num
  | succ k hk ih =>
    have ht : Finset.Icc 2 (k + 1) = insert (k + 1) (Finset.Icc 2 k) := by
      ext i
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hnot : k + 1 ∉ Finset.Icc 2 k := by simp
    have hp : 0 < (k : ℝ) := by exact_mod_cast (show 0 < k by omega)
    rw [ht, Finset.prod_insert hnot, ih, Int.cast_add, Int.cast_one]
    field_simp
    ring

theorem putnam_1977_b1 : Tendsto (fun N ↦ ∏ n ∈ Finset.Icc (2 : ℤ) N, ((n : ℝ) ^ 3 - 1) / (n ^ 3 + 1)) atTop (𝓝 putnam_1977_b1_solution) := by
  have h : Tendsto (fun n : ℤ => (n : ℝ)) atTop atTop := tendsto_intCast_atTop_atTop
  have h' : Tendsto (fun n : ℤ => (n : ℝ) + 1) atTop atTop :=
    tendsto_atTop_mono (fun _ => le_add_of_nonneg_right zero_le_one) h
  have hz := (h.atTop_mul_atTop₀ h').const_div_atTop (2 / 3)
  have ht := tendsto_const_nhds (x := (2 : ℝ) / 3) |>.add hz
  rw [add_zero] at ht
  apply ht.congr'
  filter_upwards [eventually_ge_atTop (1 : ℤ)] with n hn
  exact (cubicPartialProduct n hn).symm
