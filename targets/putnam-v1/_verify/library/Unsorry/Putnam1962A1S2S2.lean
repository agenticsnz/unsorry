import Mathlib

private def sideCross (d e p : ℝ × ℝ) : ℝ :=
  (p.1 - d.1) * (e.2 - d.2) - (p.2 - d.2) * (e.1 - d.1)

private lemma mem_line_of_sideCross_zero {d e p : ℝ × ℝ} (hde : d ≠ e)
    (h0 : sideCross d e p = 0) :
    p ∈ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) := by
  have hd_pos : 0 < (e.1 - d.1) ^ 2 + (e.2 - d.2) ^ 2 := by
    by_contra h
    push_neg at h
    apply hde
    ext <;> nlinarith [sq_nonneg (e.1 - d.1), sq_nonneg (e.2 - d.2)]
  let t : ℝ := ((p.1 - d.1) * (e.1 - d.1) + (p.2 - d.2) * (e.2 - d.2)) /
    ((e.1 - d.1) ^ 2 + (e.2 - d.2) ^ 2)
  have hp : p = t • (e -ᵥ d) +ᵥ d := by
    simp only [vsub_eq_sub, vadd_eq_add]
    simp only [sideCross] at h0
    ext
    · simp only [Prod.fst_add, Prod.smul_fst, Prod.fst_sub, smul_eq_mul, t]
      field_simp [hd_pos.ne']
      linear_combination (e.2 - d.2) * h0
    · simp only [Prod.snd_add, Prod.smul_snd, Prod.snd_sub, smul_eq_mul, t]
      field_simp [hd_pos.ne']
      linear_combination -(e.1 - d.1) * h0
  rw [hp]
  have hd_mem : d ∈ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) := subset_affineSpan ℝ _ (by simp)
  have he_mem : e ∈ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) := subset_affineSpan ℝ _ (by simp)
  exact AffineSubspace.smul_vsub_vadd_mem _ t he_mem hd_mem hd_mem

private lemma sSameSide_of_mul_pos {d e x y : ℝ × ℝ} (hde : d ≠ e)
    (hx : x ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)))
    (hy : y ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)))
    (hpos : 0 < sideCross d e x * sideCross d e y) :
    (affineSpan ℝ ({d, e} : Set (ℝ × ℝ))).SSameSide x y := by
  have hfx_ne : sideCross d e x ≠ 0 := fun h => hx (mem_line_of_sideCross_zero hde h)
  have hratio_pos : 0 < sideCross d e y / sideCross d e x := by
    rw [div_pos_iff]
    rcases mul_pos_iff.mp hpos with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact Or.inl ⟨h2, h1⟩
    · exact Or.inr ⟨h2, h1⟩
  let r : ℝ := sideCross d e y / sideCross d e x
  let p₂ : ℝ × ℝ := y - r • (x - d)
  have hp₂_zero : sideCross d e p₂ = 0 := by
    have hlin : sideCross d e p₂ = sideCross d e y - r * sideCross d e x := by
      simp only [sideCross, p₂, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      ring
    rw [hlin]
    simp only [r]
    rw [div_mul_cancel₀ _ hfx_ne, sub_self]
  have hp₂_mem : p₂ ∈ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) :=
    mem_line_of_sideCross_zero hde hp₂_zero
  have hd_mem : d ∈ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) :=
    subset_affineSpan ℝ _ (by simp)
  refine ⟨⟨d, hd_mem, p₂, hp₂_mem, ?_⟩, hx, hy⟩
  right; right
  refine ⟨r, 1, hratio_pos, one_pos, ?_⟩
  simp only [vsub_eq_sub, one_smul, p₂]
  abel

theorem two_of_three_sameSide (a b c d e : ℝ × ℝ) (hde : d ≠ e)
    (ha : a ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)))
    (hb : b ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)))
    (hc : c ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ))) :
    (affineSpan ℝ ({d, e} : Set (ℝ × ℝ))).SSameSide a b ∨
    (affineSpan ℝ ({d, e} : Set (ℝ × ℝ))).SSameSide a c ∨
    (affineSpan ℝ ({d, e} : Set (ℝ × ℝ))).SSameSide b c := by
  have hfa : sideCross d e a ≠ 0 := fun h => ha (mem_line_of_sideCross_zero hde h)
  have hfb : sideCross d e b ≠ 0 := fun h => hb (mem_line_of_sideCross_zero hde h)
  have hfc : sideCross d e c ≠ 0 := fun h => hc (mem_line_of_sideCross_zero hde h)
  rcases lt_or_gt_of_ne hfa with ha_neg | ha_pos
  · rcases lt_or_gt_of_ne hfb with hb_neg | hb_pos
    · exact Or.inl (sSameSide_of_mul_pos hde ha hb (mul_pos_of_neg_of_neg ha_neg hb_neg))
    · rcases lt_or_gt_of_ne hfc with hc_neg | hc_pos
      · exact Or.inr (Or.inl (sSameSide_of_mul_pos hde ha hc (mul_pos_of_neg_of_neg ha_neg hc_neg)))
      · exact Or.inr (Or.inr (sSameSide_of_mul_pos hde hb hc (mul_pos hb_pos hc_pos)))
  · rcases lt_or_gt_of_ne hfb with hb_neg | hb_pos
    · rcases lt_or_gt_of_ne hfc with hc_neg | hc_pos
      · exact Or.inr (Or.inr (sSameSide_of_mul_pos hde hb hc (mul_pos_of_neg_of_neg hb_neg hc_neg)))
      · exact Or.inr (Or.inl (sSameSide_of_mul_pos hde ha hc (mul_pos ha_pos hc_pos)))
    · exact Or.inl (sSameSide_of_mul_pos hde ha hb (mul_pos ha_pos hb_pos))
