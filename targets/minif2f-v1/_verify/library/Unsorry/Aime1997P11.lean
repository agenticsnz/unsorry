import Mathlib

open BigOperators Real

/-!
Goal `aime-1997-p11` (AIME 1997, Problem 11):
With `θ = π / 360`, multiplying the numerator and denominator by `2 * sin θ`
telescopes them to `sin (89 * θ) - sin θ` and `cos θ - cos (89 * θ)`.
Since `89 * θ = π / 4 - θ`, expanding `sin (π / 4 - θ)` and `cos (π / 4 - θ)`
yields `x = 1 + √2`, so `⌊100 * x⌋ = 241`.
-/

private lemma sum_Icc_telescope (g : ℕ → ℝ) (m : ℕ) :
    (∑ n ∈ Finset.Icc (1 : ℕ) m, (g (n + 1) - g n)) = g (m + 1) - g 1 := by
  induction m with
  | zero => simp
  | succ m ih =>
    have hu : Finset.Icc (1 : ℕ) (m + 1) = insert (m + 1) (Finset.Icc 1 m) := by
      ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    have hnot : m + 1 ∉ Finset.Icc (1 : ℕ) m := by simp
    rw [hu, Finset.sum_insert hnot, ih]
    ring

theorem aime_1997_p11 (x : ℝ)
    (h₀ :
      x =
        (∑ n ∈ Finset.Icc (1 : ℕ) 44, Real.cos (n * π / 180)) /
          ∑ n ∈ Finset.Icc (1 : ℕ) 44, Real.sin (n * π / 180)) :
    Int.floor (100 * x) = 241 := by
  set θ : ℝ := π / 360
  set C : ℝ := ∑ n ∈ Finset.Icc (1 : ℕ) 44, Real.cos (n * π / 180)
  set S : ℝ := ∑ n ∈ Finset.Icc (1 : ℕ) 44, Real.sin (n * π / 180)
  have hθ_pos : 0 < θ := by dsimp [θ]; positivity
  have hθ_lt : θ < π := by dsimp [θ]; linarith [Real.pi_pos]
  have hsinθ_pos : 0 < Real.sin θ := Real.sin_pos_of_pos_of_lt_pi hθ_pos hθ_lt
  have hC : 2 * Real.sin θ * C = Real.sin (89 * θ) - Real.sin θ := by
    rw [show 2 * Real.sin θ * C =
        ∑ n ∈ Finset.Icc (1 : ℕ) 44, (2 * Real.sin θ * Real.cos (n * π / 180)) by
      dsimp [C]; rw [Finset.mul_sum]]
    have hterm : ∀ n ∈ Finset.Icc (1 : ℕ) 44,
        2 * Real.sin θ * Real.cos (n * π / 180) =
          Real.sin ((2 * ((n + 1 : ℕ) : ℝ) - 1) * θ) - Real.sin ((2 * (n : ℝ) - 1) * θ) := by
      intro n _
      have heq1 : (2 * ((n + 1 : ℕ) : ℝ) - 1) * θ = (n : ℝ) * π / 180 + θ := by
        dsimp [θ]; push_cast; ring
      have heq2 : (2 * (n : ℝ) - 1) * θ = (n : ℝ) * π / 180 - θ := by
        dsimp [θ]; ring
      rw [heq1, heq2, Real.sin_add, Real.sin_sub]
      ring
    rw [Finset.sum_congr rfl hterm, sum_Icc_telescope (fun n => Real.sin ((2 * (n : ℝ) - 1) * θ))]
    congr 1 <;> congr 1 <;> push_cast <;> ring
  have hS : 2 * Real.sin θ * S = Real.cos θ - Real.cos (89 * θ) := by
    rw [show 2 * Real.sin θ * S =
        ∑ n ∈ Finset.Icc (1 : ℕ) 44, (2 * Real.sin θ * Real.sin (n * π / 180)) by
      dsimp [S]; rw [Finset.mul_sum]]
    have hterm : ∀ n ∈ Finset.Icc (1 : ℕ) 44,
        2 * Real.sin θ * Real.sin (n * π / 180) =
          (-Real.cos ((2 * ((n + 1 : ℕ) : ℝ) - 1) * θ)) - (-Real.cos ((2 * (n : ℝ) - 1) * θ)) := by
      intro n _
      have heq1 : (2 * ((n + 1 : ℕ) : ℝ) - 1) * θ = (n : ℝ) * π / 180 + θ := by
        dsimp [θ]; push_cast; ring
      have heq2 : (2 * (n : ℝ) - 1) * θ = (n : ℝ) * π / 180 - θ := by
        dsimp [θ]; ring
      rw [heq1, heq2, Real.cos_add, Real.cos_sub]
      ring
    rw [Finset.sum_congr rfl hterm, sum_Icc_telescope (fun n => -Real.cos ((2 * (n : ℝ) - 1) * θ))]
    have e1 : (2 * ((44 + 1 : ℕ) : ℝ) - 1) * θ = 89 * θ := by push_cast; ring
    have e2 : (2 * ((1 : ℕ) : ℝ) - 1) * θ = θ := by push_cast; ring
    rw [e1, e2]; ring
  have hS_pos : 0 < S := by
    refine Finset.sum_pos (fun n hn => ?_) ⟨1, by simp⟩
    simp only [Finset.mem_Icc] at hn
    apply Real.sin_pos_of_pos_of_lt_pi
    · have : (0 : ℝ) < (n : ℝ) := by exact_mod_cast (by omega : 0 < n)
      positivity
    · have : (n : ℝ) ≤ 44 := by exact_mod_cast hn.2
      nlinarith [Real.pi_pos]
  have h89 : 89 * θ = π / 4 - θ := by dsimp [θ]; ring
  have hratio : Real.sin (89 * θ) - Real.sin θ =
      (1 + Real.sqrt 2) * (Real.cos θ - Real.cos (89 * θ)) := by
    rw [h89, Real.sin_sub, Real.cos_sub, Real.sin_pi_div_four, Real.cos_pi_div_four]
    have hsq : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    linear_combination (Real.cos θ + Real.sin θ) / 2 * hsq
  have hCS : C = (1 + Real.sqrt 2) * S := by
    have hmul : 2 * Real.sin θ * C = 2 * Real.sin θ * ((1 + Real.sqrt 2) * S) := by
      rw [hC, hratio, ← hS]; ring
    exact mul_left_cancel₀ (by positivity : 2 * Real.sin θ ≠ 0) hmul
  have hx : x = 1 + Real.sqrt 2 := by
    rw [h₀, hCS, mul_div_cancel_right₀ _ hS_pos.ne']
  rw [hx, Int.floor_eq_iff]
  have hsq : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hnn : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  constructor
  · norm_num; nlinarith
  · norm_num; nlinarith
