import Mathlib

open Topology Filter Polynomial
abbrev putnam_1963_b2_solution : Prop := True

theorem putnam_1963_b2 (S : Set ℝ)
(hS : S = {2 ^ m * 3 ^ n | (m : ℤ) (n : ℤ)})
: closure S ⊇ Set.Ioi (0 : ℝ) ↔ putnam_1963_b2_solution := by
  simp only [putnam_1963_b2_solution, iff_true]
  have hexp_int : ∀ (z : ℤ) (x : ℝ), Real.exp ((z : ℝ) * x) = (Real.exp x) ^ z := by
    intro z x
    rw [mul_comm, Real.exp_mul, Real.rpow_intCast]
  let G : AddSubgroup ℝ := AddSubgroup.zmultiples (Real.log 2) ⊔ AddSubgroup.zmultiples (Real.log 3)
  have hG_exp : Real.exp '' (G : Set ℝ) ⊆ S := by
    rintro _ ⟨x, hx, rfl⟩
    rw [SetLike.mem_coe, AddSubgroup.mem_sup] at hx
    obtain ⟨u, hu, v, hv, rfl⟩ := hx
    rw [AddSubgroup.mem_zmultiples_iff] at hu hv
    obtain ⟨m, rfl⟩ := hu
    obtain ⟨n, rfl⟩ := hv
    rw [hS]
    refine ⟨m, n, ?_⟩
    rw [Real.exp_add, zsmul_eq_mul, zsmul_eq_mul, hexp_int, hexp_int,
      Real.exp_log (by norm_num : (0 : ℝ) < 2), Real.exp_log (by norm_num : (0 : ℝ) < 3)]
  have hG_dense : Dense (G : Set ℝ) := by
    rcases AddSubgroup.dense_or_cyclic G with hdense | ⟨g, hg⟩
    · exact hdense
    · exfalso
      have hlog2 : Real.log 2 ∈ G :=
        AddSubgroup.mem_sup_left (AddSubgroup.mem_zmultiples (Real.log 2))
      have hlog3 : Real.log 3 ∈ G :=
        AddSubgroup.mem_sup_right (AddSubgroup.mem_zmultiples (Real.log 3))
      rw [hg, ← AddSubgroup.zmultiples_eq_closure, AddSubgroup.mem_zmultiples_iff] at hlog2 hlog3
      obtain ⟨a, ha⟩ := hlog2
      obtain ⟨b, hb⟩ := hlog3
      rw [zsmul_eq_mul] at ha hb
      have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
      have hlog3_pos : 0 < Real.log 3 := Real.log_pos (by norm_num)
      have ha_ne : a ≠ 0 := by intro h; subst h; simp at ha; linarith
      have hb_ne : b ≠ 0 := by intro h; subst h; simp at hb; linarith
      have hrel : (b : ℝ) * Real.log 2 = (a : ℝ) * Real.log 3 := by
        rw [← ha, ← hb]; ring
      have hexp : (2 : ℝ) ^ b = (3 : ℝ) ^ a := by
        have h := congr_arg Real.exp hrel
        rwa [hexp_int, hexp_int,
          Real.exp_log (by norm_num : (0 : ℝ) < 2),
          Real.exp_log (by norm_num : (0 : ℝ) < 3)] at h
      have hsign : (0 < a ∧ 0 < b) ∨ (a < 0 ∧ b < 0) := by
        by_cases hgpos : 0 < g
        · left
          have h1 : 0 < (a : ℝ) := by nlinarith
          have h2 : 0 < (b : ℝ) := by nlinarith
          exact ⟨by exact_mod_cast h1, by exact_mod_cast h2⟩
        · have hgneg : g < 0 := by
            rcases lt_or_eq_of_le (le_of_not_gt hgpos) with hlt | rfl
            · exact hlt
            · simp at ha; linarith
          right
          have h1 : (a : ℝ) < 0 := by nlinarith
          have h2 : (b : ℝ) < 0 := by nlinarith
          exact ⟨by exact_mod_cast h1, by exact_mod_cast h2⟩
      have hnat_eq : ∃ p q : ℕ, 0 < p ∧ 0 < q ∧ 2 ^ q = 3 ^ p := by
        rcases hsign with ⟨ha', hb'⟩ | ⟨ha', hb'⟩
        · refine ⟨a.toNat, b.toNat, by omega, by omega, ?_⟩
          have hae : ((a.toNat : ℕ) : ℤ) = a := Int.toNat_of_nonneg (by omega)
          have hbe : ((b.toNat : ℕ) : ℤ) = b := Int.toNat_of_nonneg (by omega)
          rw [← hae, ← hbe, zpow_natCast, zpow_natCast] at hexp
          exact_mod_cast hexp
        · refine ⟨(-a).toNat, (-b).toNat, by omega, by omega, ?_⟩
          have hinv := congr_arg Inv.inv hexp
          rw [← zpow_neg, ← zpow_neg] at hinv
          have hae : (((-a).toNat : ℕ) : ℤ) = -a := Int.toNat_of_nonneg (by omega)
          have hbe : (((-b).toNat : ℕ) : ℤ) = -b := Int.toNat_of_nonneg (by omega)
          rw [← hae, ← hbe, zpow_natCast, zpow_natCast] at hinv
          exact_mod_cast hinv
      obtain ⟨p, q, hp, hq, heq⟩ := hnat_eq
      have hdvd2 : 2 ∣ 2 ^ q := dvd_pow_self 2 (by omega)
      rw [heq] at hdvd2
      have : 2 ∣ 3 := Nat.Prime.dvd_of_dvd_pow Nat.prime_two hdvd2
      omega
  intro y hy
  have hy_pos : 0 < y := hy
  have hlog_mem : Real.log y ∈ closure (G : Set ℝ) := by
    rw [hG_dense.closure_eq]; exact Set.mem_univ _
  have himg : Real.exp (Real.log y) ∈ closure (Real.exp '' (G : Set ℝ)) :=
    image_closure_subset_closure_image Real.continuous_exp ⟨Real.log y, hlog_mem, rfl⟩
  rw [Real.exp_log hy_pos] at himg
  exact closure_mono hG_exp himg
