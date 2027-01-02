import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Trace

theorem putnam_1985_b6 (n : ℕ)
(_npos : n > 0)
(G : Finset (Matrix (Fin n) (Fin n) ℝ))
(groupG : (∀ g ∈ G, ∀ h ∈ G, g * h ∈ G) ∧ 1 ∈ G ∧ (∀ g ∈ G, ∃ h ∈ G, g * h = 1))
(hG : ∑ M ∈ G, Matrix.trace M = 0)
: (∑ M ∈ G, M = 0) := by
  classical
  let S := ∑ M ∈ G, M
  have hcard : (G.card : ℝ) ≠ 0 := by
    exact_mod_cast (Finset.card_pos.mpr ⟨1, groupG.2.1⟩).ne'
  -- Left multiplication permutes the summands, so the average is idempotent.
  have hfix (g) (hg : g ∈ G) : g * S = S := by
    obtain ⟨h, hh, hgh⟩ := groupG.2.2 g hg
    have hhg := mul_eq_one_comm.mp hgh
    dsimp only [S]
    rw [Finset.mul_sum]
    exact Finset.sum_bij' (fun M _ => g * M) (fun M _ => h * M)
      (fun M hM => groupG.1 g hg M hM) (fun M hM => groupG.1 h hh M hM)
      (fun M _ => by simp only [← mul_assoc, hhg, one_mul])
      (fun M _ => by simp only [← mul_assoc, hgh, one_mul]) (fun _ _ => rfl)
  have hS : S * S = (G.card : ℝ) • S := by
    conv => lhs; lhs; unfold S
    rw [Finset.sum_mul, Finset.sum_congr rfl hfix, Finset.sum_const, Nat.cast_smul_eq_nsmul]
  let P := (G.card : ℝ)⁻¹ • S
  have hP : IsIdempotentElem P := by
    change P * P = P
    dsimp only [P]
    rw [smul_mul_assoc, mul_smul_comm, hS, inv_smul_smul₀ hcard]
  -- Its trace is the dimension of the invariant subspace.
  have hproj : IsIdempotentElem P.toLin' := hP.map Matrix.toLinAlgEquiv'
  have htr := ((LinearMap.isProj_range_iff_isIdempotentElem _).mpr hproj).trace
  rw [Matrix.trace_toLin'_eq, show P.trace = 0 by
    simp only [P, S, Matrix.trace_smul, Matrix.trace_sum, hG, smul_zero]] at htr
  have hrank : Module.finrank ℝ (LinearMap.range P.toLin') = 0 := by
    exact_mod_cast htr.symm
  have hzero := LinearMap.range_eq_bot.mp (Submodule.finrank_eq_zero.mp hrank)
  have hPzero : P = 0 := Matrix.toLin'.injective (hzero.trans (map_zero _).symm)
  exact (smul_eq_zero.mp hPzero).resolve_left (inv_ne_zero hcard)
