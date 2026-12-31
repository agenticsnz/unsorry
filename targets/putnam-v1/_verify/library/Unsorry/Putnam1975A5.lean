import Mathlib

section

open Set Filter Topology
open scoped NNReal

-- The coefficient need only be bounded on the compact interval in use.
private lemma vanish75 {f y v : ℝ → ℝ} (hc : Continuous f)
    (hd : ∀ x, HasDerivAt y (v x) x) (hd' : ∀ x, HasDerivAt v (f x * y x) x)
    (a : ℝ) (ha : y a = 0) (ha' : v a = 0) (x : ℝ) : y x = 0 := by
  let l := min x a - 1
  let r := max x a + 1
  have hx : x ∈ Ioo l r := ⟨by unfold l; linarith [min_le_left x a],
    by unfold r; linarith [le_max_left x a]⟩
  have hat : a ∈ Ioo l r := ⟨by unfold l; linarith [min_le_right x a],
    by unfold r; linarith [le_max_right x a]⟩
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := l) (b := r)).exists_bound_of_continuousOn hc.continuousOn
  let K : ℝ≥0 := (max 1 M).toNNReal
  have hK : 1 ≤ (K : ℝ) := (le_max_left _ M).trans (Real.le_coe_toNNReal _)
  let F (t : ℝ) (z : ℝ × ℝ) := (z.2, f t * z.1)
  have hv (t : ℝ) (ht : t ∈ Ioo l r) : LipschitzOnWith K (F t) univ := by
    apply LipschitzWith.lipschitzOnWith
    rw [lipschitzWith_iff_dist_le_mul]
    intro z w
    have hft : |f t| ≤ (K : ℝ) := (hM t (Ioo_subset_Icc_self ht)).trans
      ((le_max_right 1 M).trans (Real.le_coe_toNNReal _))
    rw [Prod.dist_eq]
    change max (dist z.2 w.2) (dist (f t * z.1) (f t * w.1)) ≤ _
    apply max_le
    · exact (le_max_right _ _ : dist z.2 w.2 ≤ dist z w).trans
        (le_mul_of_one_le_left (dist_nonneg (x := z) (y := w)) hK)
    · rw [Real.dist_eq, ← mul_sub, abs_mul, ← Real.dist_eq]
      exact mul_le_mul hft (le_max_left _ _) dist_nonneg K.coe_nonneg
  have hu := ODE_solution_unique_of_mem_Ioo (v := F) (s := fun _ => univ)
    (f := fun t => (y t, v t)) (g := fun _ => (0, 0)) hv hat
    (fun t _ => ⟨(hd t).prodMk (hd' t), mem_univ _⟩)
    (fun t _ => ⟨by simpa [F] using hasDerivAt_const t ((0, 0) : ℝ × ℝ), mem_univ _⟩)
    (by simp [ha, ha'])
  exact congrArg Prod.fst (hu hx)

private lemma calc75 (f u v p q c r : ℝ) (hc : 0 < c) (hr : 0 < r) (he : r ^ 2 = u*v)
    (hw : c ^ 4 * (u*q - p*v) ^ 2 = 4) :
    c * (((f*u*v + p*q + (p*q + u*(f*v))) * (2*r) -
      (p*v + u*q) * (2 * ((p*v + u*q) / (2*r)))) / (2*r)^2) + 1 / (c*r)^3 =
      f * (c*r) := by
  field_simp
  ring_nf
  simp only [show r ^ 4 = (u*v) ^ 2 by rw [← he]; ring, he]
  linarith

end

open Polynomial Real Complex

theorem putnam_1975_a5 (I : Interval ℝ)
(f y1 y2 : ℝ → ℝ)
(hfcont : Continuous f)
(hycdiff : ContDiff ℝ 2 y1 ∧ ContDiff ℝ 2 y2)
(hy1sol : ∀ x : ℝ, iteratedDeriv 2 y1 x = (f x) * (y1 x))
(hy2sol : ∀ x : ℝ, iteratedDeriv 2 y2 x = (f x) * (y2 x))
(hylinindep : ∀ c1 c2 : ℝ, (∀ x : ℝ, c1 * y1 x + c2 * y2 x = 0) → (c1 = 0 ∧ c2 = 0))
(hyI : ∀ x ∈ I, y1 x > 0 ∧ y2 x > 0)
: ∃ c : ℝ, c > 0 ∧ (let z : ℝ → ℝ := fun x => c * Real.sqrt ((y1 x) * (y2 x)); ∀ x ∈ I, iteratedDeriv 2 z x + 1/(z x)^3 = (f x) * (z x)) := by
  by_cases hI : ∃ a : ℝ, a ∈ I
  swap
  · exact ⟨1, one_pos, fun x hx => (hI ⟨x, hx⟩).elim⟩
  obtain ⟨a, ha⟩ := hI
  have u (x : ℝ) : HasDerivAt y1 (deriv y1 x) x :=
    (hycdiff.1.differentiable (by norm_num) x).hasDerivAt
  have v (x : ℝ) : HasDerivAt y2 (deriv y2 x) x :=
    (hycdiff.2.differentiable (by norm_num) x).hasDerivAt
  have p (x : ℝ) : HasDerivAt (deriv y1) (f x * y1 x) x := by
    have hh : Differentiable ℝ (deriv y1) := by
      simpa using hycdiff.1.differentiable_iteratedDeriv 1 (by norm_num)
    rw [← hy1sol]
    simpa only [iteratedDeriv_succ, iteratedDeriv_zero] using (hh x).hasDerivAt
  have q (x : ℝ) : HasDerivAt (deriv y2) (f x * y2 x) x := by
    have hh : Differentiable ℝ (deriv y2) := by
      simpa using hycdiff.2.differentiable_iteratedDeriv 1 (by norm_num)
    rw [← hy2sol]
    simpa only [iteratedDeriv_succ, iteratedDeriv_zero] using (hh x).hasDerivAt
  let W (x : ℝ) := y1 x * deriv y2 x - deriv y1 x * y2 x
  have dW (x : ℝ) : HasDerivAt W 0 x := by
    convert ((u x).mul (q x)).sub ((p x).mul (v x)) using 1
    ring
  have constW (x : ℝ) : W x = W a := is_const_of_deriv_eq_zero
    (fun t => (dW t).differentiableAt) (fun t => (dW t).deriv) x a
  have hn : W a ≠ 0 := by
    intro hz
    let Y (x : ℝ) := y1 a * y2 x - y2 a * y1 x
    let V (x : ℝ) := y1 a * deriv y2 x - y2 a * deriv y1 x
    have hY (x : ℝ) : HasDerivAt Y (V x) x :=
      ((v x).const_mul _).sub ((u x).const_mul _)
    have hV (x : ℝ) : HasDerivAt V (f x * Y x) x := by
      convert ((q x).const_mul (y1 a)).sub ((p x).const_mul (y2 a)) using 1
      unfold Y
      ring
    have hzero := vanish75 hfcont hY hV a (by unfold Y; ring)
      (by unfold V; unfold W at hz; linarith)
    have hh := hylinindep (-(y2 a)) (y1 a) (fun x => by
      have := hzero x
      unfold Y at this
      linarith)
    exact (hyI a ha).1.ne' hh.2
  let c := Real.sqrt (2 / |W a|)
  have hc : 0 < c := by unfold c; positivity
  have hw (x : ℝ) : c ^ 4 * W x ^ 2 = 4 := by
    rw [constW, show c ^ 4 = (c ^ 2) ^ 2 by ring, show c ^ 2 = 2 / |W a| by
      exact Real.sq_sqrt (by positivity), div_pow, sq_abs]
    field_simp
    ring
  refine ⟨c, hc, ?_⟩
  let z (x : ℝ) := c * Real.sqrt (y1 x * y2 x)
  let k (x : ℝ) := c * ((deriv y1 x * y2 x + y1 x * deriv y2 x) /
    (2 * Real.sqrt (y1 x * y2 x)))
  dsimp only
  intro x hx
  have hpos := mul_pos (hyI x hx).1 (hyI x hx).2
  have hr := Real.sqrt_pos.mpr hpos
  have he : deriv z =ᶠ[nhds x] k := by
    filter_upwards [(((u x).mul (v x)).continuousAt.eventually
      (lt_mem_nhds hpos))] with t ht
    exact ((((u t).mul (v t)).sqrt (ne_of_gt ht)).const_mul c).deriv
  have dk := ((((p x).mul (v x)).add ((u x).mul (q x))).div
    ((((u x).mul (v x)).sqrt hpos.ne').const_mul 2) (by
      change (2 : ℝ) * Real.sqrt (y1 x * y2 x) ≠ 0
      positivity)).const_mul c
  change iteratedDeriv 2 z x + 1 / z x ^ 3 = f x * z x
  rw [iteratedDeriv_succ, iteratedDeriv_one, (dk.congr_of_eventuallyEq he).deriv]
  exact calc75 _ _ _ _ _ _ _ hc hr (Real.sq_sqrt hpos.le) (hw x)
