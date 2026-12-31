import Mathlib

def balanced (S : Set (EuclideanSpace ℝ (Fin 2))) : Prop :=
  ∀ A ∈ S, ∀ B ∈ S, A ≠ B → (∃ C ∈ S, dist A C = dist B C)
def centre_free (S : Set (EuclideanSpace ℝ (Fin 2))) : Prop :=
  ∀ A ∈ S, ∀ B ∈ S, ∀ C ∈ S, A ≠ B → B ≠ C → A ≠ C →
    ¬ (∃ P ∈ S, dist A P = dist B P ∧ dist B P = dist C P)

private noncomputable def unitPt (θ : ℝ) : EuclideanSpace ℝ (Fin 2) :=
  (WithLp.equiv 2 (Fin 2 → ℝ)).symm ![Real.cos θ, Real.sin θ]

private lemma unitPt_apply_zero (θ : ℝ) : unitPt θ 0 = Real.cos θ := rfl

private lemma unitPt_apply_one (θ : ℝ) : unitPt θ 1 = Real.sin θ := rfl

private lemma dist_unitPt_zero (θ : ℝ) : dist (unitPt θ) 0 = 1 := by
  rw [EuclideanSpace.dist_eq, Fin.sum_univ_two]
  have h0 : dist (unitPt θ 0) ((0 : EuclideanSpace ℝ (Fin 2)) 0) ^ 2 = Real.cos θ ^ 2 := by
    rw [unitPt_apply_zero]
    simp
  have h1 : dist (unitPt θ 1) ((0 : EuclideanSpace ℝ (Fin 2)) 1) ^ 2 = Real.sin θ ^ 2 := by
    rw [unitPt_apply_one]
    simp
  rw [h0, h1, Real.cos_sq_add_sin_sq, Real.sqrt_one]

private lemma dist_unitPt_unitPt (α β : ℝ) :
    dist (unitPt α) (unitPt β) = Real.sqrt (2 - 2 * Real.cos (α - β)) := by
  rw [EuclideanSpace.dist_eq, Fin.sum_univ_two]
  congr 1
  have h0 : dist (unitPt α 0) (unitPt β 0) ^ 2 = (Real.cos α - Real.cos β) ^ 2 := by
    rw [unitPt_apply_zero, unitPt_apply_zero, Real.dist_eq, sq_abs]
  have h1 : dist (unitPt α 1) (unitPt β 1) ^ 2 = (Real.sin α - Real.sin β) ^ 2 := by
    rw [unitPt_apply_one, unitPt_apply_one, Real.dist_eq, sq_abs]
  rw [h0, h1, Real.cos_sub]
  linear_combination Real.cos_sq_add_sin_sq α + Real.cos_sq_add_sin_sq β

private lemma dist_unitPt_eq_iff (α β γ δ : ℝ) :
    dist (unitPt α) (unitPt β) = dist (unitPt γ) (unitPt δ) ↔
      Real.cos (α - β) = Real.cos (γ - δ) := by
  rw [dist_unitPt_unitPt, dist_unitPt_unitPt,
    Real.sqrt_inj (by linarith [Real.cos_le_one (α - β)])
      (by linarith [Real.cos_le_one (γ - δ)])]
  constructor <;> intro h <;> linarith

private lemma dist_unitPt_add_pi_div_three (θ : ℝ) :
    dist (unitPt θ) (unitPt (θ + Real.pi / 3)) = 1 := by
  rw [dist_unitPt_unitPt]
  have hsub : θ - (θ + Real.pi / 3) = -(Real.pi / 3) := by ring
  rw [hsub, Real.cos_neg, Real.cos_pi_div_three]
  norm_num

