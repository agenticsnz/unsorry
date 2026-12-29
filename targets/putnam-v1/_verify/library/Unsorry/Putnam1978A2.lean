import Mathlib

theorem putnam_1978_a2 (n : ℕ)
(npos : n > 0)
(a b : ℝ)
(hab : a ≠ b)
(c : Fin n → ℝ)
(A : Matrix (Fin n) (Fin n) ℝ)
(hA : A = fun i j ↦ ite (i < j) a (ite (i > j) b (c i)))
(p : ℝ → ℝ)
(hp : p = fun x ↦ ∏ i : Fin n, (c i - x))
: (A.det = ((b * p a - a * p b) / (b - a))) := by
  let k : Fin n := ⟨0, npos⟩
  let M (x : ℝ) : Matrix (Fin n) (Fin n) ℝ := fun i j => A i j - x
  let B : Matrix (Fin n) (Fin n) ℝ := fun i j => A i j - A k j
  let u : Fin n → ℝ := fun _ => 1
  have shift (x : ℝ) : (M x).det =
      (B.updateRow k (A k)).det + (-x) * (B.updateRow k u).det := by
    rw [← Matrix.det_updateRow_smul, ← Matrix.det_updateRow_add]
    symm
    apply Matrix.det_eq_of_forall_row_eq_smul_add_const
      (fun i => if i = k then 0 else -1) k (by simp)
    intro i j
    by_cases hi : i = k
    · subst i
      simp [M, u, sub_eq_add_neg]
    · rw [Matrix.updateRow_ne hi]
      simp only [B, M, if_neg hi]
      ring
  have base : (M 0).det = A.det := by
    have he : M 0 = A := by ext; simp [M]
    rw [he]
  have pa : (M a).det = p a := by
    have lower : (M a).BlockTriangular OrderDual.toDual := by
      intro i j h
      have hij : i < j := h
      simp [M, hA, hij]
    rw [Matrix.det_of_lowerTriangular _ lower, hp]
    simp [M, hA]
  have pb : (M b).det = p b := by
    have upper : (M b).BlockTriangular id := by
      intro i j h
      have hij : j < i := h
      simp [M, hA, hij.not_gt, hij]
    rw [Matrix.det_of_upperTriangular upper, hp]
    simp [M, hA]
  rw [← base, ← pa, ← pb, shift, shift, shift]
  apply (eq_div_iff (sub_ne_zero.mpr hab.symm)).mpr
  ring
