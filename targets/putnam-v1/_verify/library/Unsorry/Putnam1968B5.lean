import Mathlib

open Finset Polynomial Topology Filter Metric
abbrev putnam_1968_b5_solution : ℕ → ℕ := fun p => p^2 + p

theorem putnam_1968_b5 (p : ℕ)
(hp : Prime p)
: {M : Matrix (Fin 2) (Fin 2) (ZMod p) | M 0 0 + M 1 1 = 1 ∧ M 0 0 * M 1 1 - M 0 1 * M 1 0 = 0}.ncard = putnam_1968_b5_solution p := by
  have hp_nat : Nat.Prime p := Nat.prime_iff.mpr hp
  haveI : Fact p.Prime := ⟨hp_nat⟩
  have hp_ge2 : 2 ≤ p := hp_nat.two_le
  let S : Finset (Matrix (Fin 2) (Fin 2) (ZMod p)) :=
    Finset.univ.filter fun M => M 0 0 + M 1 1 = 1 ∧ M 0 0 * M 1 1 - M 0 1 * M 1 0 = 0
  have hncard : {M : Matrix (Fin 2) (Fin 2) (ZMod p) |
      M 0 0 + M 1 1 = 1 ∧ M 0 0 * M 1 1 - M 0 1 * M 1 0 = 0}.ncard = S.card := by
    rw [Set.ncard_eq_toFinset_card']
    congr 1
    ext M
    simp [S]
  rw [hncard]
  let T : Finset (ZMod p × ZMod p × ZMod p) :=
    Finset.univ.filter fun t => t.2.1 * t.2.2 = t.1 * (1 - t.1)
  have hcard_eq : S.card = T.card := by
    refine Finset.card_bij (fun M _ => (M 0 0, M 0 1, M 1 0)) ?_ ?_ ?_
    · intro M hM
      simp only [S, T, Finset.mem_filter, Finset.mem_univ, true_and] at hM ⊢
      have hd : M 1 1 = 1 - M 0 0 := eq_sub_of_add_eq' hM.1
      rw [hd] at hM
      exact (sub_eq_zero.mp hM.2).symm
    · intro M1 hM1 M2 hM2 heq
      simp only [S, Finset.mem_filter, Finset.mem_univ, true_and] at hM1 hM2
      simp only [Prod.mk.injEq] at heq
      obtain ⟨h00, h01, h10⟩ := heq
      have h11 : M1 1 1 = M2 1 1 := by
        have hd1 : M1 1 1 = 1 - M1 0 0 := eq_sub_of_add_eq' hM1.1
        have hd2 : M2 1 1 = 1 - M2 0 0 := eq_sub_of_add_eq' hM2.1
        rw [hd1, hd2, h00]
      ext i j
      fin_cases i <;> fin_cases j <;> assumption
    · intro ⟨a, b, c⟩ ht
      simp only [T, Finset.mem_filter, Finset.mem_univ, true_and] at ht
      refine ⟨Matrix.of ![![a, b], ![c, 1 - a]], ?_, ?_⟩
      · simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, Matrix.of_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one]
        exact ⟨by ring, sub_eq_zero.mpr ht.symm⟩
      · simp
  rw [hcard_eq]
  have hfiber : T.card = ∑ a : ZMod p,
      (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = a * (1 - a))).card := by
    have hprod : T = (Finset.univ.sigma fun a : ZMod p =>
        Finset.univ.filter fun bc : ZMod p × ZMod p => bc.1 * bc.2 = a * (1 - a)).map
        ⟨fun s => (s.1, s.2), fun s1 s2 h => by
          cases s1; cases s2; simp only [Prod.mk.injEq] at h; rcases h with ⟨rfl, rfl⟩; rfl⟩ := by
      ext ⟨a, b, c⟩
      simp [T]
    rw [hprod, Finset.card_map, Finset.card_sigma]
  rw [hfiber]
  have hzero_count : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = 0)).card =
      2 * p - 1 := by
    have heq : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = 0)) =
        (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 = 0)) ∪
        (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.2 = 0)) := by
      ext ⟨b, c⟩
      simp [mul_eq_zero]
    rw [heq, Finset.card_union]
    have hc1 : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 = 0)).card = p := by
      refine Finset.card_bij (fun bc _ => bc.2) (fun _ _ => Finset.mem_univ _) ?_ ?_ |>.trans
        (by rw [Finset.card_univ, ZMod.card])
      · intro x hx y hy hxy
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hx hy
        exact Prod.ext (hx.trans hy.symm) hxy
      · intro c _
        exact ⟨(0, c), by simp, rfl⟩
    have hc2 : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.2 = 0)).card = p := by
      refine Finset.card_bij (fun bc _ => bc.1) (fun _ _ => Finset.mem_univ _) ?_ ?_ |>.trans
        (by rw [Finset.card_univ, ZMod.card])
      · intro x hx y hy hxy
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hx hy
        exact Prod.ext hxy (hx.trans hy.symm)
      · intro b _
        exact ⟨(b, 0), by simp, rfl⟩
    have hinter : ((Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 = 0)) ∩
        (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.2 = 0))).card = 1 := by
      have hsing : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 = 0)) ∩
          (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.2 = 0)) = {(0, 0)} := by
        ext ⟨b, c⟩; simp
      rw [hsing, Finset.card_singleton]
    rw [hc1, hc2, hinter]
    omega
  have hnz_count : ∀ r : ZMod p, r ≠ 0 →
      (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = r)).card = p - 1 := by
    intro r hr
    have hbij : (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = r)).card =
        (Finset.univ.erase (0 : ZMod p)).card := by
      refine Finset.card_bij (fun bc _ => bc.1) ?_ ?_ ?_
      · intro ⟨b, c⟩ hbc
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hbc
        refine Finset.mem_erase.mpr ⟨?_, Finset.mem_univ _⟩
        intro hb0
        dsimp only at hb0
        rw [hb0, zero_mul] at hbc
        exact hr hbc.symm
      · intro ⟨b1, c1⟩ h1 ⟨b2, c2⟩ h2 hb
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at h1 h2
        dsimp only at hb
        have hb1_ne : b1 ≠ 0 := by intro h0; rw [h0, zero_mul] at h1; exact hr h1.symm
        subst hb
        have hc : c1 = c2 := mul_left_cancel₀ hb1_ne (h1.trans h2.symm)
        rw [hc]
      · intro b hb
        have hb0 : b ≠ 0 := (Finset.mem_erase.mp hb).1
        refine ⟨(b, b⁻¹ * r), ?_, rfl⟩
        simp only [Finset.mem_filter, Finset.mem_univ, true_and]
        rw [← mul_assoc, mul_inv_cancel₀ hb0, one_mul]
    rw [hbij, Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card]
  have h01 : (0 : ZMod p) ≠ 1 := zero_ne_one
  have hsum : ∑ a : ZMod p,
      (Finset.univ.filter (fun bc : ZMod p × ZMod p => bc.1 * bc.2 = a * (1 - a))).card =
      ∑ a : ZMod p, if a = 0 ∨ a = 1 then 2 * p - 1 else p - 1 := by
    refine Finset.sum_congr rfl fun a _ => ?_
    by_cases h : a = 0 ∨ a = 1
    · simp only [h, ↓reduceIte]
      rcases h with rfl | rfl
      · simpa only [zero_mul] using hzero_count
      · simpa only [sub_self, mul_zero] using hzero_count
    · simp only [h, ↓reduceIte]
      push_neg at h
      have hne : a * (1 - a) ≠ 0 := mul_ne_zero h.1 (sub_ne_zero.mpr h.2.symm)
      exact hnz_count _ hne
  rw [hsum, Finset.sum_ite, Finset.sum_const, Finset.sum_const, smul_eq_mul, smul_eq_mul]
  have hcard_01 : (Finset.univ.filter (fun a : ZMod p => a = 0 ∨ a = 1)).card = 2 := by
    have heq : Finset.univ.filter (fun a : ZMod p => a = 0 ∨ a = 1) = {0, 1} := by
      ext a; simp
    rw [heq, Finset.card_pair h01]
  have hcard_other : (Finset.univ.filter (fun a : ZMod p => ¬(a = 0 ∨ a = 1))).card = p - 2 := by
    have htot := Finset.card_filter_add_card_filter_not (s := (Finset.univ : Finset (ZMod p)))
      (p := fun a : ZMod p => a = 0 ∨ a = 1)
    rw [Finset.card_univ, ZMod.card, hcard_01] at htot
    omega
  rw [hcard_01, hcard_other]
  show 2 * (2 * p - 1) + (p - 2) * (p - 1) = p ^ 2 + p
  zify [show 1 ≤ 2 * p by omega, show 2 ≤ p by omega, show 1 ≤ p by omega]
  ring
