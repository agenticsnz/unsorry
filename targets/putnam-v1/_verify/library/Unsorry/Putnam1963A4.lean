import Mathlib

open Filter Set

theorem putnam_1963_a4 (T : (ℕ → ℝ) → (ℕ → ℝ))
    (T_def : ∀ a n, T a n = n * ((1 + a (n + 1)) / a n - 1))
    (P : (ℕ → ℝ) → ℝ → Prop)
    (P_def : ∀ a C, P a C ↔ C ≤ limsup (T a) atTop ∨ ¬ BddAbove (range (T a))) :
    (∀ a, (∀ n, 0 < a n) → P a 1) ∧ (∀ C > 1, ∃ a, (∀ n, 0 < a n) ∧ ¬ P a C) := by
  constructor
  · intro a ha
    rw [P_def]
    by_cases hbdd : BddAbove (range (T a))
    · left
      by_contra hlt
      push_neg at hlt
      let S : Set ℝ := {c : ℝ | ∀ᶠ n in atTop, T a n ≤ c}
      have hS_ne : S.Nonempty := by
        obtain ⟨M, hM⟩ := hbdd
        refine ⟨M, Filter.Eventually.of_forall fun n => hM ⟨n, rfl⟩⟩
      have hlt_sInf : sInf S < 1 := by
        simpa [Filter.limsup_eq, S] using hlt
      have hex_c : ∃ c ∈ S, c < 1 := by
        by_cases hbb : BddBelow S
        · exact (csInf_lt_iff hbb hS_ne).mp hlt_sInf
        · rw [bddBelow_def] at hbb
          push_neg at hbb
          exact hbb 1
      obtain ⟨c, hcS, hc_lt⟩ := hex_c
      dsimp only [S, Set.mem_setOf_eq] at hcS
      rw [Filter.eventually_atTop] at hcS
      obtain ⟨N0, hN0⟩ := hcS
      let N : ℕ := max N0 1
      have hN_pos : 1 ≤ N := le_max_right _ _
      have hstep : ∀ n ≥ N, a (n + 1) / (n + 1 : ℝ) ≤ a n / (n : ℝ) - 1 / (n + 1 : ℝ) := by
        intro n hn
        have hn_pos : (0 : ℝ) < n := by exact_mod_cast (show 0 < n by omega)
        have hn1_pos : (0 : ℝ) < (n + 1 : ℝ) := by positivity
        have han : 0 < a n := ha n
        have hT := hN0 n (le_trans (le_max_left _ _) hn)
        rw [T_def] at hT
        have h1 : (1 + a (n + 1)) / a n - 1 ≤ c / n := by
          rw [le_div_iff₀' hn_pos]; exact hT
        have h2 : 1 + a (n + 1) ≤ (1 + c / n) * a n := by
          have : (1 + a (n + 1)) / a n ≤ 1 + c / n := by linarith
          rwa [div_le_iff₀ han] at this
        have h3 : a (n + 1) ≤ ((n + 1 : ℝ) / n) * a n - 1 := by
          have hcn : c / n ≤ 1 / n := by
            exact div_le_div_of_nonneg_right hc_lt.le hn_pos.le
          have hcn_mul : (1 + c / n) * a n ≤ (1 + 1 / n) * a n :=
            mul_le_mul_of_nonneg_right (by linarith) han.le
          have hrew : (1 + 1 / (n : ℝ)) = (n + 1 : ℝ) / n := by
            field_simp [hn_pos.ne']
          rw [hrew] at hcn_mul
          linarith
        have h4 : a (n + 1) / (n + 1 : ℝ) ≤ (((n + 1 : ℝ) / n) * a n - 1) / (n + 1 : ℝ) :=
          div_le_div_of_nonneg_right h3 hn1_pos.le
        have h5 : (((n + 1 : ℝ) / n) * a n - 1) / (n + 1 : ℝ) =
            a n / n - 1 / (n + 1 : ℝ) := by
          field_simp [hn_pos.ne', hn1_pos.ne']
        linarith
      have htele : ∀ k : ℕ, a (N + k) / (N + k : ℝ) ≤
          a N / (N : ℝ) - ∑ j ∈ Finset.range k, (1 : ℝ) / (N + j + 1 : ℝ) := by
        intro k
        induction k with
        | zero => simp
        | succ k ih =>
          have hs := hstep (N + k) (Nat.le_add_right _ _)
          rw [Finset.sum_range_succ, ← Nat.add_assoc]
          push_cast at hs ⊢
          rw [show (N : ℝ) + ((k : ℝ) + 1) = (N : ℝ) + (k : ℝ) + 1 by ring]
          linarith
      have hharm : Tendsto (fun m : ℕ => ∑ j ∈ Finset.range m, (1 : ℝ) / ((j : ℝ) + 1))
          atTop atTop := Real.tendsto_sum_range_one_div_nat_succ_atTop
      have hshift : ∀ k : ℕ,
          ∑ j ∈ Finset.range (N + k), (1 : ℝ) / ((j : ℝ) + 1) =
            (∑ j ∈ Finset.range N, (1 : ℝ) / ((j : ℝ) + 1)) +
            (∑ j ∈ Finset.range k, (1 : ℝ) / (N + j + 1 : ℝ)) := by
        intro k
        rw [Finset.sum_range_add]
        congr 1
        refine Finset.sum_congr rfl fun j _ => ?_
        push_cast; ring
      let B : ℝ := a N / (N : ℝ) + ∑ j ∈ Finset.range N, (1 : ℝ) / ((j : ℝ) + 1)
      rw [tendsto_atTop_atTop] at hharm
      obtain ⟨M, hM⟩ := hharm (B + 1)
      let k : ℕ := M
      have hbig : B + 1 ≤ ∑ j ∈ Finset.range (N + k), (1 : ℝ) / ((j : ℝ) + 1) :=
        hM (N + k) (Nat.le_add_left _ _)
      rw [hshift k] at hbig
      have htele_k := htele k
      have hpos_k : 0 < a (N + k) / (N + k : ℝ) := by
        have h1 : 0 < a (N + k) := ha (N + k)
        have h2 : (0 : ℝ) < (N + k : ℝ) := by exact_mod_cast (show 0 < N + k by omega)
        exact div_pos h1 h2
      dsimp only [B] at hbig
      linarith
    · right; exact hbdd
  · intro C hC
    let k : ℝ := 2 / (C - 1)
    have hk_pos : 0 < k := by
      have : 0 < C - 1 := by linarith
      positivity
    refine ⟨fun n => k * ((n : ℝ) + 1), fun n => by positivity, ?_⟩
    rw [P_def]
    push_neg
    have hT_eq : ∀ n : ℕ, T (fun m => k * ((m : ℝ) + 1)) n =
        ((n : ℝ) / ((n : ℝ) + 1)) * ((C + 1) / 2) := by
      intro n
      rw [T_def]
      have hn1 : ((n : ℝ) + 1) ≠ 0 := by positivity
      have hC1 : C - 1 ≠ 0 := by linarith
      push_cast
      dsimp only [k]
      field_simp [hn1, hC1]
      ring
    have hT_le : ∀ n : ℕ, T (fun m => k * ((m : ℝ) + 1)) n ≤ (C + 1) / 2 := by
      intro n
      rw [hT_eq n]
      have h1 : (n : ℝ) / ((n : ℝ) + 1) ≤ 1 := by
        rw [div_le_one (by positivity)]; linarith
      have h2 : 0 ≤ (C + 1) / 2 := by linarith
      nlinarith
    have hT_nn : ∀ n : ℕ, 0 ≤ T (fun m => k * ((m : ℝ) + 1)) n := by
      intro n
      rw [hT_eq n]
      have h2 : 0 ≤ (C + 1) / 2 := by linarith
      positivity
    constructor
    · have hlim_le : limsup (T (fun m => k * ((m : ℝ) + 1))) atTop ≤ (C + 1) / 2 := by
        refine Filter.limsup_le_of_le ?_ (Filter.Eventually.of_forall hT_le)
        refine ⟨0, fun b hb => ?_⟩
        rw [Filter.eventually_map] at hb
        obtain ⟨n, hn⟩ := hb.exists
        exact le_trans (hT_nn n) hn
      linarith
    · exact ⟨(C + 1) / 2, by rintro _ ⟨n, rfl⟩; exact hT_le n⟩
