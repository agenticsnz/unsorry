import Mathlib

open Topology Filter

theorem putnam_1966_b3 (p : ℕ → ℝ)
(hpos : ∀ n : ℕ, p n > 0)
(hconv : ∃ r : ℝ, Tendsto (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, 1/(p n)) atTop (𝓝 r))
: ∃ r : ℝ, Tendsto (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, (p n) * n^2/(∑ i ∈ Finset.Icc 1 n, p i)^2) atTop (𝓝 r) := by
  obtain ⟨R, hR⟩ := hconv
  let S : ℕ → ℝ := fun n => ∑ i ∈ Finset.Icc 1 n, p i
  let u : ℕ → ℝ := fun n => p n * (n : ℝ) ^ 2 / (S n) ^ 2
  have hS_succ : ∀ n ≥ 1, S (n + 1) = S n + p (n + 1) := by
    intro n hn
    dsimp only [S]
    have hsplit : Finset.Icc 1 (n + 1) = insert (n + 1) (Finset.Icc 1 n) := by
      ext i; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have hnot : n + 1 ∉ Finset.Icc 1 n := by simp
    rw [hsplit, Finset.sum_insert hnot, add_comm]
  have hS_ge_p : ∀ n ≥ 1, p n ≤ S n := by
    intro n hn
    have hmem : n ∈ Finset.Icc 1 n := Finset.mem_Icc.mpr ⟨hn, le_rfl⟩
    exact Finset.single_le_sum (fun i _ => (hpos i).le) hmem
  have hS_pos : ∀ n ≥ 1, 0 < S n := fun n hn => lt_of_lt_of_le (hpos n) (hS_ge_p n hn)
  have hu_nn : ∀ n : ℕ, 0 ≤ u n := fun n => by
    dsimp only [u]
    have := (hpos n).le
    positivity
  have hstep : ∀ n ≥ 1,
      u (n + 1) ≤ ((n : ℝ) ^ 2 / S n - ((n + 1 : ℕ) : ℝ) ^ 2 / S (n + 1)) +
        (1 / 2 : ℝ) * u n + 3 / p n := by
    intro n hn
    have hSn_pos : 0 < S n := hS_pos n hn
    have hSn1_pos : 0 < S (n + 1) := hS_pos (n + 1) (by omega)
    have hpn_pos : 0 < p n := hpos n
    have hpn1_pos : 0 < p (n + 1) := hpos (n + 1)
    have hSn_le : S n ≤ S (n + 1) := by rw [hS_succ n hn]; linarith
    have hu1 : u (n + 1) ≤ p (n + 1) * ((n + 1 : ℕ) : ℝ) ^ 2 / (S (n + 1) * S n) := by
      dsimp only [u]
      refine div_le_div_of_nonneg_left (by positivity) (by positivity) ?_
      nlinarith
    have hdecomp : p (n + 1) * ((n + 1 : ℕ) : ℝ) ^ 2 / (S (n + 1) * S n) =
        ((n : ℝ) ^ 2 / S n - ((n + 1 : ℕ) : ℝ) ^ 2 / S (n + 1)) +
        2 * (n : ℝ) / S n + 1 / S n := by
      have hsub : p (n + 1) = S (n + 1) - S n := by linarith [hS_succ n hn]
      rw [hsub]
      push_cast
      field_simp [hSn_pos.ne', hSn1_pos.ne']
      ring
    have hsq : 2 * (n : ℝ) / S n ≤ (1 / 2 : ℝ) * u n + 2 / p n := by
      dsimp only [u]
      have hnn : 0 ≤ ((n : ℝ) * p n / S n - 2) ^ 2 / (2 * p n) := by positivity
      have heq : ((n : ℝ) * p n / S n - 2) ^ 2 / (2 * p n) =
          (1 / 2 : ℝ) * (p n * (n : ℝ) ^ 2 / (S n) ^ 2) + 2 / p n - 2 * (n : ℝ) / S n := by
        field_simp [hSn_pos.ne', hpn_pos.ne']
        ring
      linarith
    have hinv : 1 / S n ≤ 1 / p n := one_div_le_one_div_of_le hpn_pos (hS_ge_p n hn)
    have h3 : 2 / p n + 1 / p n = 3 / p n := by ring
    linarith
  have hsum_step : ∀ m ≥ 1,
      ∑ n ∈ Finset.Icc 1 m, u n ≤
        (1 / 2 : ℝ) * (∑ n ∈ Finset.Icc 1 m, u n) +
        3 * (∑ n ∈ Finset.Icc 1 m, 1 / p n) + 2 / p 1 := by
    intro m hm
    have hS1 : S 1 = p 1 := by simp [S]
    have hu1 : u 1 = 1 / p 1 := by
      dsimp only [u]; rw [hS1]
      simp only [Nat.cast_one, one_pow, mul_one]
      have hp1 : p 1 ≠ 0 := (hpos 1).ne'
      field_simp [hp1]
    have hind : ∀ k ≥ 1,
        ∑ n ∈ Finset.Icc 1 k, u n ≤
          (1 / 2 : ℝ) * (∑ n ∈ Finset.Icc 1 (k - 1), u n) +
          3 * (∑ n ∈ Finset.Icc 1 (k - 1), 1 / p n) +
          2 / p 1 - (k : ℝ) ^ 2 / S k := by
      intro k hk
      induction k, hk using Nat.le_induction with
      | base =>
        simp only [Finset.Icc_self, Finset.sum_singleton, Nat.sub_self,
          show Finset.Icc 1 0 = ∅ by decide, Finset.sum_empty, mul_zero, zero_add,
          Nat.cast_one, one_pow, hu1, hS1]
        ring_nf; linarith
      | succ k hk ih =>
        have hIcc_k1 : Finset.Icc 1 (k + 1) = insert (k + 1) (Finset.Icc 1 k) := by
          ext i; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
        have hnot1 : k + 1 ∉ Finset.Icc 1 k := by simp
        rw [hIcc_k1, Finset.sum_insert hnot1, Nat.add_sub_cancel]
        have hIcc_k : Finset.Icc 1 k = insert k (Finset.Icc 1 (k - 1)) := by
          ext i; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
        have hnot2 : k ∉ Finset.Icc 1 (k - 1) := by simp; omega
        have h1 := hstep k hk
        rw [hIcc_k, Finset.sum_insert hnot2] at ih
        rw [hIcc_k, Finset.sum_insert hnot2, Finset.sum_insert hnot2]
        have h3k : 3 * (1 / p k) = 3 / p k := by ring
        linarith
    have hkm := hind m hm
    have hsub_u : ∑ n ∈ Finset.Icc 1 (m - 1), u n ≤ ∑ n ∈ Finset.Icc 1 m, u n :=
      Finset.sum_le_sum_of_subset_of_nonneg
        (Finset.Icc_subset_Icc_right (by omega)) (fun i _ _ => hu_nn i)
    have hsub_p : ∑ n ∈ Finset.Icc 1 (m - 1), 1 / p n ≤ ∑ n ∈ Finset.Icc 1 m, 1 / p n :=
      Finset.sum_le_sum_of_subset_of_nonneg
        (Finset.Icc_subset_Icc_right (by omega)) (fun i _ _ => by have := (hpos i).le; positivity)
    have hlast_nn : 0 ≤ (m : ℝ) ^ 2 / S m := by
      have := (hS_pos m hm).le; positivity
    linarith
  have hmono_inv : Monotone (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, 1 / p n) := by
    intro a b hab
    exact Finset.sum_le_sum_of_subset_of_nonneg
      (Finset.Icc_subset_Icc_right hab) (fun i _ _ => by have := (hpos i).le; positivity)
  have hle_R : ∀ m : ℕ, ∑ n ∈ Finset.Icc 1 m, 1 / p n ≤ R := fun m =>
    ge_of_tendsto hR (Filter.eventually_atTop.mpr ⟨m, fun k hk => hmono_inv hk⟩)
  let F : ℕ → ℝ := fun m => ∑ n ∈ Finset.Icc 1 m, u n
  have hF_mono : Monotone F := by
    intro a b hab
    exact Finset.sum_le_sum_of_subset_of_nonneg
      (Finset.Icc_subset_Icc_right hab) (fun i _ _ => hu_nn i)
  have hF_bdd : BddAbove (Set.range F) := by
    refine ⟨6 * R + 4 / p 1, ?_⟩
    rintro _ ⟨m, rfl⟩
    by_cases hm : m = 0
    · subst hm
      have hF0 : F 0 = 0 := by simp [F]
      rw [hF0]
      have hR_nn : 0 ≤ R := by
        have h0 := hle_R 0
        simp at h0; exact h0
      have hp1 := (hpos 1).le
      positivity
    · have h1 := hsum_step m (by omega)
      have h2 := hle_R m
      have h4 : 2 * (2 / p 1) = 4 / p 1 := by ring
      dsimp only [F]
      linarith
  exact ⟨⨆ m, F m, tendsto_atTop_ciSup hF_mono hF_bdd⟩