private lemma cos_angle_eq_iff {n : ℕ} (hn : 0 < n) (a b : Fin n)
    (hcos : Real.cos (2 * Real.pi * (a.val : ℝ) / n) =
            Real.cos (2 * Real.pi * (b.val : ℝ) / n)) :
    a = b ∨ a.val + b.val = n := by
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  have hdiv : ∀ x : ℝ, x / (n : ℝ) * n = x := fun x => div_mul_cancel₀ x (ne_of_gt hn_pos)
  have h2pi_ne : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  have ha_lt : (a.val : ℝ) < n := Nat.cast_lt.mpr a.isLt
  have hb_lt : (b.val : ℝ) < n := Nat.cast_lt.mpr b.isLt
  have ha_nn : (0 : ℝ) ≤ a.val := Nat.cast_nonneg _
  have hb_nn : (0 : ℝ) ≤ b.val := Nat.cast_nonneg _
  rcases Real.cos_eq_cos_iff.mp hcos with ⟨k, hk | hk⟩
  · have h1 : 2 * Real.pi * (b.val : ℝ) = 2 * Real.pi * ((k : ℝ) * n + a.val) := by
      have h2 := congrArg (fun x => x * (n : ℝ)) hk
      dsimp only at h2
      rw [hdiv, add_mul, hdiv] at h2
      linarith
    have hmul : (b.val : ℝ) = (k : ℝ) * n + a.val := mul_left_cancel₀ h2pi_ne h1
    have hk0 : k = 0 := by
      by_contra hkne
      rcases Int.lt_or_gt_of_ne hkne with hkneg | hkpos
      · have : (k : ℝ) ≤ -1 := by exact_mod_cast (by omega : k ≤ -1)
        nlinarith
      · have : (1 : ℝ) ≤ k := by exact_mod_cast (by omega : 1 ≤ k)
        nlinarith
    subst hk0
    left
    apply Fin.ext
    have hba : (b.val : ℝ) = a.val := by simpa using hmul
    exact_mod_cast hba.symm
  · have h1 : 2 * Real.pi * ((b.val : ℝ) + a.val) = 2 * Real.pi * ((k : ℝ) * n) := by
      have h2 := congrArg (fun x => x * (n : ℝ)) hk
      dsimp only at h2
      rw [hdiv, sub_mul, hdiv] at h2
      linarith
    have hmul : (b.val : ℝ) + a.val = (k : ℝ) * n := mul_left_cancel₀ h2pi_ne h1
    have hk01 : k = 0 ∨ k = 1 := by
      by_contra hne
      push_neg at hne
      have hcases : k ≤ -1 ∨ 2 ≤ k := by omega
      rcases hcases with hkneg | hk2
      · have : (k : ℝ) ≤ -1 := by exact_mod_cast hkneg
        nlinarith
      · have : (2 : ℝ) ≤ k := by exact_mod_cast hk2
        nlinarith
    rcases hk01 with rfl | rfl
    · left
      apply Fin.ext
      have hba : (b.val : ℝ) + a.val = 0 := by simpa using hmul
      have hba_nat : b.val + a.val = 0 := by exact_mod_cast hba
      omega
    · right
      have hba : (b.val : ℝ) + a.val = n := by simpa using hmul
      have hba_nat : b.val + a.val = n := by exact_mod_cast hba
      omega

private lemma regPt_injective {n : ℕ} (hn : 0 < n) :
    Function.Injective (fun i : Fin n => unitPt (2 * Real.pi * (i.val : ℝ) / n)) := by
  intro a b hab
  have hcos : Real.cos (2 * Real.pi * (a.val : ℝ) / n) =
      Real.cos (2 * Real.pi * (b.val : ℝ) / n) := by
    have h0 := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 0) hab
    simpa [unitPt_apply_zero] using h0
  have hsin : Real.sin (2 * Real.pi * (a.val : ℝ) / n) =
      Real.sin (2 * Real.pi * (b.val : ℝ) / n) := by
    have h1 := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 1) hab
    simpa [unitPt_apply_one] using h1
  rcases cos_angle_eq_iff hn a b hcos with heq | hsum
  · exact heq
  · have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
    have hsum_r : (a.val : ℝ) + (b.val : ℝ) = n := by exact_mod_cast hsum
    have hangle : 2 * Real.pi * (b.val : ℝ) / n = 2 * Real.pi - 2 * Real.pi * (a.val : ℝ) / n := by
      have hb_eq : (b.val : ℝ) = (n : ℝ) - a.val := by linarith
      rw [hb_eq, mul_sub, sub_div, mul_div_cancel_right₀ _ (ne_of_gt hn_pos)]
    rw [hangle, Real.sin_two_pi_sub] at hsin
    have hsin0 : Real.sin (2 * Real.pi * (a.val : ℝ) / n) = 0 := by linarith
    obtain ⟨k, hk⟩ := Real.sin_eq_zero_iff.mp hsin0
    have hpi_ne : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
    have hdiv : ∀ x : ℝ, x / (n : ℝ) * n = x := fun x => div_mul_cancel₀ x (ne_of_gt hn_pos)
    have h1 : Real.pi * ((k : ℝ) * n) = Real.pi * (2 * (a.val : ℝ)) := by
      have h2 := congrArg (fun x => x * (n : ℝ)) hk
      dsimp only at h2
      rw [hdiv] at h2
      linarith
    have hkn : (k : ℝ) * n = 2 * (a.val : ℝ) := mul_left_cancel₀ hpi_ne h1
    have ha_pos : 0 < a.val := by omega
    have ha_lt : a.val < n := a.isLt
    have hk1 : k = 1 := by
      by_contra hkne
      have hcases : k ≤ 0 ∨ 2 ≤ k := by omega
      rcases hcases with hk0 | hk2
      · have hkr : (k : ℝ) ≤ 0 := by exact_mod_cast hk0
        have har : (0 : ℝ) < a.val := Nat.cast_pos.mpr ha_pos
        nlinarith
      · have hkr : (2 : ℝ) ≤ k := by exact_mod_cast hk2
        have har : (a.val : ℝ) < n := Nat.cast_lt.mpr ha_lt
        nlinarith
    subst hk1
    have h2a : (n : ℝ) = 2 * (a.val : ℝ) := by simpa using hkn
    have h2a_nat : n = 2 * a.val := by exact_mod_cast h2a
    apply Fin.ext
    omega

