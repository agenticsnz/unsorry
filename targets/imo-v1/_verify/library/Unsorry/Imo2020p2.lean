import Mathlib

theorem imo2020p2 {a b c d : ℝ} (hd0 : 0 < d) (hdc : d ≤ c) (hcb : c ≤ b) (hba : b ≤ a)
    (h1 : a + b + c + d = 1) : (a + 2 * b + 3 * c + 4 * d) * a ^ a * b ^ b * c ^ c * d ^ d < 1 := by
  have hc : 0 < c := hd0.trans_le hdc
  have hb : 0 < b := hc.trans_le hcb
  have ha : 0 < a := hb.trans_le hba
  have ha1 : a < 1 := by linarith
  have hfac : a + 2 * b + 3 * c + 4 * d ≤ 3 - 2 * a := by linarith
  have hgm := Real.geom_mean_le_arith_mean4_weighted
    ha.le hb.le hc.le hd0.le ha.le hb.le hc.le hd0.le h1
  have hpos : 0 < 3 - 2 * a := by linarith
  -- Use the largest entry as an upper bound for the weighted average
  -- when it is small. Otherwise combine the three remaining squares.
  calc
    _ ≤ (3 - 2 * a) * (a * a + b * b + c * c + d * d) := by
      simpa only [mul_assoc] using mul_le_mul hfac hgm (by positivity) hpos.le
    _ < 1 := by
      rcases lt_or_ge a (1 / 2) with h | h
      · have hs : a * a + b * b + c * c + d * d ≤ a := by
          nlinarith [mul_le_mul_of_nonneg_right hba hb.le,
            mul_le_mul_of_nonneg_right (hcb.trans hba) hc.le,
            mul_le_mul_of_nonneg_right (hdc.trans (hcb.trans hba)) hd0.le,
            congrArg (fun t => a * t) h1]
        apply lt_of_le_of_lt (mul_le_mul_of_nonneg_left hs hpos.le)
        nlinarith [mul_pos (sub_pos.mpr ha1) (show 0 < 1 - 2 * a by linarith)]
      · have hs : a * a + b * b + c * c + d * d < a * a + (1 - a) ^ 2 := by
          rw [show 1 - a = b + c + d by linarith]
          nlinarith [mul_pos hb hc, mul_pos hb hd0, mul_pos hc hd0]
        apply lt_of_lt_of_le (mul_lt_mul_of_pos_left hs hpos)
        nlinarith [mul_nonneg (sq_nonneg (1 - a)) (show 0 ≤ 2 * a - 1 by linarith)]
