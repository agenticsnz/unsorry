import Mathlib

theorem putnam_1986_a5 (n : ℕ) (hn : 1 ≤ n)
  (f : Fin n → ((Fin n → ℝ) → ℝ))
  (hf : ∀ i, ContDiff ℝ 2 (f i))
  (C : Fin n → Fin n → ℝ)
  (hf' : ∀ i j : Fin n, ∀ x : Fin n → ℝ, fderiv ℝ (f i) x (Pi.single j 1) - fderiv ℝ (f j) x (Pi.single i 1) = C i j)
  : ∃ g : (Fin n → ℝ) → ℝ, ∀ i : Fin n, IsLinearMap ℝ (λ x ↦ f i x + fderiv ℝ g x (Pi.single i 1)) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hn)
  let e (i : Fin (m + 1)) : (Fin (m + 1) → ℝ) := Pi.single i 1
  let A (i : Fin (m + 1)) := fderiv ℝ (f i) 0
  have hfd (i : Fin (m + 1)) := (hf i).differentiable (by norm_num)
  -- Subtract the original field from its linearization at the origin.
  let w (x : (Fin (m + 1) → ℝ)) : (Fin (m + 1) → ℝ) →L[ℝ] ℝ :=
    ∑ i : Fin (m + 1), (A i x - f i x) • ContinuousLinearMap.proj i
  have component (i : Fin (m + 1)) (x : (Fin (m + 1) → ℝ)) : w x (e i) = A i x - f i x := by
    simp [w, e, ContinuousLinearMap.sum_apply, Pi.single_apply]
  have hw : Differentiable ℝ w := by
    unfold w
    exact Differentiable.fun_sum fun i _ =>
      ((A i).differentiable.sub (hfd i)).smul (differentiable_const _)
  have coord (a v : (Fin (m + 1) → ℝ)) (i : Fin (m + 1)) :
      fderiv ℝ w a v (e i) = A i v - fderiv ℝ (f i) a v := by
    have hd := (hw a).hasFDerivAt.clm_apply (hasFDerivAt_const (e i) a (𝕜 := ℝ))
    simp only [component, ContinuousLinearMap.comp_zero, zero_add] at hd
    have he := hd.unique ((A i).hasFDerivAt.sub (hfd i a).hasFDerivAt)
    exact DFunLike.congr_fun he v
  have symm (a : (Fin (m + 1) → ℝ)) (i j : Fin (m + 1)) :
      fderiv ℝ w a (e i) (e j) = fderiv ℝ w a (e j) (e i) := by
    rw [coord, coord]
    unfold A e
    linarith [hf' i j a, hf' i j 0]
  have basis (x : (Fin (m + 1) → ℝ)) : x = ∑ i, x i • e i := by
    ext j
    simp [Finset.sum_apply, e, Pi.single_apply]
  have closed (a : (Fin (m + 1) → ℝ)) (_ : a ∈ Set.univ) (x y : (Fin (m + 1) → ℝ)) :
      fderiv ℝ w a x y = fderiv ℝ w a y x := by
    conv_lhs => rw [basis x, basis y]
    conv_rhs => rw [basis x, basis y]
    simp only [map_sum, map_smul, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply, smul_eq_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [symm]
    ring
  obtain ⟨g, hg⟩ := (convex_univ : Convex ℝ (Set.univ : Set (Fin (m + 1) → ℝ))).exists_forall_hasFDerivAt_of_fderiv_symmetric
    isOpen_univ hw.differentiableOn closed
  refine ⟨g, fun i => ?_⟩
  have he : (fun x => f i x + fderiv ℝ g x (Pi.single i 1)) = A i := by
    funext x
    rw [(hg x (Set.mem_univ _)).fderiv, component]
    ring
  rw [he]
  exact (A i).isLinear
