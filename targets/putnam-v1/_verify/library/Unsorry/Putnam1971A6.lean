import Mathlib

open Set MvPolynomial

theorem putnam_1971_a6 (c : ℝ)
(hc : ∀ n : ℤ, n > 0 → ∃ m : ℤ, (n : ℝ)^c = m)
: ∃ m : ℤ, m ≥ 0 ∧ c = m := by
  have hc0 : 0 ≤ c := by
    by_contra! he
    obtain ⟨m,hm⟩ := hc 2 (by decide)
    norm_num at hm
    have lo : (0:ℝ) < m := hm ▸ Real.rpow_pos_of_pos (by norm_num : (0:ℝ) < 2) c
    have hi : (m:ℝ) < 1 := by
      rw [← hm, ← Real.rpow_zero 2]
      exact Real.rpow_lt_rpow_of_exponent_lt (by norm_num) he
    have : 0 < m := by exact_mod_cast lo
    have : m < 1 := by exact_mod_cast hi
    omega
  let D (k : ℕ) (r : ℝ) := (fwdDiff (1:ℝ))^[k] (fun x : ℝ => x^r)
  have step (k r x) : D (k+1) r x = D k r (x+1) - D k r x := by
    unfold D
    rw [Function.iterate_succ_apply']
    rfl
  have diff (k : ℕ) (r x : ℝ) (hx : 0 < x) :
      HasDerivAt (D k r) (r * D k (r-1) x) x := by
    induction k generalizing x with
    | zero => exact Real.hasDerivAt_rpow_const (Or.inl hx.ne')
    | succ k ih =>
      have h := (ih (x+1) (by linarith)).comp x ((hasDerivAt_id' x).add_const 1)
      rw [step, mul_sub, show D (k+1) r = ((fun t => D k r (t+1)) - D k r) from funext (step k r)]
      simpa only [Function.comp_def, mul_one] using h.sub (ih x hx)
  -- Repeatedly apply the mean value theorem to the next lower difference.
  have mean (k : ℕ) (r : ℝ) (hr : (k:ℝ)-1 < r) :
      ∃ C : ℝ, 0 < C ∧ ∀ x : ℝ, 0 < x →
        ∃ y : ℝ, x ≤ y ∧ D k r x = C * y^(r-k) := by
    induction k generalizing r with
    | zero =>
      refine ⟨1,one_pos,fun x _ => ⟨x,le_rfl,?_⟩⟩
      simp [D]
    | succ k ih =>
      push_cast at hr
      obtain ⟨C,hC,eq⟩ := ih (r-1) (by linarith)
      have rp : 0 < r := by linarith [Nat.cast_nonneg (α := ℝ) k]
      refine ⟨r*C,mul_pos rp hC,?_⟩
      intro x hx
      obtain ⟨z,hz,h⟩ := exists_hasDerivAt_eq_slope (D k r) (fun y => r * D k (r-1) y)
        (show x < x+1 by linarith)
        (fun y hy => (diff k r y (hx.trans_le hy.1)).continuousAt.continuousWithinAt)
        (fun y hy => diff k r y (hx.trans hy.1))
      obtain ⟨y,hy,g⟩ := eq z (hx.trans hz.1)
      refine ⟨y,hz.1.le.trans hy,?_⟩
      rw [step]
      rw [g,add_sub_cancel_left,div_one] at h
      rw [← h,mul_assoc,Nat.cast_succ,show r-1-k=r-((k:ℝ)+1) by ring]
  have integral (k : ℕ) (n : ℤ) (hn : 0 < n) : ∃ a : ℤ, D k c n = a := by
    induction k generalizing n with
    | zero => exact hc n hn
    | succ k ih =>
      obtain ⟨a,ha⟩ := ih (n+1) (by omega)
      obtain ⟨b,hb⟩ := ih n hn
      push_cast at ha
      exact ⟨a-b, by rw [step, ha,hb, Int.cast_sub]⟩
  refine ⟨⌊c⌋₊, by positivity, ?_⟩
  push_cast
  by_contra ne
  let k := ⌊c⌋₊+1
  have low : (k:ℝ)-1 < c := by
    unfold k
    rw [Nat.cast_add_one, add_sub_cancel_right]
    exact lt_of_le_of_ne (Nat.floor_le hc0) (Ne.symm ne)
  have high : c < (k:ℝ) := by simpa [k] using Nat.lt_floor_add_one c
  obtain ⟨C,hC,form⟩ := mean k c low
  have lim : Filter.Tendsto (fun y : ℝ => C*y^(c-k)) Filter.atTop (nhds 0) := by
    simpa only [neg_sub, mul_zero] using
      (tendsto_rpow_neg_atTop (sub_pos.mpr high)).const_mul C
  obtain ⟨R,hR⟩ := Filter.eventually_atTop.1 (lim.eventually
    (gt_mem_nhds (by norm_num : (0:ℝ)<1)))
  obtain ⟨n,hn⟩ := exists_int_gt (max R 0)
  have np := (le_max_right R 0).trans_lt hn
  obtain ⟨y,hy,he⟩ := form n np
  obtain ⟨a,ha⟩ := integral k n (by exact_mod_cast np)
  have e : C*y^(c-k) = a := he.symm.trans ha
  have p : (0:ℝ) < a := by rw [← e]; exact mul_pos hC (Real.rpow_pos_of_pos (np.trans_le hy) _)
  have q : (a:ℝ) < 1 := by rw [← e]; exact hR y ((le_max_left _ _).trans (hn.le.trans hy))
  have : 0 < a := by exact_mod_cast p
  have : a < 1 := by exact_mod_cast q
  omega
