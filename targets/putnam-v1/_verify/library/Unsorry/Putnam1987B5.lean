import Mathlib

open MvPolynomial Real Nat Filter Topology

theorem putnam_1987_b5 (n : ℕ)
(npos : n > 0)
(M : Matrix (Fin (2 * n)) (Fin n) ℂ)
(hM : ∀ z : Matrix (Fin 1) (Fin (2 * n)) ℂ, z * M = 0 → (¬∀ i : Fin (2 * n), z 0 i = 0) → ∃ i : Fin (2 * n), (z 0 i).im ≠ 0)
: (∀ r : Matrix (Fin (2 * n)) (Fin 1) ℝ, ∃ w : Matrix (Fin n) (Fin 1) ℂ, ∀ i : (Fin (2 * n)), ((M * w) i 0).re = r i 0) := by
  -- The argument also works for a zero-dimensional domain.
  have _ := npos
  let L : (Fin n → ℂ) →ₗ[ℝ] (Fin (2*n) → ℝ) :=
    { toFun := fun w i => ∑ j, (M i j * w j).re
      map_add' := by
        intro v w
        funext i
        simp [mul_add, Finset.sum_add_distrib]
      map_smul' := by
        intro c v
        funext i
        simp only [Pi.smul_apply, RingHom.id_apply, smul_eq_mul, Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro j _
        rw [mul_smul_comm, Complex.smul_re, smul_eq_mul] }
  have onto : Function.Surjective L := by
    by_contra h
    rw [← LinearMap.range_eq_top, ← Ne, ← lt_top_iff_ne_top] at h
    obtain ⟨ell,ne,vanish⟩ := L.range.exists_le_ker_of_lt_top h
    let b (i : Fin (2*n)) := ell (Pi.single i 1)
    have rep (v : Fin (2*n) → ℝ) : ell v = ∑ i, v i * b i := by
      have e : v = ∑ i, v i • (Pi.single i (1:ℝ) : Fin (2*n) → ℝ) := by
        funext j
        simp [Finset.sum_apply, Pi.single_apply]
      calc
        _ = ell (∑ i, v i • (Pi.single i (1:ℝ) : Fin (2*n) → ℝ)) := congrArg ell e
        _ = _ := by simp [map_sum, b]
    -- A functional annihilating the range annihilates both parts of every column.
    have test (j : Fin n) (c : ℂ) : ∑ i, (M i j * c).re * b i = 0 := by
      have e : ell (L (Pi.single j c)) = 0 := vanish ⟨_,rfl⟩
      have col : L (Pi.single j c) = fun i => (M i j * c).re := by
        funext i
        change (∑ k, (M i k * (Pi.single j c : Fin n → ℂ) k).re) = _
        rw [Finset.sum_eq_single j]
        · simp
        · intro k _ hk
          simp [hk]
        · simp
      rw [col, rep] at e
      exact e
    let z : Matrix (Fin 1) (Fin (2*n)) ℂ := fun _ i => b i
    have kernel : z * M = 0 := by
      apply Matrix.ext
      intro i j
      apply Complex.ext
      · simpa [Matrix.mul_apply, z, mul_comm] using test j 1
      · simpa [Matrix.mul_apply, z, mul_comm] using test j (-Complex.I)
    have nz : ¬∀ i, z 0 i = 0 := by
      intro hz
      apply ne
      apply LinearMap.ext
      intro v
      have hb (i) : b i = 0 := by simpa [z] using hz i
      rw [rep]
      simp [hb]
    obtain ⟨i,hi⟩ := hM z kernel nz
    exact hi (by simp [z])
  intro r
  obtain ⟨v,hv⟩ := onto (fun i => r i 0)
  refine ⟨fun j _ => v j, fun i => ?_⟩
  rw [Matrix.mul_apply, Complex.re_sum]
  exact congrFun hv i
