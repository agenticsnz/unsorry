import Mathlib

private def lexLt (a b : ℝ) (p q : ℝ × ℝ) : Prop :=
  let L := fun x : ℝ × ℝ => a * x.1 + b * x.2
  L p < L q ∨ (L p = L q ∧ (p.1 < q.1 ∨ (p.1 = q.1 ∧ p.2 < q.2)))

private lemma convex_combo_le {x y z u v : ℝ} (hx : x ≤ z) (hy : y ≤ z)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (huv : u + v = 1) :
    u * x + v * y ≤ z := by
  calc u * x + v * y ≤ u * z + v * z :=
        add_le_add (mul_le_mul_of_nonneg_left hx hu) (mul_le_mul_of_nonneg_left hy hv)
    _ = z := by linear_combination z * huv

private lemma convex_combo_eq_imp {x y z u v : ℝ} (hx : x ≤ z) (hy : y ≤ z)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (huv : u + v = 1) (heq : u * x + v * y = z) :
    (u = 0 ∨ x = z) ∧ (v = 0 ∨ y = z) := by
  constructor
  · by_contra h; push_neg at h
    have hup : 0 < u := lt_of_le_of_ne hu (Ne.symm h.1)
    have hlt : x < z := lt_of_le_of_ne hx h.2
    have h1 : u * x < u * z := mul_lt_mul_of_pos_left hlt hup
    have h2 : v * y ≤ v * z := mul_le_mul_of_nonneg_left hy hv
    linarith [show u * z + v * z = z by linear_combination z * huv]
  · by_contra h; push_neg at h
    have hvp : 0 < v := lt_of_le_of_ne hv (Ne.symm h.1)
    have hlt : y < z := lt_of_le_of_ne hy h.2
    have h1 : u * x ≤ u * z := mul_le_mul_of_nonneg_left hx hu
    have h2 : v * y < v * z := mul_lt_mul_of_pos_left hlt hvp
    linarith [show u * z + v * z = z by linear_combination z * huv]