private lemma exists_balanced_centre_free_odd {n : ℕ} (hn3 : n ≥ 3) (hodd : Odd n) :
    ∃ S : Finset (EuclideanSpace ℝ (Fin 2)), balanced (S : Set _) ∧ centre_free (S : Set _) ∧ S.card = n := by
  classical
  have hn : 0 < n := by omega
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  let θ : Fin n → ℝ := fun i => 2 * Real.pi * (i.val : ℝ) / n
  let P : Fin n → EuclideanSpace ℝ (Fin 2) := fun i => unitPt (θ i)
  have hP_inj : Function.Injective P := regPt_injective hn
  let S : Finset (EuclideanSpace ℝ (Fin 2)) := Finset.univ.image P
  refine ⟨S, ?_, ?_, ?_⟩
  · intro A hA B hB _
    obtain ⟨a, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hA)
    obtain ⟨b, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hB)
    obtain ⟨m, hm⟩ := hodd
    by_cases hev : Even (a.val + b.val)
    · obtain ⟨c0, hc0⟩ := hev
      have hc0_lt : c0 < n := by omega
      let c : Fin n := ⟨c0, hc0_lt⟩
      refine ⟨P c, Finset.mem_coe.mpr (Finset.mem_image.mpr ⟨c, Finset.mem_univ c, rfl⟩), ?_⟩
      dsimp only [P]
      rw [dist_unitPt_eq_iff]
      have h2c : (a.val : ℝ) + b.val = 2 * (c.val : ℝ) := by
        exact_mod_cast (by omega : a.val + b.val = 2 * c0)
      have hneg : θ a - θ c = -(θ b - θ c) := by
        dsimp only [θ]
        field_simp [ne_of_gt hn_pos]
        linarith
      rw [hneg, Real.cos_neg]
    · have hsum_odd : (a.val + b.val) % 2 = 1 := by
        rw [Nat.even_iff] at hev
        omega
      by_cases hlt : a.val + b.val < n
      · let c0 := (a.val + b.val + n) / 2
        have hc0_lt : c0 < n := by omega
        let c : Fin n := ⟨c0, hc0_lt⟩
        refine ⟨P c, Finset.mem_coe.mpr (Finset.mem_image.mpr ⟨c, Finset.mem_univ c, rfl⟩), ?_⟩
        dsimp only [P]
        rw [dist_unitPt_eq_iff]
        have h2c : (a.val : ℝ) + b.val + n = 2 * (c.val : ℝ) := by
          exact_mod_cast (by omega : a.val + b.val + n = 2 * c0)
        have hrel : θ a - θ c = -(θ b - θ c) - 2 * Real.pi := by
          dsimp only [θ]
          field_simp [ne_of_gt hn_pos]
          linarith
        rw [hrel, Real.cos_sub_two_pi, Real.cos_neg]
      · let c0 := (a.val + b.val - n) / 2
        have hc0_lt : c0 < n := by omega
        let c : Fin n := ⟨c0, hc0_lt⟩
        refine ⟨P c, Finset.mem_coe.mpr (Finset.mem_image.mpr ⟨c, Finset.mem_univ c, rfl⟩), ?_⟩
        dsimp only [P]
        rw [dist_unitPt_eq_iff]
        have h2c : (a.val : ℝ) + b.val = 2 * (c.val : ℝ) + n := by
          exact_mod_cast (by omega : a.val + b.val = 2 * c0 + n)
        have hrel : θ a - θ c = 2 * Real.pi - (θ b - θ c) := by
          dsimp only [θ]
          field_simp [ne_of_gt hn_pos]
          linarith
        rw [hrel, Real.cos_two_pi_sub]
  · intro A hA B hB C hC hAB hBC hAC
    rintro ⟨Q, hQ, hAQ, hBQ⟩
    obtain ⟨a, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hA)
    obtain ⟨b, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hB)
    obtain ⟨c, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hC)
    obtain ⟨p, _, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp hQ)
    dsimp only [P] at hAQ hBQ
    have hcos_ab : Real.cos (θ a - θ p) = Real.cos (θ b - θ p) := (dist_unitPt_eq_iff _ _ _ _).mp hAQ
    have hcos_bc : Real.cos (θ b - θ p) = Real.cos (θ c - θ p) := (dist_unitPt_eq_iff _ _ _ _).mp hBQ
    have hcos_ac : Real.cos (θ a - θ p) = Real.cos (θ c - θ p) := hcos_ab.trans hcos_bc
    let u : Fin n → Fin n := fun x => ⟨(x.val + n - p.val) % n, Nat.mod_lt _ hn⟩
    have hu_val_ge : ∀ x : Fin n, p.val ≤ x.val → (u x).val = x.val - p.val := by
      intro x hpx
      dsimp only [u]
      have h1 : x.val + n - p.val = (x.val - p.val) + n := by omega
      rw [h1, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
    have hu_val_lt : ∀ x : Fin n, x.val < p.val → (u x).val = x.val + n - p.val := by
      intro x hxp
      dsimp only [u]
      exact Nat.mod_eq_of_lt (by omega)
    have hu_cos : ∀ x : Fin n, Real.cos (θ x - θ p) = Real.cos (θ (u x)) := by
      intro x
      by_cases hpx : p.val ≤ x.val
      · have hval_r : ((u x).val : ℝ) = (x.val : ℝ) - p.val := by
          rw [hu_val_ge x hpx]
          exact Nat.cast_sub hpx
        have hθ : θ x - θ p = θ (u x) := by
          dsimp only [θ]
          rw [hval_r]
          ring
        rw [hθ]
      · have hval_r : ((u x).val : ℝ) = (x.val : ℝ) + n - p.val := by
          rw [hu_val_lt x (by omega)]
          have hle : p.val ≤ x.val + n := by omega
          rw [Nat.cast_sub hle, Nat.cast_add]
        have hθ : θ (u x) = (θ x - θ p) + 2 * Real.pi := by
          dsimp only [θ]
          rw [hval_r]
          field_simp [ne_of_gt hn_pos]
          ring
        rw [hθ, Real.cos_add_two_pi]
    have hu_inj : Function.Injective u := by
      intro x y hxy
      have hval : (u x).val = (u y).val := congrArg Fin.val hxy
      apply Fin.ext
      by_cases hpx : p.val ≤ x.val <;> by_cases hpy : p.val ≤ y.val
      · rw [hu_val_ge x hpx, hu_val_ge y hpy] at hval; omega
      · rw [hu_val_ge x hpx, hu_val_lt y (by omega)] at hval; omega
      · rw [hu_val_lt x (by omega), hu_val_ge y hpy] at hval; omega
      · rw [hu_val_lt x (by omega), hu_val_lt y (by omega)] at hval; omega
    have hab_ne : u a ≠ u b := fun h => hAB (congrArg P (hu_inj h))
    have hac_ne : u a ≠ u c := fun h => hAC (congrArg P (hu_inj h))
    have hbc_ne : u b ≠ u c := fun h => hBC (congrArg P (hu_inj h))
    have hsum_ab : (u a).val + (u b).val = n := by
      have h := cos_angle_eq_iff hn (u a) (u b) (by rw [← hu_cos a, ← hu_cos b]; exact hcos_ab)
      exact h.resolve_left hab_ne
    have hsum_ac : (u a).val + (u c).val = n := by
      have h := cos_angle_eq_iff hn (u a) (u c) (by rw [← hu_cos a, ← hu_cos c]; exact hcos_ac)
      exact h.resolve_left hac_ne
    apply hbc_ne
    apply Fin.ext
    omega
  · rw [Finset.card_image_of_injective _ hP_inj, Finset.card_univ, Fintype.card_fin]

private lemma exists_balanced_even {m : ℕ} (hm : 1 ≤ m) :
    ∃ S : Finset (EuclideanSpace ℝ (Fin 2)), balanced (S : Set _) ∧ S.card = 2 * m + 2 := by
  classical
  have hm_pos : (0 : ℝ) < m := Nat.cast_pos.mpr (by omega)
  let φ : Fin (2 * m + 1) → ℝ := fun k => (k.val : ℝ) * Real.pi / (3 * m)
  let Q : Fin (2 * m + 1) → EuclideanSpace ℝ (Fin 2) := fun k => unitPt (φ k)
  have hφ_mem : ∀ k : Fin (2 * m + 1), φ k ∈ Set.Icc (0 : ℝ) Real.pi := by
    intro k
    have hk_le : (k.val : ℝ) ≤ 2 * m := by exact_mod_cast (by omega : k.val ≤ 2 * m)
    have hpi : 0 < Real.pi := Real.pi_pos
    refine ⟨by positivity, ?_⟩
    dsimp only [φ]
    rw [div_le_iff₀ (by positivity : (0 : ℝ) < 3 * m)]
    nlinarith
  have hQ_inj : Function.Injective Q := by
    intro k₁ k₂ hEq
    have hcos : Real.cos (φ k₁) = Real.cos (φ k₂) := by
      have h0 := congrArg (fun p : EuclideanSpace ℝ (Fin 2) => p 0) hEq
      simpa [Q, unitPt_apply_zero] using h0
    have hφ_eq : φ k₁ = φ k₂ :=
      Real.strictAntiOn_cos.injOn (hφ_mem k₁) (hφ_mem k₂) hcos
    have hk_r : (k₁.val : ℝ) = k₂.val := by
      have h1 : (k₁.val : ℝ) * Real.pi = (k₂.val : ℝ) * Real.pi := by
        have h2 := congrArg (fun x => x * (3 * (m : ℝ))) hφ_eq
        dsimp only [φ] at h2
        rwa [div_mul_cancel₀ _ (by positivity : (3 : ℝ) * m ≠ 0),
          div_mul_cancel₀ _ (by positivity : (3 : ℝ) * m ≠ 0)] at h2
      exact mul_right_cancel₀ (ne_of_gt Real.pi_pos) h1
    apply Fin.ext
    exact_mod_cast hk_r
  let U : Finset (EuclideanSpace ℝ (Fin 2)) := Finset.univ.image Q
  let S : Finset (EuclideanSpace ℝ (Fin 2)) := insert 0 U
  have h0_not : (0 : EuclideanSpace ℝ (Fin 2)) ∉ U := by
    intro h0
    obtain ⟨k, _, hk⟩ := Finset.mem_image.mp h0
    have hd := dist_unitPt_zero (φ k)
    rw [show unitPt (φ k) = 0 from hk, dist_self] at hd
    norm_num at hd
  have hpartner : ∀ k : Fin (2 * m + 1), ∃ k' : Fin (2 * m + 1), dist (Q k) (Q k') = 1 := by
    intro k
    by_cases hkm : k.val ≤ m
    · let k' : Fin (2 * m + 1) := ⟨k.val + m, by omega⟩
      refine ⟨k', ?_⟩
      have hφ' : φ k' = φ k + Real.pi / 3 := by
        dsimp only [φ, k']
        push_cast
        field_simp [ne_of_gt hm_pos]
      change dist (unitPt (φ k)) (unitPt (φ k')) = 1
      rw [hφ', dist_unitPt_add_pi_div_three]
    · let k' : Fin (2 * m + 1) := ⟨k.val - m, by omega⟩
      refine ⟨k', ?_⟩
      have hφ' : φ k = φ k' + Real.pi / 3 := by
        dsimp only [φ, k']
        have hsub : ((k.val - m : ℕ) : ℝ) = (k.val : ℝ) - m := Nat.cast_sub (by omega)
        rw [hsub]
        field_simp [ne_of_gt hm_pos]
        ring
      change dist (unitPt (φ k)) (unitPt (φ k')) = 1
      rw [dist_comm, hφ', dist_unitPt_add_pi_div_three]
  refine ⟨S, ?_, ?_⟩
  · intro A hA B hB hAB
    rcases Finset.mem_insert.mp (Finset.mem_coe.mp hA) with rfl | hAU
    · rcases Finset.mem_insert.mp (Finset.mem_coe.mp hB) with rfl | hBU
      · exact absurd rfl hAB
      · obtain ⟨k, _, rfl⟩ := Finset.mem_image.mp hBU
        obtain ⟨k', hk'⟩ := hpartner k
        refine ⟨Q k', Finset.mem_coe.mpr (Finset.mem_insert_of_mem
          (Finset.mem_image.mpr ⟨k', Finset.mem_univ k', rfl⟩)), ?_⟩
        rw [dist_comm (0 : EuclideanSpace ℝ (Fin 2)), hk']
        dsimp only [Q]
        exact dist_unitPt_zero (φ k')
    · rcases Finset.mem_insert.mp (Finset.mem_coe.mp hB) with rfl | hBU
      · obtain ⟨k, _, rfl⟩ := Finset.mem_image.mp hAU
        obtain ⟨k', hk'⟩ := hpartner k
        refine ⟨Q k', Finset.mem_coe.mpr (Finset.mem_insert_of_mem
          (Finset.mem_image.mpr ⟨k', Finset.mem_univ k', rfl⟩)), ?_⟩
        rw [hk', dist_comm (0 : EuclideanSpace ℝ (Fin 2))]
        dsimp only [Q]
        exact (dist_unitPt_zero (φ k')).symm
      · obtain ⟨k₁, _, rfl⟩ := Finset.mem_image.mp hAU
        obtain ⟨k₂, _, rfl⟩ := Finset.mem_image.mp hBU
        refine ⟨0, Finset.mem_coe.mpr (Finset.mem_insert_self 0 U), ?_⟩
        dsimp only [Q]
        rw [dist_unitPt_zero, dist_unitPt_zero]
  · rw [Finset.card_insert_of_notMem h0_not, Finset.card_image_of_injective _ hQ_inj,
      Finset.card_univ, Fintype.card_fin]

private lemma even_card_of_invol {α : Type*} [DecidableEq α] :
    ∀ (n : ℕ) (U : Finset α) (f : α → α), U.card = n →
      (∀ x ∈ U, f x ∈ U) → (∀ x ∈ U, f x ≠ x) → (∀ x ∈ U, f (f x) = x) → Even n := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro U f hcard hmem hne hinv
    rcases U.eq_empty_or_nonempty with rfl | ⟨a, ha⟩
    · simp only [Finset.card_empty] at hcard
      subst hcard
      exact ⟨0, rfl⟩
    · have hfa_mem : f a ∈ U := hmem a ha
      have hfa_ne : f a ≠ a := hne a ha
      have hfa_erase : f a ∈ U.erase a := Finset.mem_erase.mpr ⟨hfa_ne, hfa_mem⟩
      let U' := (U.erase a).erase (f a)
      have hcard' : U'.card + 2 = n := by
        have h1 : (U.erase a).card + 1 = U.card := by
          rw [Finset.card_erase_of_mem ha]
          have hpos : 0 < U.card := Finset.card_pos.mpr ⟨a, ha⟩
          omega
        have h2 : U'.card + 1 = (U.erase a).card := by
          rw [Finset.card_erase_of_mem hfa_erase]
          have hpos : 0 < (U.erase a).card := Finset.card_pos.mpr ⟨f a, hfa_erase⟩
          omega
        omega
      have hmem' : ∀ x ∈ U', f x ∈ U' := by
        intro x hx
        rcases Finset.mem_erase.mp hx with ⟨hx_ne_fa, hx1⟩
        rcases Finset.mem_erase.mp hx1 with ⟨hx_ne_a, hxU⟩
        refine Finset.mem_erase.mpr ⟨?_, Finset.mem_erase.mpr ⟨?_, hmem x hxU⟩⟩
        · intro hfx
          apply hx_ne_a
          calc x = f (f x) := (hinv x hxU).symm
            _ = f (f a) := by rw [hfx]
            _ = a := hinv a ha
        · intro hfx
          apply hx_ne_fa
          calc x = f (f x) := (hinv x hxU).symm
            _ = f a := by rw [hfx]
      have hsub : U' ⊆ U := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
      have hev' : Even U'.card :=
        ih U'.card (by omega) U' f rfl hmem' (fun x hx => hne x (hsub hx))
          (fun x hx => hinv x (hsub hx))
      obtain ⟨t, ht⟩ := hev'
      exact ⟨t + 1, by omega⟩

private lemma odd_of_balanced_centre_free {S : Finset (EuclideanSpace ℝ (Fin 2))}
    (hn3 : S.card ≥ 3) (hbal : balanced (S : Set _)) (hcf : centre_free (S : Set _)) :
    Odd S.card := by
  classical
  let mates : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) →
      Finset (EuclideanSpace ℝ (Fin 2)) :=
    fun C A => (S.erase C).filter (fun B => B ≠ A ∧ dist A C = dist B C)
  have hmates_le : ∀ C ∈ S, ∀ A ∈ S.erase C, (mates C A).card ≤ 1 := by
    intro C hC A hA
    apply Finset.card_le_one.mpr
    intro B₁ hB₁ B₂ hB₂
    by_contra hB12
    rcases Finset.mem_filter.mp hB₁ with ⟨hB₁_e, hB₁_ne, hB₁_d⟩
    rcases Finset.mem_filter.mp hB₂ with ⟨hB₂_e, hB₂_ne, hB₂_d⟩
    have hAS : A ∈ (S : Set _) := Finset.mem_coe.mpr (Finset.mem_erase.mp hA).2
    have hB₁S : B₁ ∈ (S : Set _) := Finset.mem_coe.mpr (Finset.mem_erase.mp hB₁_e).2
    have hB₂S : B₂ ∈ (S : Set _) := Finset.mem_coe.mpr (Finset.mem_erase.mp hB₂_e).2
    exact hcf A hAS B₁ hB₁S B₂ hB₂S hB₁_ne.symm hB12 hB₂_ne.symm
      ⟨C, Finset.mem_coe.mpr hC, hB₁_d, hB₁_d.symm.trans hB₂_d⟩
  let Q := (S ×ˢ (S ×ˢ S)).filter (fun t => t.2.1 ≠ t.2.2 ∧ dist t.2.1 t.1 = dist t.2.2 t.1)
  have hQ_upper : Q.card = ∑ C ∈ S, ∑ A ∈ S.erase C, (mates C A).card := by
    rw [Finset.card_filter, Finset.sum_product]
    refine Finset.sum_congr rfl fun C hC => ?_
    rw [Finset.sum_product, ← Finset.add_sum_erase _ _ hC]
    have hzero : (∑ B ∈ S, if C ≠ B ∧ dist C C = dist B C then 1 else 0) = 0 := by
      refine Finset.sum_eq_zero fun B _ => ?_
      rw [if_neg]
      rintro ⟨hCB, hd⟩
      rw [dist_self] at hd
      exact hCB (dist_eq_zero.mp hd.symm).symm
    rw [hzero, zero_add]
    refine Finset.sum_congr rfl fun A hA => ?_
    have hAC : A ≠ C := (Finset.mem_erase.mp hA).1
    rw [← Finset.add_sum_erase _ _ hC]
    have hzero2 : (if A ≠ C ∧ dist A C = dist C C then 1 else 0) = 0 := by
      rw [if_neg]
      rintro ⟨_, hd⟩
      rw [dist_self] at hd
      exact hAC (dist_eq_zero.mp hd)
    rw [hzero2, zero_add]
    rw [Finset.card_filter]
    refine Finset.sum_congr rfl fun B _ => ?_
    by_cases hAB : A = B
    · simp [hAB]
    · simp [hAB, Ne.symm hAB]
  have hQ_lower : S.card * (S.card - 1) ≤ Q.card := by
    have hQ_swap : Q.card = ∑ A ∈ S, ∑ B ∈ S, ∑ C ∈ S,
        if A ≠ B ∧ dist A C = dist B C then 1 else 0 := by
      rw [Finset.card_filter, Finset.sum_product]
      simp_rw [Finset.sum_product]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun A _ => ?_
      exact Finset.sum_comm
    rw [hQ_swap]
    have hsum1 : S.card * (S.card - 1) = ∑ A ∈ S, ∑ _B ∈ S.erase A, 1 := by
      calc S.card * (S.card - 1) = ∑ _A ∈ S, (S.card - 1) := by rw [Finset.sum_const, smul_eq_mul]
        _ = ∑ A ∈ S, (S.erase A).card := Finset.sum_congr rfl fun A hA => (Finset.card_erase_of_mem hA).symm
        _ = ∑ A ∈ S, ∑ _B ∈ S.erase A, 1 := by simp
    rw [hsum1]
    refine Finset.sum_le_sum fun A hA => ?_
    rw [← Finset.add_sum_erase _ _ hA]
    refine le_trans ?_ (Nat.le_add_left _ _)
    refine Finset.sum_le_sum fun B hB => ?_
    have hBA : B ≠ A := (Finset.mem_erase.mp hB).1
    have hBS : B ∈ S := (Finset.mem_erase.mp hB).2
    obtain ⟨C, hCS, hdist⟩ := hbal A (Finset.mem_coe.mpr hA) B (Finset.mem_coe.mpr hBS) hBA.symm
    have h1 : (if A ≠ B ∧ dist A C = dist B C then 1 else 0) = 1 :=
      if_pos ⟨hBA.symm, hdist⟩
    calc (1 : ℕ) = (if A ≠ B ∧ dist A C = dist B C then 1 else 0) := h1.symm
      _ ≤ ∑ C' ∈ S, if A ≠ B ∧ dist A C' = dist B C' then 1 else 0 :=
          Finset.single_le_sum (f := fun C' => if A ≠ B ∧ dist A C' = dist B C' then 1 else 0)
            (fun _ _ => Nat.zero_le _) (Finset.mem_coe.mp hCS)
  have hsum_le : (∑ C ∈ S, ∑ A ∈ S.erase C, (mates C A).card) ≤
      ∑ C ∈ S, ∑ _A ∈ S.erase C, 1 :=
    Finset.sum_le_sum fun C hC => Finset.sum_le_sum fun A hA => hmates_le C hC A hA
  have hsum_one : (∑ C ∈ S, ∑ _A ∈ S.erase C, 1) = S.card * (S.card - 1) := by
    calc (∑ C ∈ S, ∑ _A ∈ S.erase C, 1)
        = ∑ C ∈ S, (S.erase C).card := by simp
      _ = ∑ _C ∈ S, (S.card - 1) := Finset.sum_congr rfl fun C hC => Finset.card_erase_of_mem hC
      _ = S.card * (S.card - 1) := by rw [Finset.sum_const, smul_eq_mul]
  have hsum_eq : (∑ C ∈ S, ∑ A ∈ S.erase C, (mates C A).card) =
      ∑ C ∈ S, ∑ _A ∈ S.erase C, 1 := by
    omega
  have hall_eq_outer := (Finset.sum_eq_sum_iff_of_le
    (fun C hC => Finset.sum_le_sum fun A hA => hmates_le C hC A hA)).mp hsum_eq
  obtain ⟨C₀, hC₀⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
  have hall_eq : ∀ A ∈ S.erase C₀, (mates C₀ A).card = 1 :=
    (Finset.sum_eq_sum_iff_of_le (fun A hA => hmates_le C₀ hC₀ A hA)).mp (hall_eq_outer C₀ hC₀)
  let U := S.erase C₀
  have hhex : ∀ A ∈ U, ∃ B, B ∈ mates C₀ A := fun A hA =>
    Finset.card_pos.mp (by rw [hall_eq A hA]; omega)
  let f : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) :=
    fun A => if h : A ∈ U then Classical.choose (hhex A h) else A
  have hf_mem_mates : ∀ A ∈ U, f A ∈ mates C₀ A := by
    intro A hA
    dsimp only [f]
    rw [dif_pos hA]
    exact Classical.choose_spec (hhex A hA)
  have heven_U : Even U.card := by
    refine even_card_of_invol U.card U f rfl ?_ ?_ ?_
    · intro A hA
      exact (Finset.mem_filter.mp (hf_mem_mates A hA)).1
    · intro A hA
      exact (Finset.mem_filter.mp (hf_mem_mates A hA)).2.1
    · intro A hA
      have hfA_U : f A ∈ U := (Finset.mem_filter.mp (hf_mem_mates A hA)).1
      have hfA_ne : f A ≠ A := (Finset.mem_filter.mp (hf_mem_mates A hA)).2.1
      have hfA_d : dist A C₀ = dist (f A) C₀ := (Finset.mem_filter.mp (hf_mem_mates A hA)).2.2
      have hA_in : A ∈ mates C₀ (f A) :=
        Finset.mem_filter.mpr ⟨hA, hfA_ne.symm, hfA_d.symm⟩
      have hffA_in : f (f A) ∈ mates C₀ (f A) := hf_mem_mates (f A) hfA_U
      exact Finset.card_le_one.mp (le_of_eq (hall_eq (f A) hfA_U)) (f (f A)) hffA_in A hA_in
  have hU_card : U.card = S.card - 1 := Finset.card_erase_of_mem hC₀
  rw [hU_card] at heven_U
  obtain ⟨t, ht⟩ := heven_U
  exact ⟨t, by omega⟩

theorem imo_2015_p1 : (∀ n ≥ 3, ∃ (S : Finset (EuclideanSpace ℝ (Fin 2))), balanced S ∧ S.card = n) ∧
    {n | n ≥ 3 ∧ (∃ (S : Finset (EuclideanSpace ℝ (Fin 2))), balanced S ∧ centre_free S ∧ S.card = n)} =
    (({n | n ≥ 3 ∧ Odd n}) : Set ℕ ) := by
  constructor
  · intro n hn
    rcases Nat.even_or_odd n with ⟨m, hm⟩ | hodd
    · have hm' : 1 ≤ m - 1 := by omega
      obtain ⟨S, hbal, hcard⟩ := exists_balanced_even hm'
      exact ⟨S, hbal, by omega⟩
    · obtain ⟨S, hbal, _, hcard⟩ := exists_balanced_centre_free_odd hn hodd
      exact ⟨S, hbal, hcard⟩
  · ext n
    simp only [Set.mem_setOf_eq]
    constructor
    · rintro ⟨hn3, S, hbal, hcf, hcard⟩
      refine ⟨hn3, ?_⟩
      rw [← hcard]
      exact odd_of_balanced_centre_free (by omega) hbal hcf
    · rintro ⟨hn3, hodd⟩
      exact ⟨hn3, exists_balanced_centre_free_odd hn3 hodd⟩
