import Mathlib

section

open scoped Classical

open Filter Topology

private def endpoint (k : ℕ) := k * (k + 1)

private noncomputable def seriesTerm (i : ℕ) :=
  ((2 : ℝ) ^ (round (Real.sqrt (↑(i + 1 : ℕ)))) +
    (2 : ℝ) ^ (-round (Real.sqrt (↑(i + 1 : ℕ))))) / (2 : ℝ) ^ (i + 1 : ℕ)

private lemma roundBlock {k i : ℕ} (h : i ∈ Finset.Ico (endpoint k) (endpoint (k + 1))) :
    round (Real.sqrt (↑(i + 1 : ℕ))) = ((k + 1 : ℕ) : ℤ) := by
  obtain ⟨h1, h2⟩ := Finset.mem_Ico.mp h
  unfold endpoint at h1 h2
  have hl : (k : ℝ) * (k + 1) ≤ i := by exact_mod_cast h1
  have hu : (i : ℝ) + 1 ≤ (k + 1) * (k + 1 + 1) := by exact_mod_cast Nat.succ_le_of_lt h2
  rw [round_eq_iff, Set.mem_Ico]
  push_cast
  have hsq := Real.sq_sqrt (show 0 ≤ (i : ℝ) + 1 by positivity)
  have hi := Real.sqrt_nonneg ((i : ℝ) + 1)
  have hk := Nat.cast_nonneg (α := ℝ) k
  constructor <;> nlinarith

private noncomputable def tailPower (k : ℕ) := 2 / (2 : ℝ) ^ (k ^ 2)

private lemma endpointMono (k : ℕ) : endpoint k ≤ endpoint (k + 1) := by
  unfold endpoint
  nlinarith

private lemma blockSum (k : ℕ) :
    ∑ i ∈ Finset.Ico (endpoint k) (endpoint (k + 1)), seriesTerm i =
      tailPower k - tailPower (k + 2) := by
  let c := (2 : ℝ) ^ (k + 1 : ℕ) + ((2 : ℝ) ^ (k + 1 : ℕ))⁻¹
  let h (i : ℕ) := -(1 / (2 : ℝ) ^ i)
  calc
    _ = c * ∑ i ∈ Finset.Ico (endpoint k) (endpoint (k + 1)), (h (i + 1) - h i) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i hi => ?_
      unfold seriesTerm c h
      rw [roundBlock hi, zpow_neg, zpow_natCast, pow_succ (2 : ℝ) i]
      ring
    _ = _ := by
      rw [Finset.sum_Ico_sub h (endpointMono k)]
      unfold h c tailPower
      rw [show endpoint (k + 1) = k ^ 2 + k * 3 + 2 by unfold endpoint; ring,
        show endpoint k = k ^ 2 + k by unfold endpoint; ring,
        show (k + 2) ^ 2 = k ^ 2 + k * 4 + 4 by ring]
      simp only [pow_add, pow_mul, pow_one]
      field_simp
      ring

private lemma partialBlock (k : ℕ) :
    ∑ i ∈ Finset.range (endpoint k), seriesTerm i = 3 - tailPower k - tailPower (k + 1) := by
  induction k with
  | zero => norm_num [endpoint, tailPower]
  | succ k ih =>
    rw [← Finset.sum_range_add_sum_Ico _ (endpointMono k), ih, blockSum]
    ring

private lemma seriesSum : HasSum seriesTerm 3 := by
  have hpos (i : ℕ) : 0 ≤ seriesTerm i := by unfold seriesTerm; positivity
  rw [hasSum_iff_tendsto_nat_of_nonneg hpos]
  have tend : Tendsto tailPower atTop (𝓝 0) := by
    have hsq : Tendsto (fun n : ℕ => n ^ 2) atTop atTop :=
      tendsto_atTop_mono (fun n => Nat.le_self_pow (by decide) n) tendsto_id
    have ht := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : 0 ≤ (2 : ℝ)⁻¹)
      (by norm_num)).comp hsq
    simpa only [tailPower, Function.comp_def, inv_pow, ← div_eq_mul_inv, mul_zero] using
      ht.const_mul 2
  have he := tend.comp (tendsto_atTop_mono (fun n : ℕ => Nat.le_succ n) tendsto_id)
  have hlim : Tendsto (fun k => ∑ i ∈ Finset.range (endpoint k), seriesTerm i) atTop (𝓝 3) := by
    simp_rw [partialBlock]
    simpa only [Function.comp_def, sub_zero] using
      ((tendsto_const_nhds (x := (3 : ℝ))).sub tend).sub he
  have mono : Monotone (fun n => ∑ i ∈ Finset.range n, seriesTerm i) :=
    fun _ _ h => Finset.sum_le_sum_of_subset_of_nonneg (Finset.range_mono h) (fun _ _ _ => hpos _)
  apply tendsto_order.mpr
  constructor
  · intro a ha
    obtain ⟨k, hk⟩ := ((tendsto_order.mp hlim).1 a ha).exists
    filter_upwards [eventually_ge_atTop (endpoint k)] with n hn
    exact hk.trans_le (mono hn)
  · intro a ha
    filter_upwards [(tendsto_order.mp hlim).2 a ha] with n hn
    exact lt_of_le_of_lt (mono (show n ≤ endpoint n from Nat.le_mul_of_pos_right _ (by omega))) hn

end

open Topology Filter Polynomial Set
abbrev putnam_2001_b3_solution : ℝ := 3

theorem putnam_2001_b3 : ∑' n : Set.Ici 1, ((2 : ℝ) ^ (round (Real.sqrt n)) + (2 : ℝ) ^ (-round (Real.sqrt n))) / 2 ^ (n : ℝ) = putnam_2001_b3_solution := by
  let e : ℕ ≃ Set.Ici (1 : ℕ) :=
    { toFun := fun n => ⟨n + 1, Nat.succ_pos n⟩
      invFun := fun n => n.1 - 1
      left_inv := fun n => Nat.add_sub_cancel n 1
      right_inv := fun n => Subtype.ext (Nat.sub_add_cancel n.2) }
  rw [← e.tsum_eq]
  simp only [e, Equiv.coe_fn_mk, Real.rpow_natCast]
  exact seriesSum.tsum_eq
