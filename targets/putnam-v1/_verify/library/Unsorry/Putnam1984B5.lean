import Mathlib

open Topology Filter Nat
noncomputable abbrev putnam_1984_b5_solution : ℤ × Polynomial ℝ × Polynomial ℕ := (2, (Polynomial.X * (Polynomial.X - 1)) / 2, Polynomial.X)

theorem putnam_1984_b5 (m : ℕ) (mpos : m > 0)
    (d : ℕ → ℕ)
    (sumbits : List ℕ → ℕ)
    (hsumbits : ∀ bits : List ℕ, sumbits bits = ∑ i : Fin bits.length, bits[i])
    (hd : ∀ k : ℕ, d k = sumbits (Nat.digits 2 k)) :
    let (a, f, g) := putnam_1984_b5_solution;
    ∑ k : Set.Icc 0 (2 ^ m - 1), (-(1 : ℤ)) ^ (d k) * (k : ℕ) ^ m = (-1) ^ m * (a : ℝ) ^ (f.eval (m : ℝ)) * (g.eval m)! := by
  have prepend (a : ℕ) (l : List ℕ) : sumbits (a :: l) = a + sumbits l := by
    rw [hsumbits, hsumbits]
    simp [Fin.sum_univ_succ]
  have d0 : d 0 = 0 := by simp [hd, hsumbits]
  have even (n : ℕ) : d (2 * n) = d n := by
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp
    rw [hd, Nat.digits_base_mul (by decide) hn, prepend, hd, zero_add]
  have odd (n : ℕ) : d (2 * n + 1) = 1 + d n := by
    rw [hd, Nat.add_comm, Nat.digits_add 2 (by decide) 1 n
      (by decide) (.inl one_ne_zero), prepend, hd]
  let S (n p : ℕ) := ∑ k ∈ Finset.range (2 ^ n), (-1 : ℝ) ^ d k * (k : ℝ) ^ p
  have pairs (f : ℕ → ℝ) (N : ℕ) :
      ∑ i ∈ Finset.range (2 * N), f i =
        ∑ i ∈ Finset.range N, (f (2 * i) + f (2 * i + 1)) := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [Nat.mul_succ, Finset.sum_range_succ, Finset.sum_range_succ, ih,
        Finset.sum_range_succ, add_assoc]
  have diff (x : ℝ) (p : ℕ) :
      x ^ p - (x + 1) ^ p = -∑ i ∈ Finset.range p, x ^ i * p.choose i := by
    rw [add_pow, Finset.sum_range_succ]
    simp
  -- Taking the difference between the two parities lowers the power by one.
  have recur (n p : ℕ) :
      S (n + 1) p = -∑ i ∈ Finset.range p, S n i * (2 : ℝ) ^ i * p.choose i := by
    unfold S
    rw [pow_succ', pairs]
    simp_rw [Finset.sum_mul]
    rw [Finset.sum_comm, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [even, odd, pow_add, pow_one]
    push_cast
    rw [show (-1 : ℝ) ^ d k * (2 * k : ℝ) ^ p +
        -1 * (-1) ^ d k * (2 * k + 1 : ℝ) ^ p =
        (-1) ^ d k * ((2 * k : ℝ) ^ p - (2 * k + 1 : ℝ) ^ p) by ring,
      diff, mul_neg, Finset.mul_sum]
    congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_pow]
    ring
  have vanish (n p : ℕ) (h : p < n) : S n p = 0 := by
    induction n generalizing p with
    | zero => omega
    | succ n ih =>
      rw [recur]
      refine neg_eq_zero.mpr (Finset.sum_eq_zero fun i hi => ?_)
      rw [ih i (by have := Finset.mem_range.mp hi; omega), zero_mul, zero_mul]
  have diag (n : ℕ) : S n n =
      (-1 : ℝ) ^ n * (2 : ℝ) ^ ((n : ℝ) * (n - 1) / 2) * (n !) := by
    induction n with
    | zero => simp [S, d0]
    | succ n ih =>
      rw [recur, Finset.sum_range_succ, Finset.sum_eq_zero
        (fun i hi => by rw [vanish n i (Finset.mem_range.mp hi), zero_mul, zero_mul]),
        zero_add, ih, Nat.choose_succ_self_right, Nat.factorial_succ, pow_succ]
      push_cast
      rw [show ((n : ℝ) + 1) * (n + 1 - 1) / 2 =
        n * (n - 1) / 2 + n by ring, Real.rpow_add (by norm_num : (0 : ℝ) < 2),
        Real.rpow_natCast]
      ring
  have hset (k : ℕ) : k ∈ Finset.range (2 ^ m) ↔ k ∈ Set.Icc 0 (2 ^ m - 1) := by
    have hp : 2 ≤ 2 ^ m := by
      simpa using (Nat.pow_le_pow_right (by decide : 0 < 2) (show 1 ≤ m from mpos))
    simp only [Finset.mem_range, Set.mem_Icc]
    omega
  dsimp [putnam_1984_b5_solution]
  rw [← Polynomial.C_ofNat (R := ℝ) 2, Polynomial.div_C]
  simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_one,
    Polynomial.eval_X, Polynomial.eval_C, ← div_eq_mul_inv]
  push_cast
  rw [← Finset.sum_subtype _ hset (fun k => (-1 : ℝ) ^ d k * (k : ℝ) ^ m)]
  exact diag m
