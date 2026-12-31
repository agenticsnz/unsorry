import Mathlib

section

open Polynomial Filter Topology

private noncomputable def d92 : ℝ[X] := X^3-X

private lemma deg92 : d92.natDegree = 3 := by
  rw [d92,natDegree_sub_eq_left_of_natDegree_lt] <;> simp

private lemma dn92 : d92 ≠ 0 := by
  intro h
  have := deg92
  simp [h] at this

private lemma sep92 : IsCoprime (derivative d92) d92 := by
  let c := C ((2:ℝ)⁻¹)
  have hc : c * 2 = 1 := by
    dsimp [c]
    rw [← map_ofNat C 2, ← map_mul]
    norm_num
  refine ⟨c*(3*X^2-2),-c*(9*X),?_⟩
  rw [d92,map_sub,derivative_X_pow,derivative_X]
  norm_num
  rw [map_ofNat C 3]
  linear_combination (norm := ring) hc

private noncomputable def step92 (n : ℕ) (p : ℝ[X]) : ℝ[X] :=
  derivative p * d92 - C ((n:ℝ)+1) * p * derivative d92

private lemma cop92 {p : ℝ[X]} (h : IsCoprime p d92) (n : ℕ) :
    IsCoprime (step92 n p) d92 := by
  have hu : IsUnit (C ((n:ℝ)+1)) := (isUnit_iff_ne_zero.mpr (by positivity : (n:ℝ)+1 ≠ 0)).map C
  have h' := ((isCoprime_mul_unit_left_left hu _ _).mpr h).mul_left sep92
  obtain ⟨s,t,ht⟩ := h'
  exact ⟨-s,t+s*derivative p,by unfold step92; linear_combination (norm := ring) ht⟩

