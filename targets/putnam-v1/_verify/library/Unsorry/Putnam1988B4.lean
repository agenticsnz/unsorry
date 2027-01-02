import Mathlib

open Set Filter Topology

theorem putnam_1988_b4 (a : ℕ → ℝ)
    (IsPosConv : (ℕ → ℝ) → Prop)
    (IsPosConv_def : ∀ a' : ℕ → ℝ, IsPosConv a' ↔
      (∀ n ≥ 1, a' n > 0) ∧
      (∃ s : ℝ, Tendsto (fun N : ℕ => ∑ n : Set.Icc 1 N, a' n) atTop (𝓝 s))) :
    (IsPosConv a) → IsPosConv (fun n : ℕ => (a n) ^ ((n : ℝ) / (n + 1))) := by
  intro h
  obtain ⟨pos,s,hs⟩ := (IsPosConv_def a).mp h
  let b (n : ℕ) := a n ^ ((n:ℝ)/(n+1))
  have bp (n : ℕ) (hn : n ≥ 1) : 0 < b n := Real.rpow_pos_of_pos (pos n hn) _
  -- The (n+1)-st root either is at most half or controls the change by a factor of two.
  have compare (n : ℕ) (hn : 1 ≤ n) : b n ≤ 2 * a n + (1/2:ℝ)^n := by
    have ha := pos n hn
    let t := a n ^ ((1:ℝ)/(n+1))
    have ht : 0 < t := Real.rpow_pos_of_pos ha _
    have power : b n = t^n := by
      unfold b t
      rw [← Real.rpow_mul_natCast ha.le, show (1:ℝ)/(n+1)*n = n/(n+1) by ring]
    have prod : b n * t = a n := by
      unfold b t
      rw [← Real.rpow_add ha, ← add_div, div_self (by positivity), Real.rpow_one]
    rcases le_total t (1/2) with hle|hge
    · have e := pow_le_pow_left₀ ht.le hle n
      rw [power]
      linarith
    · have e := mul_le_mul_of_nonneg_left hge (bp n hn).le
      linarith [show 0 ≤ (1/2:ℝ)^n by positivity]
  have finiteSum (c : ℕ → ℝ) (N : ℕ) :
      (∑ i : Set.Icc 1 N, c i) = ∑ i ∈ Finset.Icc 1 N, c i :=
    (Finset.sum_subtype (p := fun i => i ∈ Set.Icc 1 N) _ (by simp) c).symm
  simp only [finiteSum] at hs
  obtain ⟨C,hC⟩ := hs.bddAbove_range
  have geom (N : ℕ) : (∑ i ∈ Finset.Icc 1 N, (1/2:ℝ)^i) + (1/2:ℝ)^N = 1 := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [Finset.sum_Icc_succ_top (by omega), pow_succ]
      linarith
  apply (IsPosConv_def b).mpr
  refine ⟨bp,?_⟩
  simp only [finiteSum]
  refine ⟨_, tendsto_atTop_ciSup ?_ ?_⟩
  · apply monotone_nat_of_le_succ
    intro n
    rw [Finset.sum_Icc_succ_top (by omega)]
    exact le_add_of_nonneg_right (bp _ (by omega)).le
  · refine ⟨2*C+1,?_⟩
    rintro _ ⟨N,rfl⟩
    have ac : (∑ i ∈ Finset.Icc 1 N, a i) ≤ C := hC ⟨N,rfl⟩
    have e := Finset.sum_le_sum (s := Finset.Icc 1 N)
      (fun i hi => compare i (Finset.mem_Icc.mp hi).1)
    rw [Finset.sum_add_distrib, ← Finset.mul_sum] at e
    linarith [geom N, show 0 ≤ (1/2:ℝ)^N by positivity]
