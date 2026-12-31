import Mathlib

open Set Function Filter Topology Polynomial Real

theorem putnam_1982_b5 (T : Set ℝ)
(hT : T = Ioi (Real.exp (Real.exp 1)))
(S : ℝ → ℕ → ℝ)
(hS : ∀ x ∈ T, S x 0 = (Real.exp 1) ∧ ∀ n : ℕ, S x (n + 1) = Real.logb (S x n) x)
(g : ℝ → ℝ)
: ∀ x ∈ T, (∃ L : ℝ, Tendsto (S x) atTop (𝓝 L)) ∧
(∀ x ∈ T, Tendsto (S x) atTop (𝓝 (g x))) → ContinuousOn g T := by
  intro _ _ hyp
  have lim := hyp.2
  have param (x : ℝ) (hx : x ∈ T) : exp 1 ≤ log x := by
    rw [hT] at hx
    exact (le_log_iff_exp_le (lt_trans (exp_pos _) hx)).mpr (le_of_lt hx)
  have bounds (x : ℝ) (hx : x ∈ T) (n : ℕ) :
      exp 1 ≤ S x n ∧ S x n ≤ log x := by
    have hL := param x hx
    have pos : 0 < log x := (exp_pos _).trans_le hL
    induction n with
    | zero => rw [(hS x hx).1]; exact ⟨le_rfl, hL⟩
    | succ n ih =>
      have hs := (exp_pos _).trans_le ih.1
      have hl : 1 ≤ log (S x n) := (le_log_iff_exp_le hs).mpr ih.1
      rw [(hS x hx).2 n]
      change exp 1 ≤ log x / log (S x n) ∧ log x / log (S x n) ≤ log x
      refine ⟨(le_div_iff₀ (by linarith : 0 < log (S x n))).mpr ?_, div_le_self pos.le hl⟩
      have h := log_le_sub_one_of_pos (div_pos pos (exp_pos 1))
      rw [log_div pos.ne' (exp_pos _).ne', log_exp] at h
      have h' : log (S x n) ≤ log x / exp 1 := by
        linarith [log_le_log hs ih.2]
      rw [mul_comm]
      exact (le_div_iff₀ (exp_pos _)).mp h'
  have gp (x : ℝ) (hx : x ∈ T) : exp 1 ≤ g x :=
    ge_of_tendsto' (lim x hx) (fun n => (bounds x hx n).1)
  have fix (x : ℝ) (hx : x ∈ T) : g x * log (g x) = log x := by
    have h := lim x hx
    have p := (exp_pos _).trans_le (gp x hx)
    have hl : 0 < log (g x) :=
      lt_of_lt_of_le zero_lt_one ((le_log_iff_exp_le p).mpr (gp x hx))
    have shifted : Tendsto (fun n => S x (n+1)) atTop (𝓝 (g x)) :=
      h.comp (tendsto_add_atTop_nat 1)
    have other : Tendsto (fun n => S x (n+1)) atTop (𝓝 (log x / log (g x))) := by
      simp_rw [(hS x hx).2]
      exact tendsto_const_nhds.div (h.log p.ne') hl.ne'
    exact (eq_div_iff hl.ne').mp (tendsto_nhds_unique shifted other)
  have compare {x y : ℝ} (hx : x ∈ T) (hy : y ∈ T) (h : g x ≤ g y) :
      g y - g x ≤ log y - log x := by
    have p := (exp_pos _).trans_le (gp x hx)
    have hl : 1 ≤ log (g x) := (le_log_iff_exp_le p).mpr (gp x hx)
    rw [← fix x hx, ← fix y hy]
    nlinarith [mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr hl),
      mul_le_mul_of_nonneg_left (log_le_log p h) (p.le.trans h)]
  intro x hx
  have pos : 0 < x := by rw [hT] at hx; exact lt_trans (exp_pos _) hx
  apply Metric.continuousWithinAt_iff.mpr
  intro ε he
  obtain ⟨δ, hd, hδ⟩ := Metric.continuousAt_iff.mp (continuousAt_log pos.ne') ε he
  refine ⟨δ, hd, ?_⟩
  intro y hy hxy
  refine lt_of_le_of_lt ?_ (hδ hxy)
  rw [Real.dist_eq, Real.dist_eq]
  rcases le_total (g x) (g y) with h | h
  · rw [abs_of_nonneg (sub_nonneg.mpr h)]
    exact (compare hx hy h).trans (le_abs_self _)
  · rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr h), abs_sub_comm]
    exact (compare hy hx h).trans (le_abs_self _)
