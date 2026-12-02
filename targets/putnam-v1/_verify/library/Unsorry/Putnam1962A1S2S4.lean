import Mathlib.Analysis.Convex.Join
import Mathlib.Analysis.Convex.Side

/-- If two vertices are strictly on one side of a line, their triangle meets that
line only at its third vertex when that vertex lies on the line. -/
theorem interior_not_mem_hull_sameSide (a b d e : ℝ × ℝ) (hde : d ≠ e)
    (hsep : (affineSpan ℝ ({d, e} : Set (ℝ × ℝ))).SSameSide a b) :
    d ∉ convexHull ℝ ({a, b, e} : Set (ℝ × ℝ)) := by
  let L := affineSpan ℝ ({d, e} : Set (ℝ × ℝ))
  have hd : d ∈ L := subset_affineSpan ℝ _ (by simp)
  have he : e ∈ L := subset_affineSpan ℝ _ (by simp)
  intro h
  rw [← convexJoin_segment_singleton, mem_convexJoin] at h
  obtain ⟨p, hp, q, hq, hseg⟩ := h
  have hqe : q = e := hq
  subst q
  have hp_off : p ∉ L := fun hpL =>
    hsep.not_wOppSide (AffineSubspace.wOppSide_iff_exists_wbtw.mpr
      ⟨p, hpL, mem_segment_iff_wbtw.mp hp⟩)
  rw [segment_symm ℝ p e, segment_eq_image_lineMap] at hseg
  obtain ⟨t, ht, hv⟩ := hseg
  rcases ht.1.eq_or_lt with hzero | hpos
  · exact hde (by simpa [← hzero] using hv.symm)
  · have hs := AffineSubspace.sSameSide_lineMap_left he hp_off hpos
    rw [hv] at hs
    exact hs.left_notMem hd