private lemma convex_lexLt (a b : ℝ) (q : ℝ × ℝ) :
    Convex ℝ {p : ℝ × ℝ | lexLt a b p q} := by
  intro x hx y hy u v hu hv huv
  simp only [Set.mem_setOf_eq, lexLt] at hx hy ⊢
  set Lx : ℝ := a * x.1 + b * x.2
  set Ly : ℝ := a * y.1 + b * y.2
  set Lq : ℝ := a * q.1 + b * q.2
  have hLx : Lx ≤ Lq := by rcases hx with h | ⟨h, _⟩ <;> linarith
  have hLy : Ly ≤ Lq := by rcases hy with h | ⟨h, _⟩ <;> linarith
  have hLcomb : a * (u • x + v • y).1 + b * (u • x + v • y).2 = u * Lx + v * Ly := by
    simp only [Lx, Ly, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; ring
  rw [hLcomb]
  have hLle : u * Lx + v * Ly ≤ Lq := convex_combo_le hLx hLy hu hv huv
  rcases lt_or_eq_of_le hLle with hltL | heqL
  · exact Or.inl hltL
  · right; refine ⟨heqL, ?_⟩
    rcases convex_combo_eq_imp hLx hLy hu hv huv heqL with ⟨hx_eq, hy_eq⟩
    simp only [Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
    rcases hx_eq with rfl | hxe
    · have hv1 : v = 1 := by linarith
      subst hv1
      rcases hy with h | ⟨_, hxy⟩
      · linarith
      · simpa using hxy
    · rcases hy_eq with rfl | hye
      · have hu1 : u = 1 := by linarith
        subst hu1
        rcases hx with h | ⟨_, hxy⟩
        · linarith
        · simpa using hxy
      · rcases hx with h | ⟨_, hxy1⟩
        · linarith
        · rcases hy with h | ⟨_, hxy2⟩
          · linarith
          · have h1x : x.1 ≤ q.1 := by rcases hxy1 with h | ⟨h, _⟩ <;> linarith
            have h1y : y.1 ≤ q.1 := by rcases hxy2 with h | ⟨h, _⟩ <;> linarith
            have h1le : u * x.1 + v * y.1 ≤ q.1 := convex_combo_le h1x h1y hu hv huv
            rcases lt_or_eq_of_le h1le with hlt1 | heq1
            · exact Or.inl hlt1
            · right; refine ⟨heq1, ?_⟩
              rcases convex_combo_eq_imp h1x h1y hu hv huv heq1 with ⟨hx1_eq, hy1_eq⟩
              rcases hx1_eq with rfl | hx1
              · have hv1 : v = 1 := by linarith
                subst hv1; simp only [zero_mul, one_mul, zero_add] at heq1 ⊢
                rcases hxy2 with h | ⟨_, h2⟩ <;> linarith
              · rcases hy1_eq with rfl | hy1
                · have hu1 : u = 1 := by linarith
                  subst hu1; simp only [zero_mul, one_mul, add_zero] at heq1 ⊢
                  rcases hxy1 with h | ⟨_, h2⟩ <;> linarith
                · have hx2 : x.2 < q.2 := by rcases hxy1 with h | ⟨_, h2⟩ <;> linarith
                  have hy2 : y.2 < q.2 := by rcases hxy2 with h | ⟨_, h2⟩ <;> linarith
                  rcases eq_or_lt_of_le hu with rfl | hup
                  · have hv1 : v = 1 := by linarith
                    subst hv1; linarith
                  · have h1 : u * x.2 < u * q.2 := mul_lt_mul_of_pos_left hx2 hup
                    have h2 : v * y.2 ≤ v * q.2 := mul_le_mul_of_nonneg_left hy2.le hv
                    linarith [show u * q.2 + v * q.2 = q.2 by linear_combination q.2 * huv]

private lemma exists_lex_max (F : Finset (ℝ × ℝ)) (hF : F.Nonempty) (a b : ℝ) :
    ∃ p ∈ F, (∀ q ∈ F, a * q.1 + b * q.2 ≤ a * p.1 + b * p.2) ∧
      p ∉ convexHull ℝ ((F : Set (ℝ × ℝ)) \ {p}) := by
  classical
  let L := fun x : ℝ × ℝ => a * x.1 + b * x.2
  obtain ⟨p0, hp0, hmax0⟩ := Finset.exists_max_image F L hF
  let F1 := F.filter fun x => L x = L p0
  have hF1 : F1.Nonempty := ⟨p0, Finset.mem_filter.mpr ⟨hp0, rfl⟩⟩
  obtain ⟨p1, hp1, hmax1⟩ := Finset.exists_max_image F1 Prod.fst hF1
  let F2 := F1.filter fun x => x.1 = p1.1
  have hF2 : F2.Nonempty := ⟨p1, Finset.mem_filter.mpr ⟨hp1, rfl⟩⟩
  obtain ⟨p, hp, hmax2⟩ := Finset.exists_max_image F2 Prod.snd hF2
  have hpF1 : p ∈ F1 := (Finset.mem_filter.mp hp).1
  have hp_fst : p.1 = p1.1 := (Finset.mem_filter.mp hp).2
  have hpF : p ∈ F := (Finset.mem_filter.mp hpF1).1
  have hpL : L p = L p0 := (Finset.mem_filter.mp hpF1).2
  refine ⟨p, hpF, fun q hq => by rw [show a * p.1 + b * p.2 = L p from rfl, hpL]; exact hmax0 q hq, ?_⟩
  intro hmem
  have hsub : convexHull ℝ ((F : Set (ℝ × ℝ)) \ {p}) ⊆ {q | lexLt a b q p} := by
    refine convexHull_min ?_ (convex_lexLt a b p)
    rintro q ⟨hqF, hqp⟩
    have hqF' : q ∈ F := Finset.mem_coe.mp hqF
    have hqne : q ≠ p := by simpa using hqp
    have hleL : L q ≤ L p := by rw [hpL]; exact hmax0 q hqF'
    rcases lt_or_eq_of_le hleL with hlt | heqL
    · exact Or.inl hlt
    · right; refine ⟨heqL, ?_⟩
      have hqF1 : q ∈ F1 := Finset.mem_filter.mpr ⟨hqF', heqL.trans hpL⟩
      have hle1 : q.1 ≤ p.1 := by rw [hp_fst]; exact hmax1 q hqF1
      rcases lt_or_eq_of_le hle1 with hlt1 | heq1
      · exact Or.inl hlt1
      · right; refine ⟨heq1, ?_⟩
        have hqF2 : q ∈ F2 := Finset.mem_filter.mpr ⟨hqF1, heq1.trans hp_fst⟩
        have hle2 : q.2 ≤ p.2 := hmax2 q hqF2
        refine lt_of_le_of_ne hle2 fun heq2 => hqne (Prod.ext heq1 heq2)
  have hself : lexLt a b p p := hsub hmem
  simp only [lexLt, lt_self_iff_false, false_or, and_false] at hself

theorem interior_card_le_two (S : Set (ℝ × ℝ)) (hS : S.ncard = 5)
    (hnoncol : ∀ s ⊆ S, s.ncard = 3 → ¬Collinear ℝ s) :
    {t ∈ S | t ∈ convexHull ℝ (S \ {t})}.ncard ≤ 2 := by
  classical
  have hfin : S.Finite := Set.finite_of_ncard_ne_zero (by omega)
  let F : Finset (ℝ × ℝ) := hfin.toFinset
  have hFS : (F : Set (ℝ × ℝ)) = S := hfin.coe_toFinset
  have hFcard : F.card = 5 := by
    rw [← Set.ncard_coe_finset F, hFS, hS]
  have hFne : F.Nonempty := Finset.card_pos.mp (by omega)
  obtain ⟨p1, hp1, hmax1, hext1⟩ := exists_lex_max F hFne 1 0
  obtain ⟨p2, hp2, hmax2, hext2⟩ := exists_lex_max F hFne (-1) 0
  have hp12 : p1 ≠ p2 := by
    rintro rfl
    have hallx : ∀ q ∈ F, q.1 = p1.1 := fun q hq => by
      have h1 := hmax1 q hq
      have h2 := hmax2 q hq
      linarith
    obtain ⟨t, htF, htcard⟩ := Finset.exists_subset_card_eq (show 3 ≤ F.card by omega)
    apply hnoncol (t : Set (ℝ × ℝ)) (by rw [← hFS]; exact Finset.coe_subset.mpr htF)
      (by rw [Set.ncard_coe_finset, htcard])
    rw [collinear_iff_exists_forall_eq_smul_vadd]
    refine ⟨(p1.1, 0), (0, 1), fun q hq => ⟨q.2, ?_⟩⟩
    ext
    · simp [vadd_eq_add, hallx q (htF (Finset.mem_coe.mp hq))]
    · simp [vadd_eq_add]
  let a : ℝ := p2.2 - p1.2
  let b : ℝ := -(p2.1 - p1.1)
  have hLp12 : a * p1.1 + b * p1.2 = a * p2.1 + b * p2.2 := by simp only [a, b]; ring
  have hex_off : ∃ q ∈ F, a * q.1 + b * q.2 ≠ a * p1.1 + b * p1.2 := by
    by_contra hall
    push_neg at hall
    have hrem : ((F.erase p1).erase p2).Nonempty := by
      have : ((F.erase p1).erase p2).card = 3 := by
        rw [Finset.card_erase_of_mem (Finset.mem_erase.mpr ⟨hp12.symm, hp2⟩),
          Finset.card_erase_of_mem hp1, hFcard]
      exact Finset.card_pos.mp (by omega)
    obtain ⟨q, hq⟩ := hrem
    have hq2 : q ≠ p2 := (Finset.mem_erase.mp hq).1
    have hq1 : q ≠ p1 := (Finset.mem_erase.mp (Finset.mem_erase.mp hq).2).1
    have hqF : q ∈ F := (Finset.mem_erase.mp (Finset.mem_erase.mp hq).2).2
    have hsub : ({p1, p2, q} : Set (ℝ × ℝ)) ⊆ S := by
      rw [← hFS]; rintro x (rfl | rfl | rfl) <;> exact Finset.mem_coe.mpr ‹_›
    have hcard3 : ({p1, p2, q} : Set (ℝ × ℝ)).ncard = 3 := by
      have : ({p1, p2, q} : Set (ℝ × ℝ)) = ↑({p1, p2, q} : Finset (ℝ × ℝ)) := by simp
      rw [this, Set.ncard_coe_finset, Finset.card_insert_of_notMem (by simp [hp12, hq1.symm]),
        Finset.card_insert_of_notMem (by simp [hq2.symm]), Finset.card_singleton]
    apply hnoncol _ hsub hcard3
    rw [collinear_iff_exists_forall_eq_smul_vadd]
    refine ⟨p1, p2 - p1, ?_⟩
    have hd_pos : 0 < (p2.1 - p1.1) ^ 2 + (p2.2 - p1.2) ^ 2 := by
      by_contra hd; push_neg at hd
      apply hp12; ext <;> nlinarith [sq_nonneg (p2.1 - p1.1), sq_nonneg (p2.2 - p1.2)]
    intro x hx
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
    rcases hx with rfl | rfl | rfl
    · exact ⟨0, by simp [vadd_eq_add]⟩
    · exact ⟨1, by simp [vadd_eq_add]⟩
    · have hcross : (x.1 - p1.1) * (p2.2 - p1.2) - (x.2 - p1.2) * (p2.1 - p1.1) = 0 := by
        have := hall x hqF; simp only [a, b] at this; linarith
      refine ⟨((x.1 - p1.1) * (p2.1 - p1.1) + (x.2 - p1.2) * (p2.2 - p1.2)) /
        ((p2.1 - p1.1) ^ 2 + (p2.2 - p1.2) ^ 2), ?_⟩
      ext
      · simp only [vadd_eq_add, Prod.fst_add, Prod.smul_fst, Prod.fst_sub, smul_eq_mul]
        field_simp [hd_pos.ne']
        linear_combination (p2.2 - p1.2) * hcross
      · simp only [vadd_eq_add, Prod.snd_add, Prod.smul_snd, Prod.snd_sub, smul_eq_mul]
        field_simp [hd_pos.ne']
        linear_combination -(p2.1 - p1.1) * hcross
  obtain ⟨p3, hp3, hp31, hp32, hext3⟩ :
      ∃ p3 ∈ F, p3 ≠ p1 ∧ p3 ≠ p2 ∧ p3 ∉ convexHull ℝ ((F : Set (ℝ × ℝ)) \ {p3}) := by
    rcases hex_off with ⟨q0, hq0, hq0ne⟩
    rcases lt_or_gt_of_ne hq0ne with hlt | hgt
    · obtain ⟨p3, hp3, hmax3, hext3⟩ := exists_lex_max F hFne (-a) (-b)
      have h3 := hmax3 q0 hq0
      exact ⟨p3, hp3, fun h => by rw [h] at h3; linarith, fun h => by rw [h] at h3; linarith, hext3⟩
    · obtain ⟨p3, hp3, hmax3, hext3⟩ := exists_lex_max F hFne a b
      have h3 := hmax3 q0 hq0
      exact ⟨p3, hp3, fun h => by rw [h] at h3; linarith, fun h => by rw [h] at h3; linarith, hext3⟩
  let I : Finset (ℝ × ℝ) := F.filter fun t => t ∈ convexHull ℝ (S \ {t})
  have hIS : (I : Set (ℝ × ℝ)) = {t ∈ S | t ∈ convexHull ℝ (S \ {t})} := by
    ext t; simp [I, F]
  rw [← hIS, Set.ncard_coe_finset]
  let E : Finset (ℝ × ℝ) := {p1, p2, p3}
  have hEsub : E ⊆ F := by
    intro x hx; simp only [E, Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with rfl | rfl | rfl <;> assumption
  have hEcard : E.card = 3 := by
    simp only [E]
    rw [Finset.card_insert_of_notMem (by simp [hp12, hp31.symm]),
      Finset.card_insert_of_notMem (by simp [hp32.symm]), Finset.card_singleton]
  have hdisj : Disjoint I E := by
    rw [Finset.disjoint_right]
    intro x hx hxi
    have hxc : x ∈ convexHull ℝ (S \ {x}) := (Finset.mem_filter.mp hxi).2
    rw [← hFS] at hxc
    simp only [E, Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with rfl | rfl | rfl
    · exact hext1 hxc
    · exact hext2 hxc
    · exact hext3 hxc
  have hunion : I ∪ E ⊆ F := Finset.union_subset (Finset.filter_subset _ _) hEsub
  have hle := Finset.card_le_card hunion
  rw [Finset.card_union_of_disjoint hdisj, hEcard, hFcard] at hle
  omega
