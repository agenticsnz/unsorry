import Mathlib

section

-- At the kth test point the central term has normalized magnitude one.
-- Each side of the remaining series costs at most one third.
private lemma alternatingPeak (n k : ℕ) (hk : k ≤ n) :
    0 < ∑ i ∈ Finset.Iic n, (-1:ℝ)^k * (-1:ℝ)^i *
      Real.exp (-3*((i:ℝ)-k)^2) := by
  classical
  let T (i : ℕ) := (-1:ℝ)^k * (-1:ℝ)^i * Real.exp (-3*((i:ℝ)-k)^2)
  let w (m : ℕ) := (1/4:ℝ)^(m+1)
  have sum : HasSum w (1/3) := by
    have h := (hasSum_geometric_of_lt_one (by norm_num : (0:ℝ) ≤ 1/4)
      (by norm_num : (1/4:ℝ) < 1)).mul_right (1/4)
    norm_num at h
    simpa only [w,pow_succ,one_div] using h
  have side (s : Finset ℕ) (d : ℕ → ℕ) (inj : Set.InjOn d s)
      (hd : ∀ i ∈ s, ((i:ℝ)-k)^2 = ((d i:ℝ)+1)^2) :
      ∑ i ∈ s, -T i ≤ 1/3 := by
    rw [← sum.tsum_eq]
    refine le_trans ?_ (sum.summable.sum_le_tsum (s.image d) (fun _ _ => by unfold w; positivity))
    rw [Finset.sum_image inj]
    refine Finset.sum_le_sum fun i hi => ?_
    have a : |T i| = Real.exp (-3*((i:ℝ)-k)^2) := by
      simp [T,abs_mul,abs_pow]
    refine (neg_le_abs _).trans ?_
    rw [a,hd i hi]
    have q : Real.exp (-3) ≤ 1/4 := by
      rw [Real.exp_neg,← one_div]
      exact one_div_le_one_div_of_le (by norm_num) (by linarith [Real.add_one_le_exp 3])
    calc
      _ ≤ Real.exp (-3) ^ (d i + 1) := by
        rw [← Real.exp_nat_mul, Real.exp_le_exp]
        push_cast
        nlinarith [Nat.cast_nonneg (α := ℝ) (d i)]
      _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le q _
  let s := (Finset.Iic n).erase k
  have h : ∑ i ∈ s, -T i ≤ (1:ℝ)/3+1/3 := by
    rw [← Finset.sum_filter_add_sum_filter_not s (fun i => i < k)]
    apply add_le_add
    · refine side _ (fun i => k-i-1) ?_ ?_
      · intro i hi j hj e
        simp only [Finset.mem_coe,Finset.mem_filter] at hi hj
        dsimp at e
        omega
      · intro i hi
        have a := (Finset.mem_filter.mp hi).2
        rw [Nat.cast_sub (by omega), Nat.cast_sub (by omega), Nat.cast_one]
        ring
    · refine side _ (fun i => i-k-1) ?_ ?_
      · intro i hi j hj e
        simp only [Finset.mem_coe,Finset.mem_filter,s,Finset.mem_erase] at hi hj
        dsimp at e
        omega
      · intro i hi
        simp only [Finset.mem_filter,s,Finset.mem_erase] at hi
        rw [Nat.cast_sub (by omega), Nat.cast_sub (by omega), Nat.cast_one]
        ring
  have one : T k = 1 := by
    unfold T
    rw [← sq, ← pow_mul, Nat.mul_comm, pow_mul]
    norm_num
  change 0 < ∑ i ∈ Finset.Iic n, T i
  rw [← Finset.sum_erase_add _ _ (Finset.mem_Iic.mpr hk), one]
  rw [Finset.sum_neg_distrib] at h
  unfold s at h
  linarith

end

open Filter Polynomial Topology Nat
abbrev putnam_1990_b5_solution : Prop := True

