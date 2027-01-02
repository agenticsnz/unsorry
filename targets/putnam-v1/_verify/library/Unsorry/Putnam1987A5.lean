import Mathlib

section

open Set MeasureTheory Filter Topology Real

private lemma path87 {K L D : ℝ → ℝ → ℝ} {b : ℝ}
    (hk : ∀ r, Continuous (K r))
    (hd : Continuous (fun p : ℝ × ℝ => D p.1 p.2))
    (hr : ∀ r t, HasDerivAt (fun x => K x t) (D r t) r)
    (ht : ∀ r t, HasDerivAt (L r) (D r t) t)
    (he : ∀ r, L r b = L r 0) :
    (∫ t in (0:ℝ)..b, K 1 t) = ∫ t in (0:ℝ)..b, K 0 t := by
  let I (r : ℝ) := ∫ t in (0:ℝ)..b, K r t
  have hI (r : ℝ) : HasDerivAt I 0 r := by
    have hc : Continuous (D r) := hd.comp (continuous_const.prodMk continuous_id)
    let s := Icc (r-1) (r+1)
    have hs : s ∈ 𝓝 r := Icc_mem_nhds (by linarith) (by linarith)
    obtain ⟨c,hc'⟩ := (isCompact_Icc (a := r-1) (b := r+1) |>.prod
      (isCompact_uIcc (a := 0) (b := b))).exists_bound_of_continuousOn hd.continuousOn
    have h := intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le
      (F := K) (F' := D) (μ := volume) (bound := fun _ => c) (a := 0) (b := b) hs
      (Eventually.of_forall fun x => (hk x).aestronglyMeasurable)
      ((hk r).intervalIntegrable _ _) hc.aestronglyMeasurable
      (Eventually.of_forall fun t h x hx => hc' (x,t) ⟨hx,uIoc_subset_uIcc h⟩)
      intervalIntegrable_const (Eventually.of_forall fun t _ x _ => hr x t)
    have hv := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := L r) (f' := D r) (fun t _ => ht r t) h.1
    rw [he,sub_self] at hv
    exact hv ▸ h.2
  exact is_const_of_deriv_eq_zero (f := I) (fun x => (hI x).differentiableAt)
    (fun x => (hI x).deriv) 1 0

private abbrev V87 := Fin 3 → ℝ

private noncomputable def pair87 (x y : V87) : ℝ := ∑ i, x i * y i

private lemma pairder87 {u v : ℝ → V87} {u' v' : V87} {x : ℝ}
    (hu : HasDerivAt u u' x) (hv : HasDerivAt v v' x) :
    HasDerivAt (fun t => pair87 (u t) (v t)) (pair87 u' (v x) + pair87 (u x) v') x := by
  unfold pair87
  rw [← Finset.sum_add_distrib]
  exact HasDerivAt.fun_sum fun i _ => (hasDerivAt_pi.mp hu i).mul (hasDerivAt_pi.mp hv i)

private lemma symmetric87 (A : V87 →L[ℝ] V87)
    (h₀ : A (Pi.single 1 1) 2 = A (Pi.single 2 1) 1)
    (h₁ : A (Pi.single 2 1) 0 = A (Pi.single 0 1) 2)
    (h₂ : A (Pi.single 0 1) 1 = A (Pi.single 1 1) 0)
    (v w : V87) : pair87 (A v) w = pair87 (A w) v := by
  have lin (x : V87) :
      A x = x 0 • A (Pi.single 0 1) + x 1 • A (Pi.single 1 1) + x 2 • A (Pi.single 2 1) := by
    rw [← map_smul,← map_smul,← map_smul,← map_add,← map_add]
    congr 1
    ext i
    fin_cases i <;> simp
  rw [lin v,lin w]
  simp only [pair87,Fin.sum_univ_three, Pi.add_apply,Pi.smul_apply,smul_eq_mul,h₀,h₁,h₂]
  ring

private noncomputable def p87 (r t : ℝ) : V87 := ![r*cos t, r*(sin t/2), 1-r]
private noncomputable def q87 (r t : ℝ) : V87 := ![r*(-sin t), r*(cos t/2), 0]
private noncomputable def v87 (t : ℝ) : V87 := ![cos t, sin t/2, -1]

private lemma pne87 (r t : ℝ) : p87 r t ≠ 0 := by
  intro h
  have h₂ : 1-r = 0 := congrFun h 2
  have h₀ : r*cos t = 0 := congrFun h 0
  have h₁ : r*(sin t/2) = 0 := congrFun h 1
  have hr : r = 1 := by linarith
  rw [hr,one_mul] at h₀ h₁
  have hs : sin t = 0 := by linarith
  have hc := sin_sq_add_cos_sq t
  rw [hs,h₀] at hc
  norm_num at hc

private lemma dr87 (r t : ℝ) :
    HasDerivAt (fun x => p87 x t) (v87 t) r ∧
    HasDerivAt (fun x => q87 x t) (q87 1 t) r := by
  constructor <;> apply hasDerivAt_pi.mpr <;> intro i <;> fin_cases i <;>
    simp [p87,q87,v87]
  · simpa using (hasDerivAt_id' r).mul_const (cos t)
  · simpa using (hasDerivAt_id' r).mul_const (sin t/2)
  · simpa using (hasDerivAt_id' r).const_sub 1
  · simpa using (hasDerivAt_id' r).mul_const (-sin t)
  · simpa using (hasDerivAt_id' r).mul_const (cos t/2)
  · exact hasDerivAt_const _ _

private lemma dt87 (r t : ℝ) :
    HasDerivAt (p87 r) (q87 r t) t ∧ HasDerivAt v87 (q87 1 t) t := by
  constructor <;> apply hasDerivAt_pi.mpr <;> intro i <;> fin_cases i <;>
    simp [p87,q87,v87]
  · simpa using (hasDerivAt_cos t).const_mul r
  · exact ((hasDerivAt_sin t).div_const 2).const_mul r
  · exact hasDerivAt_const _ _
  · exact hasDerivAt_cos t
  · exact (hasDerivAt_sin t).div_const 2
  · exact hasDerivAt_const _ _

private lemma obstruction87 (F : V87 → V87)
    (hf : ContDiffOn ℝ 1 F {x | x ≠ 0})
    (hs : ∀ x, x ≠ 0 → ∀ u v, pair87 (fderiv ℝ F x u) v = pair87 (fderiv ℝ F x v) u)
    (hg : ∀ x y, F ![x,y,0] = ![-y/(x^2+4*y^2),x/(x^2+4*y^2),0]) : False := by
  let K (r t : ℝ) := pair87 (F (p87 r t)) (q87 r t)
  let L (r t : ℝ) := pair87 (F (p87 r t)) (v87 t)
  let D (r t : ℝ) := pair87 (fderiv ℝ F (p87 r t) (v87 t)) (q87 r t) +
    pair87 (F (p87 r t)) (q87 1 t)
  have hF (r t : ℝ) := (hf.contDiffAt (isOpen_ne.mem_nhds (pne87 r t))).differentiableAt_one
  have hr (r t : ℝ) : HasDerivAt (fun x => K x t) (D r t) r :=
    pairder87 ((hF r t).hasFDerivAt.comp_hasDerivAt r (dr87 r t).1) (dr87 r t).2
  have ht (r t : ℝ) : HasDerivAt (L r) (D r t) t := by
    dsimp only [D]
    rw [hs _ (pne87 r t)]
    exact pairder87 ((hF r t).hasFDerivAt.comp_hasDerivAt t (dt87 r t).1) (dt87 r t).2
  have he (r : ℝ) : L r (2*π) = L r 0 := by simp [L,p87,v87]
  have cp : Continuous (fun z : ℝ × ℝ => p87 z.1 z.2) := by
    apply continuous_pi
    intro i
    fin_cases i <;> simp [p87] <;> fun_prop
  have cq : Continuous (fun z : ℝ × ℝ => q87 z.1 z.2) := by
    apply continuous_pi
    intro i
    fin_cases i <;> simp [q87] <;> fun_prop
  have cv : Continuous v87 := by
    apply continuous_pi
    intro i
    fin_cases i <;> simp [v87] <;> fun_prop
  have ca : Continuous (fun z : ℝ × ℝ => F (p87 z.1 z.2)) :=
    hf.continuousOn.comp_continuous cp (fun z => pne87 z.1 z.2)
  have cb : Continuous (fun z : ℝ × ℝ => fderiv ℝ F (p87 z.1 z.2)) :=
    (hf.continuousOn_fderiv_of_isOpen isOpen_ne le_rfl).comp_continuous cp
      (fun z => pne87 z.1 z.2)
  have cc : Continuous (fun z : ℝ × ℝ => q87 1 z.2) :=
    cq.comp (continuous_const.prodMk continuous_snd)
  have cs {X : Type} [TopologicalSpace X] {u v : X → V87}
      (hu : Continuous u) (hv : Continuous v) : Continuous (fun x => pair87 (u x) (v x)) := by
    unfold pair87
    fun_prop
  have ck (r : ℝ) : Continuous (K r) :=
    (cs ca cq).comp (continuous_const.prodMk continuous_id)
  have cd : Continuous (fun z : ℝ × ℝ => D z.1 z.2) :=
    (cs (cb.clm_apply (cv.comp continuous_snd)) cq).add (cs ca cc)
  have hi := path87 ck cd hr ht he
  have hzero : K 0 = fun _ => 0 := by
    ext t
    simp [K,q87,pair87,Fin.sum_univ_three]
  have hone : K 1 = fun _ => 1/2 := by
    ext t
    have hden : cos t ^ 2 + 4 * (sin t / 2)^2 = 1 := by nlinarith [sin_sq_add_cos_sq t]
    simp [K,p87,q87,pair87,Fin.sum_univ_three,hg,hden]
    nlinarith [sin_sq_add_cos_sq t]
  rw [hone,hzero,intervalIntegral.integral_const,intervalIntegral.integral_const] at hi
  simp only [smul_eq_mul] at hi
  linarith [pi_pos]

end

abbrev putnam_1987_a5_solution : Prop := False

theorem putnam_1987_a5 (curl : ((Fin 3 → ℝ) → (Fin 3 → ℝ)) → ((Fin 3 → ℝ) → (Fin 3 → ℝ)))
    (curl_def : ∀ f x, curl f x = ![
      fderiv ℝ f x (Pi.single 1 1) 2 - fderiv ℝ f x (Pi.single 2 1) 1,
      fderiv ℝ f x (Pi.single 2 1) 0 - fderiv ℝ f x (Pi.single 0 1) 2,
      fderiv ℝ f x (Pi.single 0 1) 1 - fderiv ℝ f x (Pi.single 1 1) 0])
    (G : (Fin 2 → ℝ) → (Fin 3 → ℝ))
    (G_def : ∀ x y, G ![x, y] = ![(-y / (x ^ 2 + 4 * y ^ 2)), (x / (x ^ 2 + 4 * y ^ 2)), 0]) :
    (∃ F : (Fin 3 → ℝ) → (Fin 3 → ℝ),
      ContDiffOn ℝ 1 F {v | v ≠ ![0,0,0]} ∧
      (∀ x, x ≠ 0 → curl F x = 0) ∧
      ∀ x y, F ![x, y, 0] = G ![x, y]) ↔ putnam_1987_a5_solution := by
  refine iff_false_intro ?_
  rintro ⟨F,hF,hc,hg⟩
  apply obstruction87 F
  · have he : (![0,0,0] : Fin 3 → ℝ) = 0 := by ext i; fin_cases i <;> rfl
    rw [he] at hF
    exact hF
  · intro x hx
    have h := (curl_def F x).symm.trans (hc x hx)
    exact symmetric87 _ (sub_eq_zero.mp (congrFun h 0)) (sub_eq_zero.mp (congrFun h 1))
      (sub_eq_zero.mp (congrFun h 2))
  · intro x y
    rw [hg,G_def]
