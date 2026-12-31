import Mathlib

open Function Filter Topology

theorem putnam_1982_a4 (hdiffeq : (ℝ → ℝ) → (ℝ → ℝ) → Prop)
    (hdiffeq_def : ∀ y z,
      hdiffeq y z ↔
        y 0 = 1 ∧ z 0 = 0 ∧
        ContDiff ℝ 1 y ∧ ContDiff ℝ 1 z ∧
        (∀ x : ℝ, deriv y x = -1 * (z x)^3 ∧ deriv z x = (y x)^3))
    (f g : ℝ → ℝ)
    (hfgsat : hdiffeq f g)
    (hfgonly : ¬(∃ f' g' : ℝ → ℝ, (f ≠ f' ∨ g ≠ g') ∧ hdiffeq f' g')) :
    ∃ L : ℝ, L > 0 ∧ Function.Periodic f L ∧ Function.Periodic g L := by
  obtain ⟨f0,g0,cf,cg,h⟩ := (hdiffeq_def f g).mp hfgsat
  have df := cf.differentiable one_ne_zero
  have dg := cg.differentiable one_ne_zero
  have energy (x : ℝ) : f x ^ 4 + g x ^ 4 = 1 := by
    have de (u : ℝ) : HasDerivAt (fun y => f y ^ 4 + g y ^ 4) 0 u := by
      have he := ((df u).hasDerivAt.pow 4).add ((dg u).hasDerivAt.pow 4)
      rw [(h u).1,(h u).2] at he
      convert he using 1
      norm_num
      ring
    have eq := is_const_of_deriv_eq_zero (fun u => (de u).differentiableAt)
      (fun u => (de u).deriv) x 0
    simpa [f0,g0] using eq
  -- If f stayed positive, g would grow and f would eventually be negative.
  have root : ∃ t : ℝ, 0 < t ∧ f t = 0 := by
    by_contra! hn
    have fp (u : ℝ) (hu : 0 ≤ u) : 0 < f u := by
      by_contra! hu'
      obtain ⟨t,ht,he⟩ := intermediate_value_Icc' hu cf.continuous.continuousOn
        (show (0:ℝ) ∈ Set.Icc (f u) (f 0) from ⟨hu',by rw [f0]; norm_num⟩)
      exact hn t (lt_of_le_of_ne ht.1 (by rintro rfl; linarith)) he
    have mono : StrictMonoOn g (Set.Ici 0) := by
      refine strictMonoOn_of_deriv_pos (convex_Ici _) cg.continuous.continuousOn ?_
      intro x hx
      rw [(h x).2]
      exact pow_pos (fp x (interior_subset hx)) _
    have gp : 0 < g 1 := by
      rw [← g0]
      exact mono Set.self_mem_Ici (Set.mem_Ici.mpr zero_le_one) zero_lt_one
    have neg (u : ℝ) (hu : u ∈ interior (Set.Ici (1 : ℝ))) : deriv f u ≤ -(g 1)^3 := by
      have ho : 1 ≤ u := interior_subset hu
      have hu' := mono.monotoneOn (Set.mem_Ici.mpr zero_le_one)
        (Set.mem_Ici.mpr (zero_le_one.trans ho)) ho
      rw [(h u).1,neg_one_mul]
      exact neg_le_neg (pow_le_pow_left₀ gp.le hu' _)
    let x := 1 + f 1 / (g 1)^3
    have hx : 1 ≤ x := le_add_of_nonneg_right
      (div_nonneg (fp 1 zero_le_one).le (by positivity))
    have hbound := (convex_Ici (1:ℝ)).image_sub_le_mul_sub_of_deriv_le
      cf.continuous.continuousOn df.differentiableOn neg 1 Set.self_mem_Ici x hx hx
    have he : -(g 1)^3 * (x-1) = -f 1 := by unfold x; field_simp; ring
    linarith [fp x (zero_le_one.trans hx)]
  obtain ⟨t,ht,hf⟩ := root
  let c := g t
  have hc : c^2 = 1 := by
    have hh : c^4 = 1 := by simpa [hf,c] using energy t
    nlinarith [sq_nonneg (c^2-1),sq_nonneg c]
  have hc3 : c^3 = c := by rw [pow_succ, hc, one_mul]
  -- The quarter-turn of the shifted solution has the original initial data.
  let F (x : ℝ) := c * g (x+t)
  let G (x : ℝ) := -c * f (x+t)
  have sol : hdiffeq F G := by
    rw [hdiffeq_def]
    refine ⟨by simpa [F,c,sq] using hc, by simp [G,hf], ?_, ?_, fun x => ?_⟩
    · unfold F
      exact contDiff_const.mul (cg.comp (contDiff_id.add contDiff_const))
    · unfold G
      exact contDiff_const.mul (cf.comp (contDiff_id.add contDiff_const))
    · have dh := (hasDerivAt_id' x).add_const t
      have dF : HasDerivAt F (c * (deriv g (x+t) * 1)) x :=
        ((dg (x+t)).hasDerivAt.comp x dh).const_mul c
      have dG : HasDerivAt G (-c * (deriv f (x+t) * 1)) x :=
        ((df (x+t)).hasDerivAt.comp x dh).const_mul (-c)
      rw [dF.deriv, dG.deriv, (h (x+t)).1, (h (x+t)).2]
      unfold F G
      rw [mul_pow,mul_pow,neg_pow, hc3]
      constructor <;> ring
  have eF : f = F := by
    by_contra hne
    exact hfgonly ⟨F,G,Or.inl hne,sol⟩
  have eG : g = G := by
    by_contra hne
    exact hfgonly ⟨F,G,Or.inr hne,sol⟩
  have fx (x : ℝ) : f x = c * g (x+t) := congrFun eF x
  have gx (x : ℝ) : g x = -c * f (x+t) := congrFun eG x
  have twice (p : ℝ → ℝ) (hp : ∀ x, p x = -p (x+t+t)) : Periodic p (4*t) := by
    intro x
    rw [show x+4*t = x+t+t+t+t by ring]
    linarith [hp x,hp (x+t+t)]
  refine ⟨4*t, by positivity, twice f ?_, twice g ?_⟩
  · intro x
    rw [fx x, gx (x+t)]
    linear_combination -f (x+t+t) * hc
  · intro x
    rw [gx x, fx (x+t)]
    linear_combination -g (x+t+t) * hc
