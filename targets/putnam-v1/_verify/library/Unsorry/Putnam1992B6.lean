import Mathlib

open Topology Filter Nat Function Polynomial

theorem putnam_1992_b6 (n : ℕ)
  (npos : 0 < n)
  (M : Set (Matrix (Fin n) (Fin n) ℝ))
  (h1 : 1 ∈ M)
  (h2 : ∀ A ∈ M, ∀ B ∈ M, Xor' (A * B ∈ M) (-A * B ∈ M))
  (h3 : ∀ A ∈ M, ∀ B ∈ M, (A * B = B * A) ∨ (A * B = -B * A))
  (h4 : ∀ A ∈ M, A ≠ 1 → ∃ B ∈ M, A * B = -B * A) :
  M.encard ≤ n ^ 2 := by
  classical
  have noNeg (A) (ha : A ∈ M) : -A ∉ M := by
    have h := h2 A ha 1 h1
    rw [mul_one, mul_one] at h
    exact (h.resolve_right (fun e => e.2 ha)).2
  have nz (A) (ha : A ∈ M) (B) (hb : B ∈ M) : A * B ≠ 0 := by
    intro eq
    have h := h2 A ha B hb
    simp [Xor', neg_mul, eq] at h
  have central (A) (ha : A ∈ M) (comm : ∀ B ∈ M, A * B = B * A) : A = 1 := by
    by_contra ne
    obtain ⟨B,hb,anti⟩ := h4 A ha ne
    rw [neg_mul, ← comm B hb] at anti
    have e : (2:ℝ) • (A * B) = 0 := by
      rw [two_smul]
      exact eq_neg_iff_add_eq_zero.mp anti
    exact (smul_ne_zero (by norm_num : (2:ℝ) ≠ 0) (nz A ha B hb)) e
  -- Each square commutes with the entire set, so it equals the identity up to sign.
  have square (A) (ha : A ∈ M) : A * A = 1 ∨ A * A = -1 := by
    have comm (B) (hb : B ∈ M) : (A * A) * B = B * (A * A) := by
      rw [mul_assoc]
      rcases h3 A ha B hb with e|e
      · rw [e, ← mul_assoc, e, mul_assoc]
      · rw [neg_mul] at e
        rw [e, mul_neg, ← mul_assoc, e, neg_mul, neg_neg, mul_assoc]
    rcases (h2 A ha A ha).or with e|e
    · exact Or.inl (central _ e comm)
    · rw [neg_mul] at e
      right
      apply neg_eq_iff_eq_neg.mp
      apply central _ e
      intro B hb
      rw [neg_mul, mul_neg, comm B hb]
  have traceless (A) (ha : A ∈ M) (ne : A ≠ 1) : A.trace = 0 := by
    obtain ⟨B,hb,anti⟩ := h4 A ha ne
    have h := Matrix.trace_mul_comm (A*B) B
    rw [mul_assoc, anti, ← mul_assoc B (-B) A, mul_neg] at h
    rcases square B hb with e|e
    · simp [e] at h
      linarith
    · simp [e] at h
      linarith
  have orth (A) (ha : A ∈ M) (B) (hb : B ∈ M) (ne : A ≠ B) : (A*B).trace = 0 := by
    have impossible (e : A*B = 1 ∨ A*B = -1) : False := by
      have h := mul_assoc A A B
      have nab : B ≠ -A := fun eq => noNeg A ha (eq ▸ hb)
      rcases square A ha with e1|e1 <;> rcases e with e2|e2 <;>
        rw [e1,e2] at h <;> simp at h <;> grind
    rcases (h2 A ha B hb).or with e|e
    · exact traceless _ e fun h => impossible (.inl h)
    · rw [neg_mul] at e
      have ht := traceless _ e fun h => impossible (.inr (neg_eq_iff_eq_neg.mp h))
      simpa using ht
  have diag (A) (ha : A ∈ M) : (A*A).trace ≠ 0 := by
    rcases square A ha with h|h <;> simp [h, npos.ne']
  -- Pair a putative linear relation with each of its terms, using trace of the product.
  have indep : LinearIndependent ℝ (fun A : M => A.val) := by
    rw [linearIndependent_iff']
    intro s c h A hA
    have e := congrArg (fun X => Matrix.trace (A.val * X)) h
    dsimp only at e
    rw [Finset.mul_sum, Matrix.trace_sum, mul_zero, Matrix.trace_zero] at e
    simp only [mul_smul_comm, Matrix.trace_smul, smul_eq_mul] at e
    rw [Finset.sum_eq_single_of_mem A hA] at e
    · exact (mul_eq_zero.mp e).resolve_right (diag _ A.property)
    · intro B _ hBA
      rw [orth _ A.property _ B.property (fun he => hBA (Subtype.ext he.symm)), mul_zero]
  letI : Finite M := indep.finite
  letI := Fintype.ofFinite M
  have h := indep.fintype_card_le_finrank
  rw [Set.encard, ENat.card_eq_coe_fintype_card]
  simp only [Module.finrank_matrix, Fintype.card_fin, Module.finrank_self, mul_one] at h
  exact_mod_cast (show Fintype.card M ≤ n^2 by simpa [sq] using h)
