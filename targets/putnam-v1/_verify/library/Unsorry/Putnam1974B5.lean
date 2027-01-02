import Mathlib

section

open Set Real

private noncomputable def partial74 (n : ℕ) (x : ℝ) :=
  ∑ i ∈ Finset.range (n + 1), x ^ i / (i.factorial : ℝ)

private noncomputable def tail74 (n : ℕ) (x : ℝ) := exp (-x) * partial74 n x

private lemma diff74 (n : ℕ) (x : ℝ) : HasDerivAt (tail74 n)
    (-(exp (-x) * x ^ n) / n.factorial) x := by
  have h (k : ℕ) : HasDerivAt (partial74 k)
      (partial74 k x - x ^ k / k.factorial) x := by
    induction k with
    | zero =>
      rw [show partial74 0 = fun _ => 1 by ext; simp [partial74]]
      simpa using (hasDerivAt_const x (1 : ℝ))
    | succ k ih =>
      have hd := ((hasDerivAt_id' x).pow (k + 1)).div_const ((k + 1).factorial : ℝ)
      have eq : partial74 (k + 1) = fun y => partial74 k y + y ^ (k + 1) / (k + 1).factorial :=
        funext fun y => Finset.sum_range_succ _ _
      rw [eq]
      convert ih.add hd using 1
      rw [Nat.factorial_succ, Nat.add_sub_cancel]
      push_cast
      field_simp
      ring
  convert (hasDerivAt_id' x).neg.exp.mul (h n) using 1
  simp only [Pi.neg_apply]
  ring

private lemma compare74 (n : ℕ) {t : ℝ} (ht : 0 ≤ t) (hn : t < n) :
    exp (-(n - t : ℝ)) * (n - t : ℝ) ^ n ≤ exp (-(n + t : ℝ)) * (n + t : ℝ) ^ n := by
  let f (x : ℝ) := (n : ℝ) * (log (n + x : ℝ) - log (n - x : ℝ)) - 2 * x
  have mono : MonotoneOn f (Icc 0 t) := by
    have hd (x : ℝ) (hx : x ∈ Icc 0 t) :
        HasDerivAt f (n * (1 / (n + x : ℝ) + 1 / (n - x : ℝ)) - 2) x := by
      have ha : 0 < (n : ℝ) + x := by linarith [hx.1]
      have hb : 0 < (n : ℝ) - x := by linarith [hx.2]
      have hid := hasDerivAt_id' x
      convert (((((hid.const_add (n : ℝ)).log ha.ne').sub
        ((hid.const_sub (n : ℝ)).log hb.ne')).const_mul (n : ℝ)).sub
        (hid.const_mul 2)) using 1
      ring
    apply monotoneOn_of_deriv_nonneg (convex_Icc _ _)
      (fun x hx => (hd x hx).continuousAt.continuousWithinAt)
      (fun x hx => (hd x (interior_subset hx)).differentiableAt.differentiableWithinAt)
    intro x hx
    have hx' := interior_subset hx
    rw [(hd x hx').deriv]
    have ha : 0 < (n : ℝ) + x := by linarith [hx'.1]
    have hb : 0 < (n : ℝ) - x := by linarith [hx'.2]
    field_simp
    nlinarith [sq_nonneg x]
  have h := mono (left_mem_Icc.mpr ht) (right_mem_Icc.mpr ht) ht
  simp only [f, add_zero, sub_zero, sub_self, mul_zero] at h
  have ha : 0 < (n : ℝ) + t := by linarith
  have hb : 0 < (n : ℝ) - t := by linarith
  rw [← Real.log_le_log_iff (by positivity) (by positivity), log_mul (by positivity) (by positivity),
    log_mul (by positivity) (by positivity), log_exp, log_exp, log_pow, log_pow]
  linarith

end

open Set Nat Polynomial Filter Topology

theorem putnam_1974_b5 : ∀ n ≥ 0, ∑ i ∈ Finset.Icc (0 : ℕ) n, (n^i : ℝ)/(Nat.factorial i) > (Real.exp n)/2 := by
  intro n _
  let F (x : ℝ) := tail74 n (n - x) + tail74 n (n + x)
  have hd (x : ℝ) : HasDerivAt F
      ((-(Real.exp (-(n - x : ℝ)) * (n - x : ℝ) ^ n) / n.factorial) * (-1) +
      (-(Real.exp (-(n + x : ℝ)) * (n + x : ℝ) ^ n) / n.factorial) * 1) x := by
    have h := hasDerivAt_id' x
    exact ((diff74 n _).comp x (h.const_sub (n : ℝ))).add
      ((diff74 n _).comp x (h.const_add (n : ℝ)))
  have anti : AntitoneOn F (Set.Icc (0 : ℝ) n) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc _ _)
      (fun x _ => (hd x).continuousAt.continuousWithinAt)
      (fun x _ => (hd x).differentiableAt.differentiableWithinAt)
    intro x hx
    rw [interior_Icc] at hx
    rw [(hd x).deriv]
    have h := div_le_div_of_nonneg_right (compare74 n hx.1.le hx.2)
      (by positivity : 0 ≤ (n.factorial : ℝ))
    rw [neg_div, neg_div]
    linarith
  have hn : 0 ≤ (n : ℝ) := by positivity
  have h := anti (Set.left_mem_Icc.mpr hn) (Set.right_mem_Icc.mpr hn) hn
  have pos (x : ℝ) (hx : 0 ≤ x) : 0 < tail74 n x := by
    apply mul_pos (Real.exp_pos _)
    exact Finset.sum_pos' (fun _ _ => by positivity)
      ⟨0, Finset.mem_range.mpr (by omega), by simp⟩
  have h0 : tail74 n 0 = 1 := by
    unfold tail74 partial74
    rw [Finset.sum_eq_single 0]
    · simp
    · intro i _ hi
      simp [zero_pow hi]
    · simp
  simp only [F, sub_self, sub_zero, add_zero, h0] at h
  have hb : 1 < 2 * tail74 n n := by linarith [pos (n + n : ℝ) (by positivity)]
  rw [tail74, Real.exp_neg, ← mul_assoc, mul_comm (2 : ℝ), mul_assoc,
    lt_inv_mul_iff₀ (Real.exp_pos _)] at hb
  rw [← Nat.range_succ_eq_Icc_zero]
  unfold partial74 at hb
  linarith
