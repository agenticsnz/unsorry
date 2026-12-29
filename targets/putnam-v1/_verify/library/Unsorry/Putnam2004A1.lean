import Mathlib

open Nat Topology Filter
abbrev putnam_2004_a1_solution : Prop := True

theorem putnam_2004_a1 (S : (ℕ → Fin 2) → ℕ → ℝ)
  (hS : ∀ attempts, ∀ N ≥ 1, S attempts N = (∑ i : Fin N, (attempts i).1) / N) :
  (∀ attempts a b,
    (1 ≤ a ∧ a < b ∧ S attempts a < 0.8 ∧ S attempts b > 0.8) →
      (∃ c : ℕ, a < c ∧ c < b ∧ S attempts c = 0.8))
  ↔ putnam_2004_a1_solution := by
  refine ⟨fun _ => trivial, ?_⟩
  rintro _ f a b ⟨ha, hab, h₁, h₂⟩
  let t (n : ℕ) := ∑ i : Fin n, (f i).val
  have eq (n : ℕ) (hn : 1 ≤ n) : S f n = (t n : ℝ) / n := hS f n hn
  have step (n : ℕ) : t (n + 1) ≤ t n + 1 := by
    unfold t
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last]
    omega
  have lo : 5 * t a < 4 * a := by
    rw [eq a ha, div_lt_iff₀ (by positivity)] at h₁
    exact_mod_cast (show 5 * (t a : ℝ) < 4 * a by linarith)
  have hi : 4 * b < 5 * t b := by
    change 0.8 < S f b at h₂
    have hb : (0 : ℝ) < b := Nat.cast_pos.mpr (by omega)
    rw [eq b (by omega), lt_div_iff₀ hb] at h₂
    exact_mod_cast (show 4 * (b : ℝ) < 5 * t b by linarith)
  have cross (k : ℕ) (hk : a < k) (ht : 4 * k < 5 * t k) :
      ∃ c, a < c ∧ c < k ∧ 5 * t c = 4 * c := by
    induction k with
    | zero => omega
    | succ k ih =>
      have := step k
      have hak : a < k := by
        by_contra h
        have e : k = a := by omega
        subst k
        omega
      by_cases h : 4 * k < 5 * t k
      · obtain ⟨c, hc, hc', he⟩ := ih hak h
        exact ⟨c, hc, by omega, he⟩
      · exact ⟨k, hak, by omega, by omega⟩
  obtain ⟨c, hc, hc', he⟩ := cross b hab hi
  refine ⟨c, hc, hc', ?_⟩
  have e : 5 * (t c : ℝ) = 4 * c := by exact_mod_cast he
  have hpos : (0 : ℝ) < c := Nat.cast_pos.mpr (by omega)
  rw [eq c (by omega), div_eq_iff hpos.ne']
  linarith
