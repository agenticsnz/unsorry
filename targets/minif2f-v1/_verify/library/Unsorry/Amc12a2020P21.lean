import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2020_p21 (S : Finset ℕ)
  (h₀ : ∀ n : ℕ, n ∈ S ↔ 5 ∣ n ∧ Nat.lcm 5! n = 5 * Nat.gcd 10! n) : S.card = 48 := by
  have cop_of_dvd : ∀ {u v x y : ℕ}, u ∣ x → v ∣ y → Nat.gcd x y = 1 → Nat.Coprime u v := by
    intro u v x y hu hv hxy
    unfold Nat.Coprime
    have h1 : Nat.gcd u v ∣ Nat.gcd x y :=
      Nat.dvd_gcd (dvd_trans (Nat.gcd_dvd_left u v) hu) (dvd_trans (Nat.gcd_dvd_right u v) hv)
    rw [hxy] at h1
    exact Nat.dvd_one.mp h1
  have dvd_mul_split : ∀ {r x y : ℕ}, r ∣ x * y → Nat.gcd x y = 1 →
      r = Nat.gcd r x * Nat.gcd r y := by
    intro r x y hr hxy
    have h12 : Nat.gcd r x * Nat.gcd r y ∣ r :=
      (cop_of_dvd (Nat.gcd_dvd_right r x) (Nat.gcd_dvd_right r y) hxy).mul_dvd_of_dvd_of_dvd
        (Nat.gcd_dvd_left r x) (Nat.gcd_dvd_left r y)
    have hr1 : r ∣ Nat.gcd r x * y := by
      rw [← Nat.gcd_mul_right]
      exact Nat.dvd_gcd (dvd_mul_right r y) hr
    have hr2 : r ∣ Nat.gcd r x * Nat.gcd r y := by
      rw [← Nat.gcd_mul_left]
      exact Nat.dvd_gcd (dvd_mul_left r (Nat.gcd r x)) hr1
    exact Nat.dvd_antisymm hr2 h12
  have h5f : (5 : ℕ)! = 120 := by decide
  have h10f : (10 : ℕ)! = 3628800 := by decide
  have hS_char : ∀ n : ℕ, n ∈ S ↔ ∃ r : ℕ, r ∣ 6048 ∧ n = 3000 * r := by
    intro n
    rw [h₀ n, h5f, h10f]
    constructor
    · rintro ⟨h5n, heq⟩
      have hn_ne : n ≠ 0 := by
        intro hzero
        rw [hzero, Nat.lcm_zero_right, Nat.gcd_zero_right] at heq
        omega
      have h120_dvd_lcm : 120 ∣ 5 * Nat.gcd 3628800 n := heq ▸ Nat.dvd_lcm_left 120 n
      have h24_dvd_gcd : 24 ∣ Nat.gcd 3628800 n := by
        rcases h120_dvd_lcm with ⟨k, hk⟩
        exact ⟨k, by omega⟩
      have h24_dvd_n : 24 ∣ n := dvd_trans h24_dvd_gcd (Nat.gcd_dvd_right 3628800 n)
      have h120_dvd_n : 120 ∣ n := by
        change 24 * 5 ∣ n
        exact (by decide : Nat.Coprime 24 5).mul_dvd_of_dvd_of_dvd h24_dvd_n h5n
      have hlcm_eq : Nat.lcm 120 n = n :=
        Nat.dvd_antisymm (Nat.lcm_dvd h120_dvd_n (dvd_refl n)) (Nat.dvd_lcm_right 120 n)
      set m := Nat.gcd 3628800 n
      have hn_eq : n = 5 * m := hlcm_eq ▸ heq
      have hm_ne : m ≠ 0 := by omega
      rcases Nat.gcd_dvd_left 3628800 n with ⟨q, hq⟩
      change 3628800 = m * q at hq
      have hgcd_eq : m = m * Nat.gcd q 5 := by
        calc m = Nat.gcd 3628800 n := rfl
          _ = Nat.gcd (m * q) (m * 5) := by rw [hq, hn_eq, mul_comm 5 m]
          _ = m * Nat.gcd q 5 := Nat.gcd_mul_left m q 5
      have hcop_q5 : Nat.Coprime q 5 := by
        unfold Nat.Coprime
        exact Nat.eq_of_mul_eq_mul_left (Nat.pos_of_ne_zero hm_ne)
          (hgcd_eq.symm.trans (mul_one m).symm)
      have hcop_25_q : Nat.Coprime 25 q := by
        change Nat.Coprime (5 * 5) q
        exact hcop_q5.symm.mul_left hcop_q5.symm
      have h25_dvd_m : 25 ∣ m :=
        hcop_25_q.dvd_of_dvd_mul_right ⟨145152, hq.symm.trans (by decide : 3628800 = 25 * 145152)⟩
      have h600_dvd_m : 600 ∣ m := by
        change 24 * 25 ∣ m
        exact (by decide : Nat.Coprime 24 25).mul_dvd_of_dvd_of_dvd h24_dvd_gcd h25_dvd_m
      rcases h600_dvd_m with ⟨r, hr⟩
      have hr_dvd : r ∣ 6048 := ⟨q, by
        apply Nat.eq_of_mul_eq_mul_left (by decide : 0 < 600)
        calc 600 * 6048 = 3628800 := by decide
          _ = m * q := hq
          _ = 600 * (r * q) := by rw [hr, mul_assoc]⟩
      exact ⟨r, hr_dvd, by omega⟩
    · rintro ⟨r, hr_dvd, rfl⟩
      refine ⟨⟨600 * r, by omega⟩, ?_⟩
      have hlcm : Nat.lcm 120 (3000 * r) = 3000 * r :=
        Nat.dvd_antisymm (Nat.lcm_dvd ⟨25 * r, by omega⟩ (dvd_refl _)) (Nat.dvd_lcm_right _ _)
      rcases hr_dvd with ⟨q, hq⟩
      have hgcd_q5 : Nat.gcd q 5 = 1 :=
        cop_of_dvd ⟨r, by rw [hq, mul_comm]⟩ (dvd_refl 5) (by decide : Nat.gcd 6048 5 = 1)
      have hgcd : Nat.gcd 3628800 (3000 * r) = 600 * r := by
        calc Nat.gcd 3628800 (3000 * r)
            = Nat.gcd ((600 * r) * q) ((600 * r) * 5) := by
              congr 1
              · calc (3628800 : ℕ) = 600 * 6048 := by decide
                  _ = 600 * (r * q) := by rw [hq]
                  _ = (600 * r) * q := by ring
              · ring
          _ = (600 * r) * Nat.gcd q 5 := Nat.gcd_mul_left (600 * r) q 5
          _ = 600 * r := by rw [hgcd_q5, mul_one]
      rw [hlcm, hgcd]
      omega
  let A : Finset ℕ := {1, 2, 4, 8, 16, 32}
  let B : Finset ℕ := {1, 3, 9, 27}
  let C : Finset ℕ := {1, 7}
  have hA_fwd : ∀ d ∈ Finset.range 33, d ∣ 32 → d ∈ A := by decide
  have hA_bwd : ∀ d ∈ A, d ∣ 32 := by decide
  have hB_fwd : ∀ d ∈ Finset.range 28, d ∣ 27 → d ∈ B := by decide
  have hB_bwd : ∀ d ∈ B, d ∣ 27 := by decide
  have hC_fwd : ∀ d ∈ Finset.range 8, d ∣ 7 → d ∈ C := by decide
  have hC_bwd : ∀ d ∈ C, d ∣ 7 := by decide
  let T : Finset (ℕ × ℕ × ℕ) := A ×ˢ (B ×ˢ C)
  let f : ℕ × ℕ × ℕ → ℕ := fun p => 3000 * (p.1 * (p.2.1 * p.2.2))
  have h6048a : (6048 : ℕ) = 32 * 189 := by decide
  have h6048b : (6048 : ℕ) = 32 * (27 * 7) := by decide
  have h189 : (189 : ℕ) = 27 * 7 := by decide
  have hST : S = T.image f := by
    ext n
    rw [hS_char, Finset.mem_image]
    constructor
    · rintro ⟨r, hr_dvd, hn_eq⟩
      rw [h6048a] at hr_dvd
      let a := Nat.gcd r 32
      let bc := Nat.gcd r 189
      have hr1 : r = a * bc := dvd_mul_split hr_dvd (by decide)
      have ha_dvd : a ∣ 32 := Nat.gcd_dvd_right r 32
      have hbc_dvd : bc ∣ 27 * 7 := by rw [← h189]; exact Nat.gcd_dvd_right r 189
      let b := Nat.gcd bc 27
      let c := Nat.gcd bc 7
      have hbc1 : bc = b * c := dvd_mul_split hbc_dvd (by decide)
      have hb_dvd : b ∣ 27 := Nat.gcd_dvd_right bc 27
      have hc_dvd : c ∣ 7 := Nat.gcd_dvd_right bc 7
      have ha_mem : a ∈ A :=
        hA_fwd a (Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.le_of_dvd (by decide) ha_dvd))) ha_dvd
      have hb_mem : b ∈ B :=
        hB_fwd b (Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.le_of_dvd (by decide) hb_dvd))) hb_dvd
      have hc_mem : c ∈ C :=
        hC_fwd c (Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.le_of_dvd (by decide) hc_dvd))) hc_dvd
      refine ⟨(a, b, c), Finset.mem_product.mpr ⟨ha_mem, Finset.mem_product.mpr ⟨hb_mem, hc_mem⟩⟩, ?_⟩
      dsimp only [f]
      rw [hn_eq, hr1, hbc1]
    · rintro ⟨⟨a, b, c⟩, hp, rfl⟩
      rcases Finset.mem_product.mp hp with ⟨ha_mem, hbc_mem⟩
      rcases Finset.mem_product.mp hbc_mem with ⟨hb_mem, hc_mem⟩
      have hdvd : a * (b * c) ∣ 6048 := by
        rw [h6048b]
        exact mul_dvd_mul (hA_bwd a ha_mem) (mul_dvd_mul (hB_bwd b hb_mem) (hC_bwd c hc_mem))
      exact ⟨a * (b * c), hdvd, rfl⟩
  have hf_inj : Set.InjOn f (T : Set (ℕ × ℕ × ℕ)) := by
    rintro ⟨a₁, b₁, c₁⟩ hp₁ ⟨a₂, b₂, c₂⟩ hp₂ hfeq
    rcases Finset.mem_product.mp (Finset.mem_coe.mp hp₁) with ⟨ha₁, hbc₁⟩
    rcases Finset.mem_product.mp hbc₁ with ⟨hb₁, hc₁⟩
    rcases Finset.mem_product.mp (Finset.mem_coe.mp hp₂) with ⟨ha₂, hbc₂⟩
    rcases Finset.mem_product.mp hbc₂ with ⟨hb₂, hc₂⟩
    have ha₁_d := hA_bwd a₁ ha₁
    have hb₁_d := hB_bwd b₁ hb₁
    have hc₁_d := hC_bwd c₁ hc₁
    have ha₂_d := hA_bwd a₂ ha₂
    have hb₂_d := hB_bwd b₂ hb₂
    have hc₂_d := hC_bwd c₂ hc₂
    have hmul : a₁ * (b₁ * c₁) = a₂ * (b₂ * c₂) :=
      Nat.eq_of_mul_eq_mul_left (by decide : 0 < 3000) hfeq
    have ha₁_dvd_a₂ : a₁ ∣ a₂ :=
      (cop_of_dvd ha₁_d (mul_dvd_mul hb₂_d hc₂_d)
        (by decide : Nat.gcd 32 (27 * 7) = 1)).dvd_of_dvd_mul_right
        ⟨b₁ * c₁, hmul.symm⟩
    have ha₂_dvd_a₁ : a₂ ∣ a₁ :=
      (cop_of_dvd ha₂_d (mul_dvd_mul hb₁_d hc₁_d)
        (by decide : Nat.gcd 32 (27 * 7) = 1)).dvd_of_dvd_mul_right
        ⟨b₂ * c₂, hmul⟩
    have ha_eq : a₁ = a₂ := Nat.dvd_antisymm ha₁_dvd_a₂ ha₂_dvd_a₁
    have ha₁_pos : 0 < a₁ := Nat.pos_of_dvd_of_pos ha₁_d (by decide)
    have hmul_bc : b₁ * c₁ = b₂ * c₂ :=
      Nat.eq_of_mul_eq_mul_left ha₁_pos (by rwa [← ha_eq] at hmul)
    have hb₁_dvd_b₂ : b₁ ∣ b₂ :=
      (cop_of_dvd hb₁_d hc₂_d (by decide : Nat.gcd 27 7 = 1)).dvd_of_dvd_mul_right
        ⟨c₁, hmul_bc.symm⟩
    have hb₂_dvd_b₁ : b₂ ∣ b₁ :=
      (cop_of_dvd hb₂_d hc₁_d (by decide : Nat.gcd 27 7 = 1)).dvd_of_dvd_mul_right
        ⟨c₂, hmul_bc⟩
    have hb_eq : b₁ = b₂ := Nat.dvd_antisymm hb₁_dvd_b₂ hb₂_dvd_b₁
    have hb₁_pos : 0 < b₁ := Nat.pos_of_dvd_of_pos hb₁_d (by decide)
    have hc_eq : c₁ = c₂ :=
      Nat.eq_of_mul_eq_mul_left hb₁_pos (by rwa [← hb_eq] at hmul_bc)
    rw [ha_eq, hb_eq, hc_eq]
  rw [hST, Finset.card_image_of_injOn hf_inj]
  dsimp only [T]
  rw [Finset.card_product, Finset.card_product]
  decide
