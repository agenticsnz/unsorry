import Mathlib

open Matrix Filter Topology Set Nat

private def matA (n : ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j => |(i : ℝ) - (j : ℝ)|

private def matL (n : ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j =>
    if i.1 = 0 then (if j.1 = 0 then 1 else 0)
    else if j.1 = i.1 then 1 else if j.1 + 1 = i.1 then -1 else 0

private noncomputable def matU (n : ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j =>
    if i.1 = 0 then (if j.1 = 0 then 1 else 1 / 2)
    else if i = j then 1 else 0

private noncomputable def matLA (n : ℕ) : Matrix (Fin n) (Fin n) ℝ := matL n * matA n
private noncomputable def matM (n : ℕ) : Matrix (Fin n) (Fin n) ℝ := matLA n * (matL n)ᵀ
private noncomputable def matT (n : ℕ) : Matrix (Fin n) (Fin n) ℝ := matU n * matM n

private lemma matL_det (n : ℕ) : (matL n).det = 1 := by
  have htri : (matL n).BlockTriangular OrderDual.toDual := by
    intro i j hij
    have hlt : i.1 < j.1 := hij
    simp only [matL]
    split_ifs <;> first | rfl | omega
  rw [Matrix.det_of_lowerTriangular (matL n) htri]
  refine Finset.prod_eq_one fun i _ => ?_
  simp only [matL]
  by_cases h0 : i.1 = 0 <;> simp [h0]

private lemma matU_det (n : ℕ) : (matU n).det = 1 := by
  have htri : (matU n).BlockTriangular id := by
    intro i j hij
    have hlt : j.1 < i.1 := hij
    simp only [matU]
    have hi0 : i.1 ≠ 0 := by omega
    have hne : i ≠ j := fun h => by subst h; omega
    simp [hi0, hne]
  rw [Matrix.det_of_upperTriangular htri]
  refine Finset.prod_eq_one fun i _ => ?_
  simp only [matU]
  by_cases h0 : i.1 = 0 <;> simp [h0]

private lemma matLA_apply {n : ℕ} [NeZero n] (i j : Fin n) :
    matLA n i j = if i.1 = 0 then (j : ℝ) else if j.1 < i.1 then 1 else -1 := by
  rw [matLA, Matrix.mul_apply]
  by_cases h0 : i.1 = 0
  · have hsum : ∑ k : Fin n, matL n i k * matA n k j = matL n i 0 * matA n 0 j := by
      refine Finset.sum_eq_single 0 (fun k _ hk => ?_) (fun h => absurd (Finset.mem_univ _) h)
      have hk0 : k.1 ≠ 0 := fun h => hk (Fin.ext h)
      simp only [matL, h0, hk0, ↓reduceIte, zero_mul]
    rw [hsum]
    simp only [matL, matA, h0, Fin.val_zero, ↓reduceIte, one_mul, Nat.cast_zero, zero_sub,
      abs_neg, abs_of_nonneg (Nat.cast_nonneg (α := ℝ) j.1)]
  · let i' : Fin n := ⟨i.1 - 1, by omega⟩
    have hi'_ne : i' ≠ i := fun h => by
      have := congr_arg Fin.val h; simp only [i'] at this; omega
    have hsum : ∑ k : Fin n, matL n i k * matA n k j =
        matL n i i * matA n i j + matL n i i' * matA n i' j := by
      rw [← Finset.sum_subset (Finset.subset_univ ({i, i'} : Finset (Fin n)))]
      · exact Finset.sum_pair hi'_ne.symm
      · intro k _ hk
        simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk
        have hk1 : k.1 ≠ i.1 := fun h => hk.1 (Fin.ext h)
        have hk2 : k.1 + 1 ≠ i.1 := fun h => hk.2 (Fin.ext (by simp only [i']; omega))
        simp only [matL, h0, hk1, hk2, ↓reduceIte, zero_mul]
    rw [hsum]
    have hLii : matL n i i = 1 := by simp only [matL, h0, ↓reduceIte]
    have hLii' : matL n i i' = -1 := by
      have h1 : i'.1 ≠ i.1 := by simp only [i']; omega
      have h2 : i'.1 + 1 = i.1 := by simp only [i']; omega
      simp only [matL, h0, h1, h2, ↓reduceIte]
    rw [hLii, hLii', one_mul, neg_one_mul]
    simp only [h0, ↓reduceIte, matA, i', Nat.cast_sub (by omega : 1 ≤ i.1), Nat.cast_one]
    by_cases hji : j.1 < i.1
    · simp only [hji, ↓reduceIte]
      have hle1 : (j : ℝ) ≤ (i : ℝ) := by exact_mod_cast hji.le
      have hle2 : (j : ℝ) ≤ (i : ℝ) - 1 := by
        have : (j.1 : ℝ) + 1 ≤ (i.1 : ℝ) := by exact_mod_cast hji
        linarith
      rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]; ring
    · simp only [hji, ↓reduceIte]
      have hge1 : (i : ℝ) ≤ (j : ℝ) := by exact_mod_cast Nat.le_of_not_lt hji
      rw [abs_of_nonpos (by linarith), abs_of_nonpos (by linarith)]; ring

private lemma matM_apply {n : ℕ} [NeZero n] (i j : Fin n) :
    matM n i j =
      if i.1 = 0 then (if j.1 = 0 then 0 else 1)
      else if j.1 = 0 then 1 else if i.1 = j.1 then -2 else 0 := by
  rw [matM, Matrix.mul_apply]
  simp_rw [Matrix.transpose_apply]
  by_cases hj0 : j.1 = 0
  · have hsum : ∑ k : Fin n, matLA n i k * matL n j k = matLA n i 0 * matL n j 0 := by
      refine Finset.sum_eq_single 0 (fun k _ hk => ?_) (fun h => absurd (Finset.mem_univ _) h)
      have hk0 : k.1 ≠ 0 := fun h => hk (Fin.ext h)
      simp only [matL, hj0, hk0, ↓reduceIte, mul_zero]
    rw [hsum, matLA_apply]
    have hLj0 : matL n j 0 = 1 := by simp only [matL, hj0, Fin.val_zero, ↓reduceIte]
    rw [hLj0, mul_one]
    by_cases hi0 : i.1 = 0
    · simp only [hi0, hj0, Fin.val_zero, Nat.cast_zero, ↓reduceIte]
    · have hipos : (0 : Fin n).1 < i.1 := by rw [Fin.val_zero]; omega
      simp only [hi0, hj0, hipos, ↓reduceIte]
  · let j' : Fin n := ⟨j.1 - 1, by omega⟩
    have hj'_ne : j' ≠ j := fun h => by
      have := congr_arg Fin.val h; simp only [j'] at this; omega
    have hsum : ∑ k : Fin n, matLA n i k * matL n j k =
        matLA n i j * matL n j j + matLA n i j' * matL n j j' := by
      rw [← Finset.sum_subset (Finset.subset_univ ({j, j'} : Finset (Fin n)))]
      · exact Finset.sum_pair hj'_ne.symm
      · intro k _ hk
        simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk
        have hk1 : k.1 ≠ j.1 := fun h => hk.1 (Fin.ext h)
        have hk2 : k.1 + 1 ≠ j.1 := fun h => hk.2 (Fin.ext (by simp only [j']; omega))
        simp only [matL, hj0, hk1, hk2, ↓reduceIte, mul_zero]
    rw [hsum]
    have hLjj : matL n j j = 1 := by simp only [matL, hj0, ↓reduceIte]
    have hLjj' : matL n j j' = -1 := by
      have h1 : j'.1 ≠ j.1 := by simp only [j']; omega
      have h2 : j'.1 + 1 = j.1 := by simp only [j']; omega
      simp only [matL, hj0, h1, h2, ↓reduceIte]
    rw [hLjj, hLjj', mul_one, mul_neg_one, matLA_apply, matLA_apply]
    by_cases hi0 : i.1 = 0
    · simp only [hi0, hj0, ↓reduceIte, j', Nat.cast_sub (by omega : 1 ≤ j.1), Nat.cast_one]
      ring
    · simp only [hi0, hj0, ↓reduceIte, j']
      by_cases hij : i.1 = j.1
      · have h1 : ¬ (j.1 < j.1) := Nat.lt_irrefl _
        have h2 : j.1 - 1 < j.1 := by omega
        simp only [hij, h1, h2, ↓reduceIte]; ring
      · by_cases hlt : j.1 < i.1
        · have h2 : j.1 - 1 < i.1 := by omega
          simp only [hij, hlt, h2, ↓reduceIte]; ring
        · have h2 : ¬ (j.1 - 1 < i.1) := by omega
          simp only [hij, hlt, h2, ↓reduceIte]; ring

theorem putnam_1969_a2 (D : (n : ℕ) → Matrix (Fin n) (Fin n) ℝ)
    (hD : D = fun (n : ℕ) => fun (i : Fin n) (j : Fin n) => |(i : ℝ) - (j : ℝ)|) :
    ∀ n, n ≥ 2 → (D n).det = (-1) ^ ((n : ℤ) - 1) * ((n : ℤ) - 1) * 2 ^ ((n : ℤ) - 2) := by
  subst hD
  intro n hn
  haveI : NeZero n := ⟨by omega⟩
  have hT_row0_0 : matT n 0 0 = ((n : ℝ) - 1) / 2 := by
    rw [matT, Matrix.mul_apply]
    have hsplit := Finset.add_sum_erase Finset.univ
      (fun k : Fin n => matU n 0 k * matM n k 0) (Finset.mem_univ (0 : Fin n))
    rw [← hsplit]
    dsimp only
    have h0 : matU n 0 0 * matM n 0 0 = 0 := by
      rw [matM_apply]; simp only [Fin.val_zero, ↓reduceIte, mul_zero]
    rw [h0, zero_add]
    have hterm : ∀ k ∈ Finset.univ.erase (0 : Fin n),
        matU n 0 k * matM n k 0 = 1 / 2 := by
      intro k hk
      have hk0 : k.1 ≠ 0 := fun h => (Finset.mem_erase.mp hk).1 (Fin.ext h)
      rw [matM_apply]
      simp only [matU, Fin.val_zero, hk0, ↓reduceIte, mul_one]
    rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ _),
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub (by omega : 1 ≤ n),
      Nat.cast_one]
    ring
  have hT_row0_pos : ∀ j : Fin n, j.1 ≠ 0 → matT n 0 j = 0 := by
    intro j hj0
    rw [matT, Matrix.mul_apply]
    have h0j : (0 : Fin n) ≠ j := fun h => hj0 (congr_arg Fin.val h).symm
    rw [← Finset.sum_subset (Finset.subset_univ ({0, j} : Finset (Fin n)))]
    · rw [Finset.sum_pair h0j, matM_apply, matM_apply]
      simp only [matU, Fin.val_zero, hj0, ↓reduceIte]
      ring
    · intro k _ hk
      simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk
      have hk0 : k.1 ≠ 0 := fun h => hk.1 (Fin.ext h)
      have hkj : k.1 ≠ j.1 := fun h => hk.2 (Fin.ext h)
      rw [matM_apply]
      simp only [hk0, hj0, hkj, ↓reduceIte, mul_zero]
  have hT_row_pos : ∀ i j : Fin n, i.1 ≠ 0 → matT n i j = matM n i j := by
    intro i j hi0
    rw [matT, Matrix.mul_apply]
    have hsum : ∑ k : Fin n, matU n i k * matM n k j = matU n i i * matM n i j := by
      refine Finset.sum_eq_single i (fun k _ hk => ?_) (fun h => absurd (Finset.mem_univ _) h)
      simp only [matU, hi0, hk.symm, ↓reduceIte, zero_mul]
    rw [hsum]
    simp only [matU, hi0, ↓reduceIte, one_mul]
  have hT_tri : (matT n).BlockTriangular OrderDual.toDual := by
    intro i j hij
    have hlt : i.1 < j.1 := hij
    by_cases hi0 : i.1 = 0
    · rw [show i = 0 from Fin.ext hi0]; exact hT_row0_pos j (by omega)
    · rw [hT_row_pos i j hi0, matM_apply]
      simp only [hi0, show j.1 ≠ 0 by omega, show i.1 ≠ j.1 by omega, ↓reduceIte]
  have hdet_eq : (matA n).det = (matT n).det := by
    have : (matT n).det = (matU n).det * ((matL n).det * (matA n).det * (matL n)ᵀ.det) := by
      simp only [matT, matM, matLA, Matrix.det_mul]
    rw [this, matU_det, matL_det, Matrix.det_transpose, matL_det]
    ring
  dsimp only
  rw [show (fun i j : Fin n => |(i : ℝ) - (j : ℝ)|) = matA n from rfl, hdet_eq,
    Matrix.det_of_lowerTriangular (matT n) hT_tri]
  have hsplit := Finset.mul_prod_erase Finset.univ (fun i : Fin n => matT n i i)
    (Finset.mem_univ (0 : Fin n))
  rw [← hsplit]
  dsimp only
  rw [hT_row0_0]
  have hdiag : ∀ i ∈ Finset.univ.erase (0 : Fin n), matT n i i = -2 := by
    intro i hi
    have hi0 : i.1 ≠ 0 := fun h => (Finset.mem_erase.mp hi).1 (Fin.ext h)
    rw [hT_row_pos i i hi0, matM_apply]
    simp only [hi0, ↓reduceIte]
  rw [Finset.prod_congr rfl hdiag, Finset.prod_const,
    Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, Fintype.card_fin]
  have hz1 : (n : ℤ) - 1 = ((n - 1 : ℕ) : ℤ) := by omega
  have hz2 : (n : ℤ) - 2 = ((n - 2 : ℕ) : ℤ) := by omega
  rw [hz1, hz2, zpow_natCast, zpow_natCast]
  have hpow : (-2 : ℝ) ^ (n - 1) = (-1 : ℝ) ^ (n - 1) * (2 : ℝ) ^ (n - 2) * 2 := by
    have hsplit_p : n - 1 = (n - 2) + 1 := by omega
    rw [show (-2 : ℝ) = (-1 : ℝ) * 2 by ring, mul_pow, hsplit_p, pow_succ]
    ring
  rw [hpow]
  push_cast [Nat.cast_sub (by omega : 1 ≤ n)]
  ring
