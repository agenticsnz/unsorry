import Mathlib

open Set
abbrev putnam_1974_a1_solution : ℕ := 11

theorem putnam_1974_a1 (conspiratorial : Set ℤ → Prop)
    (hconspiratorial : ∀ S, conspiratorial S ↔ ∀ a ∈ S, ∀ b ∈ S, ∀ c ∈ S, (a > 0 ∧ b > 0 ∧ c > 0) ∧ ((a ≠ b ∧ b ≠ c ∧ a ≠ c) → (Int.gcd a b > 1 ∨ Int.gcd b c > 1 ∨ Int.gcd a c > 1))) :
    IsGreatest {k | ∃ S, S ⊆ Icc 1 16 ∧ conspiratorial S ∧ S.encard = k} putnam_1974_a1_solution := by
  constructor
  · let T : Finset ℤ := {2, 3, 4, 6, 8, 9, 10, 12, 14, 15, 16}
    have ht : ∀ x ∈ T, 1 ≤ x ∧ x ≤ 16 ∧ (2 ∣ x ∨ 3 ∣ x) := by decide
    refine ⟨↑T, fun x hx => ⟨(ht x hx).1, (ht x hx).2.1⟩, ?_, ?_⟩
    · apply (hconspiratorial _).mpr
      intro a ha b hb c hc
      obtain ⟨pa, _, da⟩ := ht a ha
      obtain ⟨pb, _, db⟩ := ht b hb
      obtain ⟨pc, _, dc⟩ := ht c hc
      have shared {x y : ℤ} (px : 1 ≤ x) {k : ℕ} (hk : 1 < k)
          (dx : (k : ℤ) ∣ x) (dy : (k : ℤ) ∣ y) : Int.gcd x y > 1 :=
        lt_of_lt_of_le hk (Nat.le_of_dvd (Int.gcd_pos_of_ne_zero_left y (by omega))
          (Int.dvd_gcd dx dy))
      have pair {x y : ℤ} (px : 1 ≤ x)
          (h : (2 ∣ x ∧ 2 ∣ y) ∨ (3 ∣ x ∧ 3 ∣ y)) : Int.gcd x y > 1 := by
        rcases h with h | h
        · exact shared px (k := 2) (by decide) h.1 h.2
        · exact shared px (k := 3) (by decide) h.1 h.2
      refine ⟨⟨by omega, by omega, by omega⟩, fun _ => ?_⟩
      apply Or.imp (pair pa) (Or.imp (pair pb) (pair pa))
      clear * - da db dc
      tauto
    · rw [encard_coe_eq_coe_finsetCard, show T.card = 11 by decide]
  · rintro k ⟨S, hS, hs, rfl⟩
    let P : Finset ℤ := {1, 2, 3, 5, 7, 11, 13}
    have cop : ∀ x ∈ P, ∀ y ∈ P, x ≠ y → Int.gcd x y ≤ 1 := by decide
    have hf := (finite_Icc 1 16).subset hS
    let A := hf.toFinset
    have mem {x : ℤ} : x ∈ A ↔ x ∈ S := hf.mem_toFinset
    have small : (A ∩ P).card ≤ 2 := by
      by_contra! hl
      obtain ⟨a, ha, b, hb, c, hc, ab, ac, bc⟩ := Finset.two_lt_card.mp hl
      obtain ⟨ha, ua⟩ := Finset.mem_inter.mp ha
      obtain ⟨hb, ub⟩ := Finset.mem_inter.mp hb
      obtain ⟨hc, uc⟩ := Finset.mem_inter.mp hc
      have hh := ((hconspiratorial S).mp hs a (mem.mp ha) b (mem.mp hb) c (mem.mp hc)).2
        ⟨ab, bc, ac⟩
      exact hh.elim (not_lt.mpr (cop a ua b ub ab))
        (fun h => h.elim (not_lt.mpr (cop b ub c uc bc)) (not_lt.mpr (cop a ua c uc ac)))
    have rest : (A \ P).card ≤ 9 := by
      have sub : A \ P ⊆ Finset.Icc 1 16 \ P := by
        intro x hx
        obtain ⟨hx, hn⟩ := Finset.mem_sdiff.mp hx
        exact Finset.mem_sdiff.mpr ⟨Finset.mem_Icc.mpr (hS (mem.mp hx)), hn⟩
      exact (Finset.card_le_card sub).trans (by decide)
    have hc : A.card ≤ 11 := by
      rw [← Finset.card_sdiff_add_card_inter A P]
      omega
    rw [hf.encard_eq_coe_toFinset_card]
    exact ENat.coe_le_coe.mpr hc
