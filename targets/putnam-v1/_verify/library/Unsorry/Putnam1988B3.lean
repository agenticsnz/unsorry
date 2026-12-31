import Mathlib

open Set Filter Topology
noncomputable abbrev putnam_1988_b3_solution : ℝ := (1 + Real.sqrt 3) / 2

theorem putnam_1988_b3 (r : ℤ → ℝ)
    (hr : ∀ n ≥ 1,
      (∃ c d : ℤ,
        (c ≥ 0 ∧ d ≥ 0) ∧
        c + d = n ∧ r n = |c - d * Real.sqrt 3|) ∧
        (∀ c d : ℤ, (c ≥ 0 ∧ d ≥ 0 ∧ c + d = n) → |c - d * Real.sqrt 3| ≥ r n))
    : IsLeast {g : ℝ | g > 0 ∧ (∀ n : ℤ, n ≥ 1 → r n ≤ g)} putnam_1988_b3_solution := by
  let s := Real.sqrt 3
  have s2 : s^2 = 3 := Real.sq_sqrt (by norm_num)
  have hs : 1 < s := by nlinarith [show 0 ≤ s from Real.sqrt_nonneg _]
  have ht : s < 2 := by nlinarith
  have hpos : 0 < 1+s := by linarith
  change IsLeast _ ((1+s)/2)
  constructor
  · refine ⟨by linarith, fun n hn => ?_⟩
    -- Round to the nearest multiple of 1 + sqrt 3.
    let d := round ((n : ℝ)/(1+s))
    have nn : (1:ℝ) ≤ n := by exact_mod_cast hn
    have near : |(n : ℝ) - d * (1+s)| ≤ (1+s)/2 := by
      have h := mul_le_mul_of_nonneg_right (abs_sub_round ((n:ℝ)/(1+s))) hpos.le
      rw [← abs_of_pos hpos, ← abs_mul] at h
      rw [abs_of_pos hpos, sub_mul, div_mul_cancel₀ _ hpos.ne'] at h
      exact h.trans_eq (by ring)
    have dd : 0 ≤ d ∧ d ≤ n := by
      obtain ⟨hl,hu⟩ := abs_le.mp near
      constructor
      · by_contra! hd
        have he : (d:ℝ) ≤ -1 := by exact_mod_cast (show d ≤ -1 by omega)
        nlinarith
      · by_contra! hd
        have he : (n:ℝ) < d := by exact_mod_cast hd
        nlinarith
    apply ((hr n hn).2 (n-d) d ⟨by omega,dd.1,by omega⟩).trans
    push_cast
    convert near using 2
    unfold s
    ring
  · rintro b ⟨_,bound⟩
    -- Odd integer pairs approximate a half-step with exponentially small error.
    have pairs (k : ℕ) : ∃ c d : ℤ, c ≥ 1 ∧ d ≥ 1 ∧ c % 2 = 1 ∧ d % 2 = 1 ∧
        (c:ℝ) - d*s = (1-s)*(2-s)^k := by
      induction k with
      | zero => exact ⟨1,1,by norm_num⟩
      | succ k ih =>
        obtain ⟨c,d,hc,hd,hco,hdo,he⟩ := ih
        refine ⟨2*c+3*d,c+2*d,by omega,by omega,by omega,by omega,?_⟩
        rw [pow_succ, ← mul_assoc, ← he]
        push_cast
        linear_combination -d * s2
    by_contra! h
    have lim : Tendsto (fun k : ℕ => |(1-s)*(2-s)^k|) atTop (𝓝 0) := by
      have hp := tendsto_pow_atTop_nhds_zero_of_lt_one (by linarith : 0 ≤ 2-s)
        (by linarith : 2-s < 1)
      simpa using (hp.const_mul (1-s)).abs
    obtain ⟨k,hk⟩ := (lim.eventually (gt_mem_nhds (show 0 < 1+s-2*b by linarith))).exists
    obtain ⟨c,d,hc,hd,hco,hdo,he⟩ := pairs k
    let n := (c+d)/2
    have hn : n ≥ 1 := by unfold n; omega
    obtain ⟨u,v,_,huv,hrn⟩ := (hr n hn).1
    have key : ((d-2*v : ℤ):ℝ) * (1+s) =
        2*((u:ℝ)-v*s) - ((c:ℝ)-d*s) := by
      have sum : 2*((u:ℝ)+v) = c+d := by
        exact_mod_cast (show 2*(u+v)=c+d by unfold n at huv; omega)
      push_cast
      linarith
    have lo : (1:ℝ) ≤ |((d-2*v : ℤ):ℝ)| := by
      exact_mod_cast Int.one_le_abs (by omega : d-2*v ≠ 0)
    have high : |(u:ℝ)-v*s| ≤ b := hrn.symm.le.trans (bound n hn)
    have lower : 1+s ≤ 2*b + |(1-s)*(2-s)^k| := by
      calc
        _ ≤ |((d-2*v : ℤ):ℝ) * (1+s)| := by
          rw [abs_mul,abs_of_pos hpos]
          exact le_mul_of_one_le_left hpos.le lo
        _ ≤ _ := by
          rw [key,he]
          refine (abs_sub _ _).trans ?_
          rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ)<2)]
          linarith
    linarith
