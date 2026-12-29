import Mathlib

open BigOperators Real Nat Topology Rat

private lemma altHarmonic1979 (n : ℕ) :
    (∑ k ∈ Finset.Ico 1 (2 * n + 2), (-1 : ℝ) ^ (k + 1) * (1 / k)) +
      (∑ k ∈ Finset.Ico 1 (n + 1), (1 : ℝ) / k) =
    ∑ k ∈ Finset.Ico 1 (2 * n + 2), (1 : ℝ) / k := by
  induction n with
  | zero =>
    rw [show 2 * 0 + 2 = 1 + 1 by decide, Nat.Ico_succ_singleton]
    norm_num
  | succ n ih =>
    have he : (-1 : ℝ) ^ (2 * n + 2 + 1) = -1 := by
      rw [pow_succ, show 2 * n + 2 = 2 * (n + 1) by omega, pow_mul]
      norm_num
    have ho : (-1 : ℝ) ^ (2 * n + 2 + 1 + 1) = 1 := by
      rw [pow_succ, he]
      norm_num
    have hd : 1 / ((n : ℝ) + 1) = 2 * (1 / (2 * (n : ℝ) + 2)) := by
      field_simp
    rw [show 2 * (n + 1) + 2 = 2 * n + 2 + 1 + 1 by omega]
    simp only [Finset.sum_Ico_succ_top (show 1 ≤ 2 * n + 2 + 1 by omega),
      Finset.sum_Ico_succ_top (show 1 ≤ 2 * n + 2 by omega),
      Finset.sum_Ico_succ_top (show 1 ≤ n + 1 by omega), he, ho]
    push_cast
    linarith only [ih, hd]

private lemma addFractions1979 (s : Finset ℕ) (f : ℕ → ℝ) (hp : Nat.Prime 1979)
    (h : ∀ k ∈ s, ∃ b : ℕ, ¬1979 ∣ b ∧ f k * b = 1979) :
    ∃ a b : ℕ, ¬1979 ∣ b ∧ (∑ k ∈ s, f k) * b = 1979 * (a : ℝ) := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0, 1, by decide, by simp⟩
  | @insert i s hi ih =>
    obtain ⟨d, hd, hfd⟩ := h i (Finset.mem_insert_self _ _)
    obtain ⟨a, b, hb, hsum⟩ := ih fun j hj => h j (Finset.mem_insert_of_mem hj)
    refine ⟨b + a * d, d * b, fun he => (hp.dvd_mul.mp he).elim hd hb, ?_⟩
    rw [Finset.sum_insert hi]
    push_cast
    linear_combination (b : ℝ) * hfd + (d : ℝ) * hsum

theorem imo_1979_p1 (p q : ℕ) (h₀ : 0 < q)
  (h₁ : (∑ k ∈ Finset.Icc (1 : ℕ) 1319, (-1) ^ (k + 1) * ((1 : ℝ) / k)) = p / q) : 1979 ∣ p := by
  have hp : Nat.Prime 1979 := by norm_num
  have ha : (∑ k ∈ Finset.Ico (1 : ℕ) 1320, (-1 : ℝ) ^ (k + 1) * (1 / k)) +
      (∑ k ∈ Finset.Ico (1 : ℕ) 660, (1 : ℝ) / k) =
      ∑ k ∈ Finset.Ico (1 : ℕ) 1320, (1 : ℝ) / k := altHarmonic1979 659
  rw [← Finset.Ico_add_one_right_eq_Icc] at h₁
  have hs : (∑ k ∈ Finset.Ico (660 : ℕ) 1320, (1 : ℝ) / k) = p / q := by
    apply add_left_cancel (a := ∑ k ∈ Finset.Ico (1 : ℕ) 660, (1 : ℝ) / k)
    rw [Finset.sum_Ico_consecutive _ (by decide) (by decide), ← ha, add_comm]
    exact congrArg (fun x : ℝ => (∑ k ∈ Finset.Ico (1 : ℕ) 660, (1 : ℝ) / k) + x) h₁
  let f (k : ℕ) := 1 / (k : ℝ) + 1 / ((1979 - k : ℕ) : ℝ)
  have hr : (∑ k ∈ Finset.Ico (660 : ℕ) 990, (1 : ℝ) / ((1979 - k : ℕ) : ℝ)) =
      ∑ k ∈ Finset.Ico (990 : ℕ) 1320, (1 : ℝ) / k :=
    Finset.sum_Ico_reflect (fun k => (1 : ℝ) / k) 660 (n := 1979) (m := 990) (by decide)
  have hf : (∑ k ∈ Finset.Ico (660 : ℕ) 990, f k) = p / q := by
    unfold f
    rw [Finset.sum_add_distrib, hr, Finset.sum_Ico_consecutive _ (by decide) (by decide)]
    exact hs
  have ht : ∀ k ∈ Finset.Ico (660 : ℕ) 990, ∃ b : ℕ, ¬1979 ∣ b ∧ f k * b = 1979 := by
    intro k hk
    obtain ⟨hk₁, hk₂⟩ := Finset.mem_Ico.mp hk
    refine ⟨k * (1979 - k), ?_, ?_⟩
    · intro h
      rcases hp.dvd_mul.mp h with h | h <;> have := Nat.le_of_dvd (by omega) h <;> omega
    · have hk' : 0 < (k : ℝ) := by exact_mod_cast (show 0 < k by omega)
      have hl : (k : ℝ) < 1979 := by exact_mod_cast (show k < 1979 by omega)
      unfold f
      rw [Nat.cast_mul, Nat.cast_sub (by omega)]
      push_cast
      have hpos := sub_pos.mpr hl
      field_simp
      ring
  obtain ⟨a, b, hb, he⟩ := addFractions1979 _ f hp ht
  rw [hf, div_mul_eq_mul_div, div_eq_iff (by positivity : (q : ℝ) ≠ 0)] at he
  have hn : p * b = 1979 * a * q := by exact_mod_cast he
  have hpb : 1979 ∣ p * b := by
    rw [hn, mul_assoc]
    exact dvd_mul_right _ _
  exact (hp.dvd_mul.mp hpb).resolve_right hb
