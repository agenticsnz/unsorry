import Mathlib

open Filter Topology

theorem putnam_1994_b5 (n : ℕ) (hn : n > 0)
  (f : ℝ → ℤ → ℤ)
  (hf : ∀ (α : ℝ) (x : ℤ), f α x = Int.floor (α * x)) :
  ∃ α : ℝ,
    ∀ k ∈ Set.Icc 1 n,
      ((f α)^[k] (n ^ 2) = n ^ 2 - k) ∧
      (f (α ^ k) (n ^ 2) = n ^ 2 - k) := by
  let N := (n:ℝ)^2
  have hN : 1 ≤ N := one_le_pow₀ (by exact_mod_cast hn)
  have pos : 0 < N := by linarith
  let a := (N-1)/N
  have scale : a*N = N-1 := div_mul_cancel₀ _ pos.ne'
  have a0 : 0 ≤ a := div_nonneg (by linarith) pos.le
  have a1 : a < 1 := (div_lt_one pos).mpr (by linarith)
  have nn : (n:ℝ) ≤ N := by
    have hn' : (1:ℝ) ≤ n := by exact_mod_cast hn
    unfold N
    nlinarith
  have loss (x : ℝ) (hx : x ≤ N) : (1-a)*x ≤ 1 := by
    have h := mul_le_mul_of_nonneg_left hx (sub_nonneg.mpr a1.le)
    linarith
  have iter (k : ℕ) (hk : k ≤ n) : (f a)^[k] (n ^ 2) = n ^ 2 - k := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Function.iterate_succ_apply', ih (by omega), hf, Int.floor_eq_iff]
      push_cast
      change N - ((k:ℝ)+1) ≤ a*(N-k) ∧ a*(N-k) < N-((k:ℝ)+1)+1
      have hkn : (k:ℝ) < n := by exact_mod_cast hk
      constructor
      · linarith [loss (N-k) (by simp)]
      · linarith [mul_lt_mul_of_pos_right a1 (by linarith : 0 < N-k)]
  -- Without intermediate floors the excess after k steps is at most k(k-1)/(2N).
  let X (k : ℕ) := a^k * N
  have bound (k : ℕ) :
      X k ≤ N ∧ N-k ≤ X k ∧ (X k - (N-k))*N ≤ (k:ℝ)*(k-1)/2 := by
    induction k with
    | zero => simp [X]
    | succ k ih =>
      obtain ⟨high,low,err⟩ := ih
      rw [show X (k+1) = a * X k by unfold X; rw [pow_succ', mul_assoc], Nat.cast_succ]
      have update : (a*X k)*N = X k*N-X k := by linear_combination X k * scale
      refine ⟨?_,?_,?_⟩
      · exact (mul_le_mul_of_nonneg_left high a0).trans (by linarith)
      · linarith [loss (X k) high]
      · linarith
  refine ⟨a, fun k hk => ⟨iter k hk.2, ?_⟩⟩
  rw [hf, Int.floor_eq_iff]
  push_cast
  change N-k ≤ X k ∧ X k < N-k+1
  obtain ⟨_,low,err⟩ := bound k
  refine ⟨low, ?_⟩
  have hk2 : (k:ℝ)^2 ≤ N := by unfold N; gcongr; exact hk.2
  apply lt_of_mul_lt_mul_right _ pos.le
  linarith [Nat.cast_nonneg (α := ℝ) k]