private lemma growth92 {p : ℝ[X]} {n : ℕ} (hp : p ≠ 0) (hn : p.natDegree ≤ 2+2*n) :
    (step92 n p).natDegree = p.natDegree+2 := by
  let r (u : ℝ) := derivative p * X - C u * p
  have hr (u : ℝ) (i : ℕ) : (r u).coeff i = p.coeff i * ((i:ℝ)-u) := by
    dsimp [r]
    rw [coeff_sub,coeff_C_mul]
    cases i with
    | zero => simp; ring
    | succ k => rw [coeff_mul_X,coeff_derivative]; push_cast; ring
  have hz (u : ℝ) (i : ℕ) (hi : p.natDegree < i) : (r u).coeff i = 0 := by
    rw [hr,coeff_eq_zero_of_natDegree_lt hi,zero_mul]
  have he : step92 n p = r (3*(n+1)) * X^2 - r (n+1) := by
    dsimp [r,step92,d92]
    rw [map_sub,derivative_X_pow,derivative_X]
    norm_num
    ring
  rw [he]
  apply natDegree_eq_of_le_of_coeff_ne_zero
  · rw [natDegree_le_iff_coeff_eq_zero]
    intro i hi
    rw [coeff_sub,coeff_mul_X_pow',if_pos (by omega),hz _ _ (by omega),hz _ _ (by omega),sub_zero]
  · rw [coeff_sub,coeff_mul_X_pow,hz _ (p.natDegree+2) (by omega),sub_zero,hr]
    apply mul_ne_zero (leadingCoeff_ne_zero.mpr hp)
    have h' : (p.natDegree : ℝ) ≤ 2+2*n := by exact_mod_cast hn
    exact sub_ne_zero.mpr (by linarith)

private lemma avoid92 (z : ℝ) : ∀ᶠ x in 𝓝[≠] z, d92.eval x ≠ 0 := by
  have he (c : ℝ) : ∀ᶠ x in 𝓝[≠] z, x ≠ c := by
    by_cases h : z = c
    · subst c
      exact self_mem_nhdsWithin
    exact eventually_ne_nhdsWithin h
  filter_upwards [he 0,he 1,he (-1)] with x h₀ h₁ h₂
  rw [d92,eval_sub,eval_pow,eval_X, show x^3-x = x*(x-1)*(x-(-1)) by ring]
  exact mul_ne_zero (mul_ne_zero h₀ (sub_ne_zero.mpr h₁)) (sub_ne_zero.mpr h₂)

private lemma pole92 {p q : ℝ[X]} {n : ℕ} {u : ℝ → ℝ}
    (hp : IsCoprime p d92)
    (h : ∀ x, d92.eval x ≠ 0 →
      u x = q.eval x + p.eval x / d92.eval x ^ (n+1)) {z : ℝ} (hz : d92.eval z = 0) :
    deriv u z = 0 := by
  apply deriv_zero_of_not_differentiableAt
  intro hc
  have ht : ContinuousAt (fun x => (u x - q.eval x) * d92.eval x ^ (n+1)) z :=
    (hc.continuousAt.sub (q.continuousAt)).mul (d92.continuousAt.pow _)
  have he : (u z - q.eval z) * d92.eval z ^ (n+1) = p.eval z := by
    apply tendsto_nhds_unique (ht.tendsto.mono_left (nhdsWithin_le_nhds (s := {z}ᶜ)))
    refine (p.continuousAt.tendsto.mono_left nhdsWithin_le_nhds).congr' ?_
    filter_upwards [avoid92 z] with x hx
    rw [h x hx,add_sub_cancel_left,div_mul_cancel₀ _ (pow_ne_zero _ hx)]
  rw [hz,zero_pow (by omega),mul_zero] at he
  obtain ⟨s,t,hst⟩ := hp
  have hh := congrArg (eval z) hst
  rw [eval_add,eval_mul,eval_mul,← he,hz,eval_one] at hh
  norm_num at hh

private lemma regular92 {p q : ℝ[X]} {n : ℕ} {u : ℝ → ℝ}
    (h : ∀ x, d92.eval x ≠ 0 →
      u x = q.eval x + p.eval x / d92.eval x ^ (n+1)) {z : ℝ} (hz : d92.eval z ≠ 0) :
    deriv u z = (derivative q).eval z + (step92 n p).eval z / d92.eval z ^ (n+1+1) := by
  have he : u =ᶠ[𝓝 z] fun x => q.eval x + p.eval x / d92.eval x ^ (n+1) := by
    filter_upwards [d92.continuousAt.eventually_ne hz] with x hx using h x hx
  have hd := (q.hasDerivAt z).add
    ((p.hasDerivAt z).div ((d92.hasDerivAt z).pow (n+1)) (pow_ne_zero _ hz))
  rw [he.deriv_eq]
  refine hd.deriv.trans ?_
  simp only [Pi.pow_apply,step92,eval_sub,eval_mul,eval_C,Nat.add_sub_cancel,Nat.cast_add,Nat.cast_one]
  rw [pow_succ _ (n+1),pow_succ _ n]
  field_simp

private lemma nonzero92 {p : ℝ[X]} (h : IsCoprime p d92) : p ≠ 0 := by
  intro hp
  obtain ⟨s,t,he⟩ := h
  have hh := congrArg (eval 0) he
  simp [hp,d92] at hh

private lemma iter92 (n : ℕ) {p q : ℝ[X]} {u : ℝ → ℝ} (hc : IsCoprime p d92)
    (hd : p.natDegree ≤ 2)
    (h : ∀ x, d92.eval x ≠ 0 → u x = q.eval x + p.eval x / d92.eval x) :
    ∃ r : ℝ[X], IsCoprime r d92 ∧ r.natDegree = p.natDegree + 2*n ∧
      (∀ x, d92.eval x ≠ 0 → iteratedDeriv n u x =
        (derivative^[n] q).eval x + r.eval x / d92.eval x ^ (n+1)) ∧
      (0 < n → ∀ x, d92.eval x = 0 → iteratedDeriv n u x = 0) := by
  induction n with
  | zero => exact ⟨p,hc,by simp,by simpa using h,by simp⟩
  | succ n ih =>
    obtain ⟨r,hr,he,hreg,_⟩ := ih
    refine ⟨step92 n r,cop92 hr n,?_,?_,?_⟩
    · rw [growth92 (nonzero92 hr) (by omega)]
      omega
    · intro x hx
      rw [iteratedDeriv_succ, Function.iterate_succ_apply']
      exact regular92 hreg hx
    · intro _ x hx
      rw [iteratedDeriv_succ]
      exact pole92 hr hreg hx

private lemma fraction92 {n : ℕ} (hn : 0 < n) {p q : ℝ[X]} {u : ℝ → ℝ}
    (hc : IsCoprime p d92) (hd : p.natDegree ≤ 2) (hq : q.degree < n)
    (h : ∀ x, d92.eval x ≠ 0 → u x = q.eval x + p.eval x / d92.eval x) :
    ∃ r : ℝ[X], IsCoprime r d92 ∧ r.natDegree = p.natDegree + 2*n ∧
      iteratedDeriv n u = fun x => r.eval x / (d92^(n+1)).eval x := by
  obtain ⟨r,hr,he,hreg,hpole⟩ := iter92 n hc hd h
  refine ⟨r,hr,he,?_⟩
  ext x
  rw [eval_pow]
  by_cases hx : d92.eval x = 0
  · rw [hpole hn x hx,hx,zero_pow (by omega),div_zero]
  rw [hreg x hx,iterate_derivative_eq_zero_of_degree_lt hq,eval_zero,zero_add]

private lemma minimal92 {r f g : ℝ[X]} {n : ℕ} (hc : IsCoprime r d92)
    (h : (fun x => r.eval x / (d92^n).eval x) = fun x => f.eval x / g.eval x) :
    r.natDegree ≤ f.natDegree ∧ f ≠ 0 := by
  have hn := pow_ne_zero n dn92
  have hf : f ≠ 0 ∧ g ≠ 0 := by
    by_contra hh
    push Not at hh
    apply mul_ne_zero (nonzero92 hc) hn
    apply Polynomial.funext
    intro x
    have hx := congrFun h x
    rw [eval_zero,eval_mul]
    by_cases he : (d92^n).eval x = 0
    · simp [he]
    have hz : f.eval x / g.eval x = 0 := by
      by_cases h' : f = 0
      · simp [h']
      simp [hh h']
    rw [hz,div_eq_zero_iff] at hx
    rw [hx.resolve_right he,zero_mul]
  have he : r*g = f*d92^n := by
    apply mul_right_cancel₀ (mul_ne_zero hn hf.2)
    apply Polynomial.funext
    intro x
    simp only [eval_mul]
    by_cases hd : (d92^n).eval x = 0
    · simp [hd]
    by_cases hg : g.eval x = 0
    · simp [hg]
    rw [(div_eq_div_iff hd hg).mp (congrFun h x)]
  have hd : r ∣ f := hc.pow_right.dvd_of_dvd_mul_right ⟨g,he.symm⟩
  exact ⟨natDegree_le_of_dvd hd hf.1,hf.1⟩

end

open Topology Filter Nat Function Polynomial
abbrev putnam_1992_b4_solution : ℕ := 3984

theorem putnam_1992_b4 (IsValid : Polynomial ℝ → Prop)
  (pair : Polynomial ℝ → Polynomial ℝ → Prop)
  (IsValid_def : ∀ p, IsValid p ↔ p ≠ 0 ∧ p.degree < 1992 ∧ IsCoprime p (X ^ 3 - X))
  (hpair : ∀ p f, pair p f ↔ ∃ g : Polynomial ℝ, iteratedDeriv 1992 (fun x ↦ p.eval x / (x ^ 3 - x)) = fun x ↦ f.eval x / g.eval x) :
  IsLeast {k : ℕ | ∃ p f, IsValid p ∧ pair p f ∧ k = f.degree} putnam_1992_b4_solution := by
  let n := 1992
  have hn : 0 < n := by decide
  have hx (x : ℝ) : d92.eval x = x^3-x := by simp [d92]
  constructor
  · obtain ⟨r,hr,he,h⟩ := fraction92 hn (p := 1) (q := 0)
      (u := fun x => (1 : ℝ[X]).eval x / (x^3-x))
      isCoprime_one_left (by simp) (by simp) (by intro x _; simp [hx])
    refine ⟨1,r,(IsValid_def _).mpr ?_,(hpair _ _).mpr ⟨d92^(n+1),h⟩,?_⟩
    · simp [isCoprime_one_left]
    · rw [degree_eq_natDegree (nonzero92 hr),he,natDegree_one]
      norm_num [n,putnam_1992_b4_solution]
  · rintro k ⟨p,f,hp,hf,hk⟩
    obtain ⟨_,hdeg,hcop⟩ := (IsValid_def p).mp hp
    obtain ⟨g,hg⟩ := (hpair p f).mp hf
    have hc : IsCoprime (p % d92) d92 := by
      obtain ⟨s,t,ht⟩ := hcop
      refine ⟨s,t+s*(p/d92),?_⟩
      rw [EuclideanDomain.mod_eq_sub_mul_div]
      change s*p+t*d92 = 1 at ht
      linear_combination (norm := ring) ht
    have hd : (p % d92).natDegree ≤ 2 := by
      have := natDegree_lt_natDegree (nonzero92 hc) (degree_mod_lt p dn92)
      rw [deg92] at this
      omega
    have hq : (p/d92).degree < n := (degree_div_le p d92).trans_lt hdeg
    have hv (x : ℝ) (he : d92.eval x ≠ 0) : p.eval x / (x^3-x) =
        (p/d92).eval x + (p%d92).eval x / d92.eval x := by
      rw [← hx,EuclideanDomain.mod_eq_sub_mul_div,eval_sub,eval_mul]
      field_simp
      ring
    obtain ⟨r,hr,he,h⟩ := fraction92 hn hc hd hq hv
    obtain ⟨hle,hne⟩ := minimal92 hr (h.symm.trans hg)
    rw [degree_eq_natDegree hne] at hk
    have heq : k = f.natDegree := by exact_mod_cast hk
    change 3984 ≤ k
    dsimp [n] at he
    omega