theorem putnam_1990_b5 :
    (∃ a : ℕ → ℝ, (∀ i, a i ≠ 0) ∧
      (∀ n ≥ 1, (∑ i ∈ Finset.Iic n, a i • X ^ i : Polynomial ℝ).roots.toFinset.card = n)) ↔
    putnam_1990_b5_solution := by
  let a (i : ℕ) := (-1:ℝ)^i * Real.exp (-3*(i:ℝ)^2)
  let t (k : ℕ) := Real.exp (6*k)
  have inc : StrictMono t := by
    intro i j hij
    unfold t
    rw [Real.exp_lt_exp]
    gcongr
  refine iff_of_true ⟨a, fun i => mul_ne_zero (pow_ne_zero i (by norm_num)) (Real.exp_pos _).ne', ?_⟩ trivial
  intro n _
  let P : Polynomial ℝ := ∑ i ∈ Finset.Iic n, a i • X ^ i
  have sign (k) (hk : k ≤ n) : 0 < (-1:ℝ)^k * P.eval (t k) := by
    have eq : (-1:ℝ)^k * P.eval (t k) = Real.exp (3*(k:ℝ)^2) *
        ∑ i ∈ Finset.Iic n, (-1:ℝ)^k * (-1:ℝ)^i * Real.exp (-3*((i:ℝ)-k)^2) := by
      unfold P
      rw [Polynomial.eval_finset_sum, Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [eval_smul,eval_pow,eval_X,smul_eq_mul]
      unfold a t
      rw [← Real.exp_nat_mul, mul_assoc ((-1:ℝ)^i), ← Real.exp_add]
      rw [mul_left_comm (Real.exp _), ← Real.exp_add, mul_assoc]
      ring_nf
    rw [eq]
    exact mul_pos (Real.exp_pos _) (alternatingPeak n k hk)
  have nz : P ≠ 0 := by
    intro e
    have h := sign 0 (by omega)
    simp [e] at h
  have root (i : Fin n) : ∃ r ∈ Set.Ioo (t i) (t (i.val+1)), P.eval r = 0 := by
    let g (r : ℝ) := (-1:ℝ)^i.val * P.eval r
    have h : g (t (i.val+1)) < 0 := by
      have e := sign _ i.isLt
      rw [pow_succ] at e
      unfold g
      linarith
    have cont : Continuous g := continuous_const.mul P.continuous
    obtain ⟨r,hr,e⟩ := intermediate_value_Ioo' (inc (Nat.lt_succ_self i.val)).le
      cont.continuousOn (show (0:ℝ) ∈ Set.Ioo _ _ from ⟨h,sign _ i.isLt.le⟩)
    exact ⟨r,hr,(mul_eq_zero.mp e).resolve_left (pow_ne_zero _ (by norm_num))⟩
  choose r hr he using root
  have ir : StrictMono r := by
    intro i j hij
    exact (hr i).2.trans_le ((inc.monotone (show i.val+1 ≤ j.val from hij)).trans (hr j).1.le)
  change P.roots.toFinset.card = n
  apply le_antisymm
  · refine (Multiset.toFinset_card_le _).trans ((Polynomial.card_roots' P).trans ?_)
    refine Polynomial.natDegree_sum_le_of_forall_le (Finset.Iic n) (fun i => a i • (X:Polynomial ℝ)^i) fun i hi => ?_
    exact (natDegree_smul_le (a i) ((X:Polynomial ℝ)^i)).trans (by rw [natDegree_X_pow]; exact Finset.mem_Iic.mp hi)
  · have le : (Finset.univ.image r).card ≤ P.roots.toFinset.card := by
      apply Finset.card_le_card
      exact Finset.image_subset_iff.mpr fun i _ =>
        Multiset.mem_toFinset.mpr ((Polynomial.mem_roots nz).mpr (he i))
    simpa [Finset.card_image_of_injective _ ir.injective] using le
