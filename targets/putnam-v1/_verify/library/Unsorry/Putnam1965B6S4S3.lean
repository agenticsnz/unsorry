import Mathlib

private lemma dist_sq_euc2 (X Y : EuclideanSpace ℝ (Fin 2)) :
    dist X Y ^ 2 = (X 0 - Y 0) ^ 2 + (X 1 - Y 1) ^ 2 := by
  rw [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two]
  simp [Real.dist_eq, sq_abs]

private lemma collinear_of_ortho_dot (A B : EuclideanSpace ℝ (Fin 2)) (hAB : A ≠ B)
    (w0 w1 : ℝ) (hw : w0 ^ 2 + w1 ^ 2 ≠ 0)
    (hB : (B 0 - A 0) * w0 + (B 1 - A 1) * w1 = 0)
    (S : Set (EuclideanSpace ℝ (Fin 2)))
    (hS : ∀ X ∈ S, (X 0 - A 0) * w0 + (X 1 - A 1) * w1 = 0) :
    Collinear ℝ S := by
  rw [collinear_iff_exists_forall_eq_smul_vadd]
  refine ⟨A, B - A, fun X hX => ?_⟩
  have hd_pos : 0 < (B 0 - A 0) ^ 2 + (B 1 - A 1) ^ 2 := by
    rw [← dist_sq_euc2]
    exact sq_pos_of_pos (dist_pos.mpr hAB.symm)
  let t : ℝ := ((X 0 - A 0) * (B 0 - A 0) + (X 1 - A 1) * (B 1 - A 1)) /
    ((B 0 - A 0) ^ 2 + (B 1 - A 1) ^ 2)
  refine ⟨t, ?_⟩
  have hXdot := hS X hX
  have hcross : (X 0 - A 0) * (B 1 - A 1) - (X 1 - A 1) * (B 0 - A 0) = 0 := by
    have hmul0 : ((X 0 - A 0) * (B 1 - A 1) - (X 1 - A 1) * (B 0 - A 0)) * w0 = 0 := by
      linear_combination (B 1 - A 1) * hXdot - (X 1 - A 1) * hB
    have hmul1 : ((X 0 - A 0) * (B 1 - A 1) - (X 1 - A 1) * (B 0 - A 0)) * w1 = 0 := by
      linear_combination (X 0 - A 0) * hB - (B 0 - A 0) * hXdot
    by_contra hne
    have : w0 = 0 := (mul_eq_zero.mp hmul0).resolve_left hne
    have : w1 = 0 := (mul_eq_zero.mp hmul1).resolve_left hne
    apply hw; nlinarith
  ext i
  simp only [vadd_eq_add, PiLp.add_apply, PiLp.smul_apply, PiLp.sub_apply, smul_eq_mul]
  fin_cases i
  · dsimp only [Fin.zero_eta, Fin.isValue]
    simp only [t]; field_simp [hd_pos.ne']
    linear_combination (B 1 - A 1) * hcross
  · dsimp only [Fin.mk_one, Fin.isValue]
    simp only [t]; field_simp [hd_pos.ne']
    linear_combination -(B 0 - A 0) * hcross

private lemma exists_circle_avoiding_point (A C D : EuclideanSpace ℝ (Fin 2))
    (hCD : C ≠ D)
    (hncol : ¬ Collinear ℝ ({A, C, D} : Set (EuclideanSpace ℝ (Fin 2)))) :
    ∃ (s : ℝ) (Q : EuclideanSpace ℝ (Fin 2)),
      dist Q C = s ∧ dist Q D = s ∧ dist Q A ≠ s := by
  let mx : ℝ := (C 0 + D 0) / 2
  let my : ℝ := (C 1 + D 1) / 2
  let nx : ℝ := -(D 1 - C 1)
  let ny : ℝ := D 0 - C 0
  let Q : ℝ → EuclideanSpace ℝ (Fin 2) := fun t =>
    WithLp.toLp 2 ![mx + t * nx, my + t * ny]
  have hQeq : ∀ t : ℝ, dist (Q t) C = dist (Q t) D := by
    intro t
    have hsq : dist (Q t) C ^ 2 = dist (Q t) D ^ 2 := by
      rw [dist_sq_euc2, dist_sq_euc2]
      simp only [Q, mx, my, nx, ny, Matrix.cons_val_zero, Matrix.cons_val_one]
      ring
    exact (sq_eq_sq₀ dist_nonneg dist_nonneg).mp hsq
  by_cases h0 : dist (Q 0) A = dist (Q 0) C
  · refine ⟨dist (Q 1) C, Q 1, rfl, (hQeq 1).symm, fun h1 => hncol ?_⟩
    have h0sq : dist (Q 0) A ^ 2 = dist (Q 0) C ^ 2 := by rw [h0]
    have h1sq : dist (Q 1) A ^ 2 = dist (Q 1) C ^ 2 := by rw [h1]
    rw [dist_sq_euc2, dist_sq_euc2] at h0sq h1sq
    simp only [Q, mx, my, nx, ny, zero_mul, one_mul, add_zero,
      Matrix.cons_val_zero, Matrix.cons_val_one] at h0sq h1sq
    have hdotA : (A 0 - C 0) * nx + (A 1 - C 1) * ny = 0 := by
      simp only [nx, ny]; linarith
    have hn_ne : nx ^ 2 + ny ^ 2 ≠ 0 := by
      have : 0 < dist D C ^ 2 := sq_pos_of_pos (dist_pos.mpr hCD.symm)
      rw [dist_sq_euc2] at this
      simp only [nx, ny]; linarith
    refine collinear_of_ortho_dot C D hCD nx ny hn_ne (by simp [nx, ny]; ring) _ ?_
    rintro X (rfl | rfl | rfl)
    · exact hdotA
    · ring
    · simp [nx, ny]; ring
  · exact ⟨dist (Q 0) C, Q 0, rfl, (hQeq 0).symm, h0⟩

private lemma disjoint_of_dist_gt_sum (P Q : EuclideanSpace ℝ (Fin 2)) (r s : ℝ)
    (h : r + s < dist P Q) : ¬ (Metric.sphere P r ∩ Metric.sphere Q s).Nonempty := by
  rintro ⟨X, hXP, hXQ⟩
  simp only [Metric.mem_sphere] at hXP hXQ
  linarith [dist_triangle P X Q, dist_comm P X]

theorem exists_separated_circles_of_directions_linearDependent
    (A B C D : EuclideanSpace ℝ (Fin 2))
    (hncol : ¬ Collinear ℝ ({A, B, C, D} : Set (EuclideanSpace ℝ (Fin 2))))
    (_hncon : ¬ ∃ (r : ℝ) (P : EuclideanSpace ℝ (Fin 2)),
      dist P A = r ∧ dist P B = r ∧ dist P C = r ∧ dist P D = r)
    (hpar : ¬ LinearIndependent ℝ ![B - A, D - C]) :
    ∃ (r s : ℝ) (P Q : EuclideanSpace ℝ (Fin 2)),
      dist P A = r ∧ dist P B = r ∧ dist Q C = s ∧ dist Q D = s ∧
      ¬ (Metric.sphere P r ∩ Metric.sphere Q s).Nonempty := by
  by_cases hAB : A = B
  · subst hAB
    by_cases hCD : C = D
    · subst hCD
      exfalso
      apply hncol
      have hset : ({A, A, C, C} : Set (EuclideanSpace ℝ (Fin 2))) = {A, C} := by ext x; simp
      rw [hset]
      exact collinear_pair ℝ A C
    · have hncol3 : ¬ Collinear ℝ ({A, C, D} : Set (EuclideanSpace ℝ (Fin 2))) := by
        intro hc; apply hncol
        have : ({A, A, C, D} : Set (EuclideanSpace ℝ (Fin 2))) = {A, C, D} := by ext x; simp
        rwa [this]
      rcases exists_circle_avoiding_point A C D hCD hncol3 with ⟨s, Q, hQC, hQD, hQA⟩
      refine ⟨0, s, A, Q, dist_self A, dist_self A, hQC, hQD, ?_⟩
      rintro ⟨X, hXA, hXQ⟩
      simp only [Metric.mem_sphere, dist_eq_zero] at hXA hXQ
      rw [hXA] at hXQ
      exact hQA (dist_comm A Q ▸ hXQ)
  · by_cases hCD : C = D
    · subst hCD
      have hncol3 : ¬ Collinear ℝ ({C, A, B} : Set (EuclideanSpace ℝ (Fin 2))) := by
        intro hc; apply hncol
        have : ({A, B, C, C} : Set (EuclideanSpace ℝ (Fin 2))) = {C, A, B} := by
          ext x; simp [or_comm, or_left_comm]
        rwa [this]
      rcases exists_circle_avoiding_point C A B hAB hncol3 with ⟨r, P, hPA, hPB, hPC⟩
      refine ⟨r, 0, P, C, hPA, hPB, dist_self C, dist_self C, ?_⟩
      rintro ⟨X, hXP, hXC⟩
      simp only [Metric.mem_sphere, dist_eq_zero] at hXP hXC
      rw [hXC] at hXP
      exact hPC (dist_comm C P ▸ hXP)
    · -- Both A ≠ B and C ≠ D, with B - A and D - C linearly dependent
      rw [Fintype.not_linearIndependent_iff] at hpar
      rcases hpar with ⟨c, hsum, j, hj⟩
      rw [Fin.sum_univ_two] at hsum
      have hx0 : c 0 * (B 0 - A 0) + c 1 * (D 0 - C 0) = 0 := by
        have := congr_arg (fun v : EuclideanSpace ℝ (Fin 2) => v 0) hsum
        simpa [PiLp.add_apply, PiLp.smul_apply, PiLp.sub_apply, smul_eq_mul] using this
      have hx1 : c 0 * (B 1 - A 1) + c 1 * (D 1 - C 1) = 0 := by
        have := congr_arg (fun v : EuclideanSpace ℝ (Fin 2) => v 1) hsum
        simpa [PiLp.add_apply, PiLp.smul_apply, PiLp.sub_apply, smul_eq_mul] using this
      have hcross : (B 0 - A 0) * (D 1 - C 1) - (B 1 - A 1) * (D 0 - C 0) = 0 := by
        fin_cases j
        · have hc0 : c 0 ≠ 0 := hj
          have : c 0 * ((B 0 - A 0) * (D 1 - C 1) - (B 1 - A 1) * (D 0 - C 0)) = 0 := by
            linear_combination (D 1 - C 1) * hx0 - (D 0 - C 0) * hx1
          exact (mul_eq_zero.mp this).resolve_left hc0
        · have hc1 : c 1 ≠ 0 := hj
          have : c 1 * ((B 0 - A 0) * (D 1 - C 1) - (B 1 - A 1) * (D 0 - C 0)) = 0 := by
            linear_combination (B 0 - A 0) * hx1 - (B 1 - A 1) * hx0
          exact (mul_eq_zero.mp this).resolve_left hc1
      let m1x : ℝ := (A 0 + B 0) / 2
      let m1y : ℝ := (A 1 + B 1) / 2
      let m2x : ℝ := (C 0 + D 0) / 2
      let m2y : ℝ := (C 1 + D 1) / 2
      let nx0 : ℝ := -(B 1 - A 1)
      let ny0 : ℝ := B 0 - A 0
      have hL2_pos : 0 < nx0 ^ 2 + ny0 ^ 2 := by
        have : 0 < dist B A ^ 2 := sq_pos_of_pos (dist_pos.mpr (Ne.symm hAB))
        rw [dist_sq_euc2] at this
        simp only [nx0, ny0]; linarith
      let h0 : ℝ := (m1x - m2x) * nx0 + (m1y - m2y) * ny0
      have hh0_ne : h0 ≠ 0 := by
        intro hh
        apply hncol
        refine collinear_of_ortho_dot A B hAB nx0 ny0 hL2_pos.ne' (by simp [nx0, ny0]; ring) _ ?_
        have hdotD : (D 0 - C 0) * nx0 + (D 1 - C 1) * ny0 = 0 := by
          simp only [nx0, ny0]; linarith [hcross]
        rintro X (rfl | rfl | rfl | rfl)
        · ring
        · simp [nx0, ny0]; ring
        · simp only [h0, m1x, m1y, m2x, m2y, nx0, ny0] at hh hdotD ⊢; linarith
        · simp only [h0, m1x, m1y, m2x, m2y, nx0, ny0] at hh hdotD ⊢; linarith
      let sgn : ℝ := if 0 < h0 then 1 else -1
      have hsgn_sq : sgn ^ 2 = 1 := by by_cases hp : 0 < h0 <;> simp [sgn, hp]
      let wx : ℝ := sgn * nx0
      let wy : ℝ := sgn * ny0
      let L2 : ℝ := wx ^ 2 + wy ^ 2
      have hL2_eq : L2 = nx0 ^ 2 + ny0 ^ 2 := by
        simp only [L2, wx, wy]
        have : (sgn * nx0) ^ 2 + (sgn * ny0) ^ 2 = sgn ^ 2 * (nx0 ^ 2 + ny0 ^ 2) := by ring
        rw [this, hsgn_sq, one_mul]
      have hL2 : 0 < L2 := hL2_eq ▸ hL2_pos
      let L : ℝ := Real.sqrt L2
      have hL_pos : 0 < L := Real.sqrt_pos.mpr hL2
      have hL_sq : L ^ 2 = L2 := Real.sq_sqrt hL2.le
      let h : ℝ := (m1x - m2x) * wx + (m1y - m2y) * wy
      have hh_pos : 0 < h := by
        have : h = sgn * h0 := by simp only [h, h0, wx, wy]; ring
        rw [this]
        by_cases hp : 0 < h0
        · simp [sgn, hp]
        · have hlt : h0 < 0 := lt_of_le_of_ne (le_of_not_gt hp) hh0_ne
          simp [sgn, hp]; linarith
      have hwAB : (B 0 - A 0) * wx + (B 1 - A 1) * wy = 0 := by
        simp only [wx, wy, nx0, ny0]; ring
      have hwCD : (D 0 - C 0) * wx + (D 1 - C 1) * wy = 0 := by
        simp only [wx, wy, nx0, ny0]
        linear_combination sgn * hcross
      let a2 : ℝ := dist B A ^ 2 / 4
      let b2 : ℝ := dist D C ^ 2 / 4
      have ha2_nn : 0 ≤ a2 := by positivity
      have hb2_nn : 0 ≤ b2 := by positivity
      let t : ℝ := (a2 + b2) / h + 1
      have ht_pos : 0 < t := by positivity
      let P : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![m1x + t * wx, m1y + t * wy]
      let Q : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![m2x - t * wx, m2y - t * wy]
      have hPA_sq : dist P A ^ 2 = t ^ 2 * L2 + a2 := by
        rw [dist_sq_euc2]
        simp only [P, L2, a2, dist_sq_euc2, m1x, m1y, Matrix.cons_val_zero, Matrix.cons_val_one]
        linear_combination t * hwAB
      have hPB_sq : dist P B ^ 2 = t ^ 2 * L2 + a2 := by
        rw [dist_sq_euc2]
        simp only [P, L2, a2, dist_sq_euc2, m1x, m1y, Matrix.cons_val_zero, Matrix.cons_val_one]
        linear_combination -t * hwAB
      have hQC_sq : dist Q C ^ 2 = t ^ 2 * L2 + b2 := by
        rw [dist_sq_euc2]
        simp only [Q, L2, b2, dist_sq_euc2, m2x, m2y, Matrix.cons_val_zero, Matrix.cons_val_one]
        linear_combination -t * hwCD
      have hQD_sq : dist Q D ^ 2 = t ^ 2 * L2 + b2 := by
        rw [dist_sq_euc2]
        simp only [Q, L2, b2, dist_sq_euc2, m2x, m2y, Matrix.cons_val_zero, Matrix.cons_val_one]
        linear_combination t * hwCD
      have hPeq : dist P A = dist P B :=
        (sq_eq_sq₀ dist_nonneg dist_nonneg).mp (hPA_sq.trans hPB_sq.symm)
      have hQeq : dist Q C = dist Q D :=
        (sq_eq_sq₀ dist_nonneg dist_nonneg).mp (hQC_sq.trans hQD_sq.symm)
      have hth : a2 + b2 < t * h := by
        have : t * h = a2 + b2 + h := by simp only [t]; field_simp [hh_pos.ne']
        linarith
      have hexp : (t * L + h / (2 * L)) ^ 2 = t ^ 2 * L2 + t * h + (h / (2 * L)) ^ 2 := by
        rw [← hL_sq]; field_simp [hL_pos.ne']; ring
      have hbound_pos : 0 ≤ t * L + h / (2 * L) := by positivity
      have hr_lt : dist P A < t * L + h / (2 * L) := by
        refine lt_of_pow_lt_pow_left₀ 2 hbound_pos ?_
        rw [hPA_sq, hexp]
        have hsq_nn : 0 ≤ (h / (2 * L)) ^ 2 := sq_nonneg _
        linarith
      have hs_lt : dist Q C < t * L + h / (2 * L) := by
        refine lt_of_pow_lt_pow_left₀ 2 hbound_pos ?_
        rw [hQC_sq, hexp]
        have hsq_nn : 0 ≤ (h / (2 * L)) ^ 2 := sq_nonneg _
        linarith
      have hcs : 2 * t * L2 + h ≤ dist P Q * L := by
        have hdot : (P 0 - Q 0) * wx + (P 1 - Q 1) * wy = 2 * t * L2 + h := by
          simp only [P, Q, L2, h, Matrix.cons_val_zero, Matrix.cons_val_one]
          ring
        have hcs_sq : (2 * t * L2 + h) ^ 2 ≤ (dist P Q * L) ^ 2 := by
          rw [mul_pow, hL_sq, ← hdot, dist_sq_euc2]
          simp only [L2]
          have hlag : ((P 0 - Q 0) ^ 2 + (P 1 - Q 1) ^ 2) * (wx ^ 2 + wy ^ 2) -
              ((P 0 - Q 0) * wx + (P 1 - Q 1) * wy) ^ 2 =
              ((P 0 - Q 0) * wy - (P 1 - Q 1) * wx) ^ 2 := by ring
          have hnn : 0 ≤ ((P 0 - Q 0) * wy - (P 1 - Q 1) * wx) ^ 2 := sq_nonneg _
          linarith
        exact le_of_pow_le_pow_left₀ (by norm_num : 2 ≠ 0) (by positivity) hcs_sq
      have hgap : dist P A + dist Q C < dist P Q := by
        have hsum_lt : dist P A + dist Q C < 2 * t * L + h / L := by
          have hadd := add_lt_add hr_lt hs_lt
          have hhalf : (t * L + h / (2 * L)) + (t * L + h / (2 * L)) = 2 * t * L + h / L := by
            field_simp [hL_pos.ne']; ring
          rwa [hhalf] at hadd
        have hmul : (dist P A + dist Q C) * L < (2 * t * L + h / L) * L :=
          mul_lt_mul_of_pos_right hsum_lt hL_pos
        have hrhs : (2 * t * L + h / L) * L = 2 * t * L2 + h := by
          rw [← hL_sq]; field_simp [hL_pos.ne']
        have hlt_mul : (dist P A + dist Q C) * L < dist P Q * L :=
          lt_of_lt_of_le (hrhs ▸ hmul) hcs
        exact lt_of_mul_lt_mul_right hlt_mul hL_pos.le
      exact ⟨dist P A, dist Q C, P, Q, rfl, hPeq.symm, rfl, hQeq.symm,
        disjoint_of_dist_gt_sum P Q _ _ hgap⟩
