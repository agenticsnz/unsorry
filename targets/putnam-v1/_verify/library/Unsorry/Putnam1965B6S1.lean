import Mathlib

private lemma dist_sq_fin2 (X Y : EuclideanSpace ℝ (Fin 2)) :
    dist X Y ^ 2 = (X 0 - Y 0) ^ 2 + (X 1 - Y 1) ^ 2 := by
  rw [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two]
  simp [Real.dist_eq, sq_abs]

theorem circle_inter_nonempty_iff_dist_le
    (P Q : EuclideanSpace ℝ (Fin 2)) (r s : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    (Metric.sphere P r ∩ Metric.sphere Q s).Nonempty ↔
      |r - s| ≤ dist P Q ∧ dist P Q ≤ r + s := by
  constructor
  · rintro ⟨X, hXP, hXQ⟩
    simp only [Metric.mem_sphere] at hXP hXQ
    constructor
    · rw [← hXP, ← hXQ]
      rw [abs_le]
      constructor
      · linarith [dist_triangle Q P X, dist_comm Q X, dist_comm P X, dist_comm Q P]
      · linarith [dist_triangle P Q X, dist_comm P X, dist_comm Q X]
    · calc dist P Q ≤ dist P X + dist X Q := dist_triangle P X Q
        _ = r + s := by rw [dist_comm P X, hXP, hXQ]
  · rintro ⟨hlow, hhigh⟩
    set d := dist P Q with hd_def
    have hd_sq : d ^ 2 = (P 0 - Q 0) ^ 2 + (P 1 - Q 1) ^ 2 := dist_sq_fin2 P Q
    by_cases hd0 : d = 0
    · have hrs : r = s := by
        rw [hd0] at hlow
        have : |r - s| = 0 := le_antisymm hlow (abs_nonneg _)
        linarith [abs_eq_zero.mp this]
      have hPQ : P = Q := dist_eq_zero.mp (hd_def ▸ hd0)
      subst hPQ; subst hrs
      let X : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![P 0 + r, P 1]
      refine ⟨X, ?_, ?_⟩ <;>
        · simp only [Metric.mem_sphere]
          have hsq : dist X P ^ 2 = r ^ 2 := by
            rw [dist_sq_fin2]; simp [X]
          nlinarith [dist_nonneg (x := X) (y := P), hr]
    · have hd_pos : 0 < d := lt_of_le_of_ne dist_nonneg (Ne.symm hd0)
      let ux : ℝ := (Q 0 - P 0) / d
      let uy : ℝ := (Q 1 - P 1) / d
      have hu : ux ^ 2 + uy ^ 2 = 1 := by
        simp only [ux, uy]
        field_simp [hd_pos.ne']
        linarith [hd_sq]
      let t : ℝ := (d ^ 2 + r ^ 2 - s ^ 2) / (2 * d)
      have hrad_nn : 0 ≤ r ^ 2 - t ^ 2 := by
        have habs := abs_le.mp hlow
        have h1 : 0 ≤ (r + s) ^ 2 - d ^ 2 := by nlinarith
        have h2 : 0 ≤ d ^ 2 - (r - s) ^ 2 := by nlinarith
        have hfac : r ^ 2 - t ^ 2 =
            ((r + s) ^ 2 - d ^ 2) * (d ^ 2 - (r - s) ^ 2) / (4 * d ^ 2) := by
          simp only [t]; field_simp [hd_pos.ne']; ring
        rw [hfac]
        exact div_nonneg (mul_nonneg h1 h2) (by positivity)
      let h : ℝ := Real.sqrt (r ^ 2 - t ^ 2)
      have hh_sq : h ^ 2 = r ^ 2 - t ^ 2 := Real.sq_sqrt hrad_nn
      let X : EuclideanSpace ℝ (Fin 2) :=
        WithLp.toLp 2 ![P 0 + t * ux - h * uy, P 1 + t * uy + h * ux]
      have hXP_sq : dist X P ^ 2 = r ^ 2 := by
        rw [dist_sq_fin2]
        simp only [X, Matrix.cons_val_zero, Matrix.cons_val_one]
        have : (P 0 + t * ux - h * uy - P 0) ^ 2 + (P 1 + t * uy + h * ux - P 1) ^ 2 =
            (t ^ 2 + h ^ 2) * (ux ^ 2 + uy ^ 2) := by ring
        rw [this, hu, hh_sq]; ring
      have hXQ_sq : dist X Q ^ 2 = s ^ 2 := by
        rw [dist_sq_fin2]
        simp only [X, Matrix.cons_val_zero, Matrix.cons_val_one]
        have hqx : Q 0 - P 0 = d * ux := by simp only [ux]; field_simp [hd_pos.ne']
        have hqy : Q 1 - P 1 = d * uy := by simp only [uy]; field_simp [hd_pos.ne']
        have hdiff : (P 0 + t * ux - h * uy - Q 0) ^ 2 + (P 1 + t * uy + h * ux - Q 1) ^ 2 =
            ((t - d) ^ 2 + h ^ 2) * (ux ^ 2 + uy ^ 2) := by
          have : P 0 + t * ux - h * uy - Q 0 = (t - d) * ux - h * uy := by linarith
          have : P 1 + t * uy + h * ux - Q 1 = (t - d) * uy + h * ux := by linarith
          linear_combination
            (P 0 + t * ux - h * uy - Q 0 + ((t - d) * ux - h * uy)) * ‹P 0 + t * ux - h * uy - Q 0 = _› +
            (P 1 + t * uy + h * ux - Q 1 + ((t - d) * uy + h * ux)) * ‹P 1 + t * uy + h * ux - Q 1 = _›
        rw [hdiff, hu, hh_sq]
        have htd : 2 * d * t = d ^ 2 + r ^ 2 - s ^ 2 := by
          simp only [t]; field_simp [hd_pos.ne']
        linarith [show (t - d) ^ 2 + (r ^ 2 - t ^ 2) = d ^ 2 + r ^ 2 - 2 * d * t by ring]
      refine ⟨X, ?_, ?_⟩
      · simp only [Metric.mem_sphere]
        nlinarith [dist_nonneg (x := X) (y := P), hr, hXP_sq]
      · simp only [Metric.mem_sphere]
        nlinarith [dist_nonneg (x := X) (y := Q), hs, hXQ_sq]
