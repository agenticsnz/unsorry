import Mathlib

open Set Function Filter Topology

theorem putnam_1964_a5 (pa : (ℕ → ℝ) → Prop)
    (hpa : ∀ a, pa a ↔ (∀ n : ℕ, a n > 0) ∧ ∃ L : ℝ, Tendsto (fun N ↦ ∑ n ∈ Finset.range N, 1 / a n) atTop (𝓝 L)) :
    ∃ k : ℝ, ∀ a : ℕ → ℝ, pa a →
      ∑' n : ℕ, (n + 1) / (∑ i ∈ Finset.range (n + 1), a i) ≤ k * ∑' n : ℕ, 1 / a n := by
  refine ⟨4, fun a ha => ?_⟩
  rw [hpa] at ha
  obtain ⟨hpos, L, hL⟩ := ha
  have hinv_nn : ∀ n : ℕ, 0 ≤ 1 / a n := fun n => by have := (hpos n).le; positivity
  have hhasSum_inv : HasSum (fun n : ℕ => 1 / a n) L :=
    (hasSum_iff_tendsto_nat_of_nonneg hinv_nn L).mpr hL
  have htsum_inv : ∑' n : ℕ, 1 / a n = L := hhasSum_inv.tsum_eq
  let S : ℕ → ℝ := fun n => ∑ i ∈ Finset.range (n + 1), a i
  have hS_pos : ∀ n : ℕ, 0 < S n := fun n =>
    Finset.sum_pos (fun i _ => hpos i) (Finset.nonempty_range_iff.mpr (Nat.succ_ne_zero n))
  have hlhs_nn : ∀ n : ℕ, 0 ≤ ((n : ℝ) + 1) / S n := fun n => by
    have := (hS_pos n).le; positivity
  have hcs_term : ∀ n : ℕ,
      ((n : ℝ) + 1) / S n ≤
        (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) *
          ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i := by
    intro n
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.range (n + 1))
      (fun i : ℕ => Real.sqrt (a i))
      (fun i : ℕ => ((i : ℝ) + 1) / Real.sqrt (a i))
    have hleft : ∑ i ∈ Finset.range (n + 1),
        Real.sqrt (a i) * (((i : ℝ) + 1) / Real.sqrt (a i)) =
        ((n : ℝ) + 1) * ((n : ℝ) + 2) / 2 := by
      have hsimp : ∑ i ∈ Finset.range (n + 1),
          Real.sqrt (a i) * (((i : ℝ) + 1) / Real.sqrt (a i)) =
          ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        have hs : Real.sqrt (a i) ≠ 0 := (Real.sqrt_pos.mpr (hpos i)).ne'
        field_simp [hs]
      rw [hsimp]
      clear hsimp hcs
      induction n with
      | zero => simp
      | succ n ih =>
        rw [Finset.sum_range_succ, ih]
        push_cast; ring
    have hright1 : ∑ i ∈ Finset.range (n + 1), (Real.sqrt (a i)) ^ 2 = S n := by
      refine Finset.sum_congr rfl fun i _ => Real.sq_sqrt (hpos i).le
    have hright2 : ∑ i ∈ Finset.range (n + 1), (((i : ℝ) + 1) / Real.sqrt (a i)) ^ 2 =
        ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i := by
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [div_pow, Real.sq_sqrt (hpos i).le]
    rw [hleft, hright1, hright2] at hcs
    have hSn : 0 < S n := hS_pos n
    have hden : 0 < ((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2 := by positivity
    have hdiv : (((n : ℝ) + 1) * ((n : ℝ) + 2) / 2) ^ 2 / S n ≤
        ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i :=
      (div_le_iff₀' hSn).mpr hcs
    have hmul := mul_le_mul_of_nonneg_left hdiv
      (show 0 ≤ 4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) by positivity)
    have hrew : (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) *
        ((((n : ℝ) + 1) * ((n : ℝ) + 2) / 2) ^ 2 / S n) = ((n : ℝ) + 1) / S n := by
      have h1 : ((n : ℝ) + 1) ≠ 0 := by positivity
      have h2 : ((n : ℝ) + 2) ≠ 0 := by positivity
      field_simp [h1, h2, hSn.ne']
      ring
    rwa [hrew] at hmul
  have htele_sum : ∀ i N : ℕ, i < N →
      ∑ n ∈ Finset.Ico i N, (1 : ℝ) / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) ≤
        1 / (((i : ℝ) + 1) * ((i : ℝ) + 2)) := by
    intro i N hiN
    have hterm : ∀ n : ℕ,
        (1 : ℝ) / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) ≤
          1 / (((n : ℝ) + 1) * ((n : ℝ) + 2)) - 1 / (((n : ℝ) + 2) * ((n : ℝ) + 3)) := by
      intro n
      have h1 : 0 < ((n : ℝ) + 1) := by positivity
      have h2 : 0 < ((n : ℝ) + 2) := by positivity
      have h3 : 0 < ((n : ℝ) + 3) := by positivity
      have hdiff : 1 / (((n : ℝ) + 1) * ((n : ℝ) + 2)) - 1 / (((n : ℝ) + 2) * ((n : ℝ) + 3)) =
          2 / (((n : ℝ) + 1) * ((n : ℝ) + 2) * ((n : ℝ) + 3)) := by
        field_simp [h1.ne', h2.ne', h3.ne']
        ring
      rw [hdiff, div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith
    have hle : ∑ n ∈ Finset.Ico i N, (1 : ℝ) / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) ≤
        ∑ n ∈ Finset.Ico i N,
          (1 / (((n : ℝ) + 1) * ((n : ℝ) + 2)) - 1 / (((n : ℝ) + 2) * ((n : ℝ) + 3))) :=
      Finset.sum_le_sum fun n _ => hterm n
    have htele : ∑ n ∈ Finset.Ico i N,
        (1 / (((n : ℝ) + 1) * ((n : ℝ) + 2)) - 1 / (((n : ℝ) + 2) * ((n : ℝ) + 3))) =
        1 / (((i : ℝ) + 1) * ((i : ℝ) + 2)) - 1 / (((N : ℝ) + 1) * ((N : ℝ) + 2)) := by
      clear hle
      induction N, hiN using Nat.le_induction with
      | base =>
        simp only [Nat.Ico_succ_singleton, Finset.sum_singleton, Nat.cast_succ]
        ring
      | succ N hN ih =>
        rw [Finset.sum_Ico_succ_top (by omega), ih]
        push_cast; ring
    have hlast_nn : 0 ≤ 1 / (((N : ℝ) + 1) * ((N : ℝ) + 2)) := by positivity
    linarith
  have hpartial : ∀ N : ℕ, ∑ n ∈ Finset.range N, ((n : ℝ) + 1) / S n ≤ 4 * L := by
    intro N
    have h1 : ∑ n ∈ Finset.range N, ((n : ℝ) + 1) / S n ≤
        ∑ n ∈ Finset.range N,
          (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) *
            ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i :=
      Finset.sum_le_sum fun n _ => hcs_term n
    have hswap : ∑ n ∈ Finset.range N,
          (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) *
            ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i =
        ∑ i ∈ Finset.range N,
          (4 * ((i : ℝ) + 1) ^ 2 / a i) *
            ∑ n ∈ Finset.Ico i N, (1 : ℝ) / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) := by
      have hL1 : ∑ n ∈ Finset.range N,
            (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) *
              ∑ i ∈ Finset.range (n + 1), ((i : ℝ) + 1) ^ 2 / a i =
          ∑ n ∈ Finset.range N, ∑ i ∈ Finset.range N,
            if i ≤ n then (4 / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2)) * (((i : ℝ) + 1) ^ 2 / a i)
            else 0 := by
        refine Finset.sum_congr rfl fun n hn => ?_
        rw [Finset.mul_sum, ← Finset.sum_filter]
        refine Finset.sum_congr ?_ (fun _ _ => rfl)
        ext i; simp only [Finset.mem_range, Finset.mem_filter] at hn ⊢; omega
      rw [hL1, Finset.sum_comm]
      refine Finset.sum_congr rfl fun i hi => ?_
      rw [← Finset.sum_filter, Finset.mul_sum]
      have hflt : (Finset.range N).filter (fun n => i ≤ n) = Finset.Ico i N := by
        ext n; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ico]; omega
      rw [hflt]
      refine Finset.sum_congr rfl fun n _ => by ring
    have h2 : ∑ i ∈ Finset.range N,
          (4 * ((i : ℝ) + 1) ^ 2 / a i) *
            ∑ n ∈ Finset.Ico i N, (1 : ℝ) / (((n : ℝ) + 1) * ((n : ℝ) + 2) ^ 2) ≤
        ∑ i ∈ Finset.range N, 4 * (1 / a i) := by
      refine Finset.sum_le_sum fun i hi => ?_
      have hiN : i < N := Finset.mem_range.mp hi
      have hfac_nn : 0 ≤ 4 * ((i : ℝ) + 1) ^ 2 / a i := by have := (hpos i).le; positivity
      have hsub := mul_le_mul_of_nonneg_left (htele_sum i N hiN) hfac_nn
      have hbound : (4 * ((i : ℝ) + 1) ^ 2 / a i) * (1 / (((i : ℝ) + 1) * ((i : ℝ) + 2))) ≤
          4 * (1 / a i) := by
        have h1 : 0 < ((i : ℝ) + 1) := by positivity
        have h2 : 0 < ((i : ℝ) + 2) := by positivity
        have hai : 0 < a i := hpos i
        have hrew : (4 * ((i : ℝ) + 1) ^ 2 / a i) * (1 / (((i : ℝ) + 1) * ((i : ℝ) + 2))) =
            4 * (1 / a i) * (((i : ℝ) + 1) / ((i : ℝ) + 2)) := by
          field_simp [h1.ne', h2.ne', hai.ne']
        rw [hrew]
        have hlt1 : ((i : ℝ) + 1) / ((i : ℝ) + 2) ≤ 1 := by
          rw [div_le_one h2]; linarith
        nlinarith [hinv_nn i]
      linarith
    have h3 : ∑ i ∈ Finset.range N, 4 * (1 / a i) ≤ 4 * L := by
      rw [← Finset.mul_sum]
      have hsum_le_L : ∑ i ∈ Finset.range N, 1 / a i ≤ L := by
        rw [← htsum_inv]
        exact hhasSum_inv.summable.sum_le_tsum (Finset.range N) (fun n _ => hinv_nn n)
      linarith
    linarith
  have hsum_lhs : Summable (fun n : ℕ => ((n : ℝ) + 1) / S n) :=
    summable_of_sum_range_le hlhs_nn hpartial
  rw [htsum_inv]
  exact hsum_lhs.tsum_le_of_sum_range_le hpartial
