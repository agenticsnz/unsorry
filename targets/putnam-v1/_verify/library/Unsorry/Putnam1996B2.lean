import Mathlib

open Function

theorem putnam_1996_b2 (n : ℕ)
(prododd : ℝ)
(npos : n > 0)
(hprododd : prododd = ∏ i ∈ Finset.range (2 * n), if Odd i then i else 1)
: ((2 * n - 1 : ℝ) / Real.exp 1) ^ ((2 * n - 1 : ℝ) / 2) < prododd ∧ prododd < ((2 * n + 1 : ℝ) / Real.exp 1) ^ ((2 * n + 1 : ℝ) / 2) := by
  let G (x : ℝ) := (x / Real.exp 1) ^ (x / 2)
  have pos (x : ℝ) (hx : 0 < x) : 0 < G x := by unfold G; positivity
  have lg (x : ℝ) (hx : 0 < x) : Real.log (G x) = x / 2 * (Real.log x - 1) := by
    unfold G
    rw [Real.log_rpow (by positivity), Real.log_div hx.ne' (Real.exp_pos _).ne', Real.log_exp]
  have tangent (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (h : x ≠ y) :
      x * (Real.log y - Real.log x) < y - x := by
    rw [← Real.log_div hy.ne' hx.ne']
    have hn : y / x ≠ 1 := fun he => h ((div_eq_one_iff_eq hx.ne').mp he).symm
    calc
      _ < x * (y / x - 1) := mul_lt_mul_of_pos_left
        (Real.log_lt_sub_one_of_pos (by positivity) hn) hx
      _ = y - x := by field_simp
  -- A step of length two lies strictly between the endpoint comparisons.
  have gap (x y : ℝ) (hx : 0 < x) (he : y = x + 2) :
      G x * x < G y ∧ G y < G x * y := by
    subst y
    have hy : 0 < x + 2 := by linarith
    constructor
    · rw [← Real.log_lt_log_iff (mul_pos (pos x hx) hx) (pos _ hy),
        Real.log_mul (pos _ hx).ne' hx.ne', lg _ hx, lg _ hy]
      linarith [tangent _ _ hy hx (by linarith)]
    · rw [← Real.log_lt_log_iff (pos _ hy) (mul_pos (pos x hx) hy),
        Real.log_mul (pos _ hx).ne' hy.ne', lg _ hx, lg _ hy]
      linarith [tangent _ _ hx hy (by linarith)]
  let P (k : ℕ) : ℝ := ↑(∏ i ∈ Finset.range (2 * k), if Odd i then i else (1 : ℕ))
  have step (k : ℕ) : P (k+1) = P k * (2*k+1 : ℝ) := by
    unfold P
    rw [Nat.mul_succ, Finset.prod_range_succ, Finset.prod_range_succ]
    simp [Nat.not_odd_iff_even.mpr (even_two_mul k)]
  rw [hprododd]
  clear hprododd
  change G (2*n-1) < P n ∧ P n < G (2*n+1)
  induction n, npos using Nat.le_induction with
  | base =>
    have hp : P 1 = 1 := by rw [step 0]; simp [P]
    norm_num only [hp, Nat.cast_one, show (2:ℝ)*1-1 = 1 by norm_num,
      show (2:ℝ)*1+1 = 3 by norm_num]
    constructor
    · rw [← Real.log_lt_log_iff (pos 1 (by norm_num)) one_pos, lg _ (by norm_num), Real.log_one]
      norm_num
    · have ht : 1 < Real.log 3 :=
        (Real.lt_log_iff_exp_lt (by norm_num)).mpr (by linarith [Real.exp_one_lt_d9])
      rw [← Real.log_lt_log_iff one_pos (pos 3 (by norm_num)), lg _ (by norm_num), Real.log_one]
      linarith
  | succ k hk ih =>
    have h : 1 ≤ (k : ℝ) := by exact_mod_cast hk
    rw [step]
    push_cast
    have hy : 0 < 2 * (k : ℝ) + 1 := by positivity
    rw [show 2 * ((k : ℝ) + 1) - 1 = 2 * k + 1 by ring]
    exact ⟨(gap (2*k-1) _ (by linarith) (by ring)).2.trans
      (mul_lt_mul_of_pos_right ih.1 hy), (mul_lt_mul_of_pos_right ih.2 hy).trans
        (gap _ _ hy (by ring)).1⟩
