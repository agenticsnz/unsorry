import Mathlib

open Nat Set MeasureTheory Topology Filter
abbrev putnam_1973_a2_solution : Prop := True

theorem putnam_1973_a2 (L : List ℝ)
(hL : L.length = 8 ∧ ∀ i : Fin L.length, L[i] = 1 ∨ L[i] = -1)
(pluses : ℕ)
(hpluses : pluses = {i : Fin L.length | L[i] = 1}.ncard)
(S : ℕ → ℝ)
(hS : S = fun n : ℕ ↦ ∑ i ∈ Finset.Icc 1 n, L[i % 8]/i)
: (pluses = 4 → ∃ l : ℝ, Tendsto S atTop (𝓝 l)) ∧ (putnam_1973_a2_solution ↔ ((∃ l : ℝ, Tendsto S atTop (𝓝 l)) → pluses = 4)) := by
  classical
  have len := hL.1
  let c (i : ℕ) := L[i%8]'(by omega)
  have per (i : ℕ) : c (8+i) = c i := by simp [c]
  have total : ∑ i ∈ Finset.range 8, c i = 2*(pluses:ℝ)-8 := by
    have e : (∑ i : Fin L.length, c i) = ∑ i ∈ Finset.range 8, c i := by
      rw [Fin.sum_univ_eq_sum_range c, len]
    rw [← e]
    have hu : pluses = (Finset.univ.filter fun i : Fin L.length => L[i] = 1).card := by
      rw [hpluses, Set.ncard_eq_toFinset_card']
      congr 1
      ext i
      simp
    have eq (i : Fin L.length) : c i = (if L[i] = 1 then (2:ℝ) else 0) - 1 := by
      have h : c i = L[i] := by
        unfold c
        simp [Nat.mod_eq_of_lt (show i.val < 8 by omega)]
      rw [h]
      rcases hL.2 i with g | g <;> norm_num [g]
    simp_rw [eq]
    rw [Finset.sum_sub_distrib, ← Finset.sum_filter, Finset.sum_const,
      Finset.sum_const, ← hu, Finset.card_univ, Fintype.card_fin, len]
    norm_num
    ring
  let m := (2*(pluses:ℝ)-8)/8
  let z (i : ℕ) := c (i+1)-m
  let Z (n : ℕ) := ∑ i ∈ Finset.range n, z i
  have zero : Z 8 = 0 := by
    have eq := Finset.sum_range_succ' c 8
    rw [Finset.sum_range_succ, total, show c 8 = c 0 from per 0] at eq
    unfold Z z m
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    norm_num
    linarith
  have shift (n : ℕ) : Z (8+n) = Z n := by
    unfold Z
    rw [Finset.sum_range_add, show (∑ i ∈ Finset.range 8, z i) = 0 from zero, zero_add]
    exact Finset.sum_congr rfl fun i _ => by simp only [z, add_assoc, per]
  have bounded (n : ℕ) : ‖Z n‖ ≤ ∑ i ∈ Finset.range 8, ‖Z i‖ := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      by_cases h : n < 8
      · exact Finset.single_le_sum (f := fun i => ‖Z i‖) (fun _ _ => norm_nonneg _)
          (Finset.mem_range.mpr h)
      · rw [show n = 8+(n-8) by omega, shift]
        exact ih _ (by omega)
  let w (i : ℕ) := (1:ℝ)/(i+1)
  have mono : Antitone w := by
    intro i j hij
    unfold w
    exact one_div_le_one_div_of_le (by positivity) (by gcongr)
  have tl : Tendsto w atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  let H (n : ℕ) := ∑ i ∈ Finset.range n, w i
  have hv : Tendsto H atTop atTop := Real.tendsto_sum_range_one_div_nat_succ_atTop
  have dec (n) : (∑ i ∈ Finset.range n, w i • z i) = S n - m*H n := by
    have hs : S n = ∑ i ∈ Finset.range n, c (i+1) / ((i:ℝ)+1) := by
      simp only [hS]
      rw [show Finset.Icc 1 n = Finset.Ico 1 (n+1) by
        ext i; simp only [Finset.mem_Icc, Finset.mem_Ico]; omega,
        Finset.sum_Ico_eq_sum_range, Nat.add_sub_cancel]
      exact Finset.sum_congr rfl fun i _ => by simp [c, add_comm]
    rw [hs]
    unfold H
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by
      rw [smul_eq_mul]
      unfold w z
      ring
  have cs := mono.cauchySeq_series_mul_of_tendsto_zero_of_bounded (z := z) tl bounded
  simp_rw [dec] at cs
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete cs
  constructor
  · intro hp
    have h : m = 0 := by norm_num [m, hp]
    exact ⟨l, by simpa only [h, zero_mul, sub_zero] using hl⟩
  · refine iff_of_true trivial ?_
    rintro ⟨v, hs⟩
    have hm : m = 0 := by
      by_contra hm
      apply not_tendsto_nhds_of_tendsto_atTop hv ((v-l)/m)
      have e (i) : (S i - (S i - m * H i)) / m = H i := by field_simp; ring
      simpa only [e] using (hs.sub hl).div_const m
    have : (pluses:ℝ) = 4 := by unfold m at hm; linarith
    exact_mod_cast this
