import Mathlib

open Topology Filter
noncomputable abbrev putnam_1984_a3_solution : MvPolynomial (Fin 3) ℝ := (MvPolynomial.X 2) ^ 2 * ((MvPolynomial.X 0) ^ 2 - (MvPolynomial.X 1) ^ 2)

theorem putnam_1984_a3 (n : ℕ)
(a b : ℝ)
(Mn : ℝ → Matrix (Fin (2 * n)) (Fin (2 * n)) ℝ)
(polyabn : Fin 3 → ℝ)
(npos : n > 0)
(aneb : a ≠ b)
(hMn : Mn = fun x : ℝ => fun i j : Fin (2 * n) => if i = j then x else if Even (i.1 + j.1) then a else b)
(hpolyabn : polyabn 0 = a ∧ polyabn 1 = b ∧ polyabn 2 = n)
: Tendsto (fun x : ℝ => (Mn x).det / (x - a) ^ (2 * n - 2)) (𝓝[≠] a) (𝓝 (MvPolynomial.eval polyabn putnam_1984_a3_solution)) := by
  -- Factor the parity-dependent part through two columns.
  let A : Matrix (Fin (2*n)) (Fin 2) ℝ := fun i k =>
    if Even i.val then (if k=0 then 1 else 0) else (if k=0 then 0 else 1)
  let B : Matrix (Fin 2) (Fin (2*n)) ℝ := fun k j =>
    if Even j.val then (if k=0 then a else b) else (if k=0 then b else a)
  have splitM (x : ℝ) : Mn x = (x-a) • (1 : Matrix (Fin (2*n)) (Fin (2*n)) ℝ) + A*B := by
    rw [hMn]
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, Matrix.one_apply,
      Matrix.mul_apply, Fin.sum_univ_two, A, B, Nat.even_add]
    by_cases e : i = j
    · subst j
      by_cases h : Even i.val <;> simp [h]
    · by_cases g : Even i.val <;> by_cases h : Even j.val <;> simp [e, g, h]
  have pairs (u v : ℝ) (m : ℕ) :
      (∑ i ∈ Finset.range (2*m), if Even i then u else v) = m * (u+v) := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [Nat.mul_succ, Finset.sum_range_succ, Finset.sum_range_succ, ih,
        if_pos (even_two_mul m), if_neg (Nat.not_even_two_mul_add_one m)]
      push_cast
      ring
  have small (i j : Fin 2) : (B*A) i j = n * (if i=j then a else b) := by
    rw [Matrix.mul_apply]
    let u := (if i=0 then a else b) * (if j=0 then 1 else 0)
    let v := (if i=0 then b else a) * (if j=0 then 0 else 1)
    calc
      _ = ∑ k : Fin (2*n), (if Even k.val then u else v) := by
        refine Finset.sum_congr rfl fun k _ => ?_
        by_cases h : Even k.val <;> simp [h, A, B, u, v]
      _ = (n:ℝ) * (u+v) := (Fin.sum_univ_eq_sum_range
        (fun k => if Even k then u else v) _).trans (pairs u v n)
      _ = _ := by fin_cases i <;> fin_cases j <;> simp [u,v]
  let q (x : ℝ) := (x-a+(n:ℝ)*a)^2 - ((n:ℝ)*b)^2
  have det (x : ℝ) (h : x ≠ a) : (Mn x).det = (x-a)^(2*n-2) * q x := by
    let d := x-a
    have hd : d ≠ 0 := sub_ne_zero.mpr h
    have left : Mn x = d • (1 + (d⁻¹ • A)*B) := by
      rw [splitM, Matrix.smul_mul, smul_add, smul_inv_smul₀ hd]
    have right : (d • ((1:Matrix (Fin 2) (Fin 2) ℝ) + d⁻¹ • (B*A))).det = q x := by
      rw [smul_add, smul_inv_smul₀ hd, Matrix.det_fin_two]
      simp [Matrix.smul_apply, small, q, d]
      ring
    rw [left, ← right, Matrix.det_smul, Matrix.det_one_add_mul_comm,
      Matrix.mul_smul, Matrix.det_smul, Fintype.card_fin, Fintype.card_fin,
      ← mul_assoc, ← pow_add, Nat.sub_add_cancel (by omega : 2 ≤ 2*n)]
  have limit : Tendsto q (𝓝[≠] a) (𝓝 (q a)) :=
    (show Continuous q by unfold q; fun_prop).continuousWithinAt
  have val : q a = MvPolynomial.eval polyabn putnam_1984_a3_solution := by
    simp [q, putnam_1984_a3_solution, hpolyabn.1, hpolyabn.2.1, hpolyabn.2.2]
    ring
  rw [← val]
  refine limit.congr' ?_
  have ball := Metric.ball_mem_nhds a (dist_pos.mpr aneb)
  filter_upwards [mem_nhdsWithin_of_mem_nhds ball, self_mem_nhdsWithin] with x _ hx
  have h : x ≠ a := hx
  rw [det x h, mul_comm, mul_div_cancel_right₀ _ (pow_ne_zero _ (sub_ne_zero.mpr h))]
