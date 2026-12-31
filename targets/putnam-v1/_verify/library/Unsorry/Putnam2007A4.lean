import Mathlib

open Set Nat
abbrev putnam_2007_a4_solution : Set (Polynomial ℝ) := {f : Polynomial ℝ | ∃ d : ℕ, ∃ c ≥ (1 : ℤ) - d, ∀ n : ℝ, f.eval n = (1 / 9) * ((10 ^ c) * (9 * n + 1) ^ d - 1)}

theorem putnam_2007_a4 (S : Set (Polynomial ℝ))
(repunit : ℝ → Prop)
(hrepunit : ∀ x, repunit x ↔ x > 0 ∧ x = floor x ∧ ∀ d ∈ (digits 10 (floor x)), d = 1)
(hS : ∀ f, f ∈ S ↔ (∀ n : ℝ, repunit n → repunit (f.eval n)))
: (S = putnam_2007_a4_solution) := by
  classical
  have ht : (1 : ℝ) < 10 := by norm_num
  have hne : (10 : ℝ) ≠ 0 := by norm_num
  -- Convert the digit condition into an equation with a power of ten.
  have hd : ∀ m : ℕ, 9 * ((ofDigits 10 (List.replicate m 1) : ℕ) : ℝ) + 1 = (10 : ℝ) ^ m := by
    intro m
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.replicate_succ, ofDigits_cons, _root_.pow_succ]
      rw [Nat.cast_add, Nat.cast_mul, Nat.cast_one, Nat.cast_ofNat]
      linarith
  have hr : ∀ x, repunit x ↔ ∃ k : ℤ, 1 ≤ k ∧ 9 * x + 1 = (10 : ℝ) ^ k := by
    intro x
    rw [hrepunit]
    constructor
    · rintro ⟨hx, he, hl⟩
      let l := digits 10 (floor x)
      have heq : l = List.replicate l.length 1 := List.eq_replicate_length.mpr hl
      have hv : 9 * x + 1 = (10 : ℝ) ^ l.length := by
        rw [← hd, ← heq]
        dsimp [l]
        rw [ofDigits_digits, ← he]
      have hn : l.length ≠ 0 := by
        intro h
        rw [h, _root_.pow_zero] at hv
        linarith
      exact ⟨l.length, by omega, by rw [zpow_natCast, hv]⟩
    · rintro ⟨k, hk, he⟩
      let l := List.replicate k.toNat (1 : ℕ)
      have hone : ∀ a ∈ l, a = 1 := fun a ha => (List.mem_replicate.mp ha).2
      have heq : x = ((ofDigits 10 l : ℕ) : ℝ) := by
        have h := hd k.toNat
        rw [← zpow_natCast, Int.toNat_of_nonneg (by omega : 0 ≤ k)] at h
        dsimp [l]
        linarith
      have hx := one_lt_zpow₀ ht (show 0 < k by omega)
      refine ⟨by linarith, ?_⟩
      rw [heq, Nat.floor_natCast, digits_ofDigits 10 (by decide) l]
      · exact ⟨rfl, hone⟩
      · intro a ha
        rw [hone a ha]
        decide
      · intro h
        rw [hone _ (List.getLast_mem h)]
        decide
  ext f
  rw [hS]
  change _ ↔ ∃ d : ℕ, ∃ c ≥ (1 : ℤ) - d,
    ∀ n : ℝ, f.eval n = (1 / 9) * ((10 ^ c) * (9 * n + 1) ^ d - 1)
  constructor
  · intro hf
    -- After this affine change of variables, Q takes powers of ten to powers of ten.
    let Q : Polynomial ℝ := Polynomial.C 9 *
      f.comp (Polynomial.C (1 / 9) * (Polynomial.X - 1)) + 1
    have hQ (x : ℝ) : Q.eval x = 9 * f.eval ((1 / 9) * (x - 1)) + 1 := by
      simp [Q, Polynomial.eval_comp]
    have hten (m : ℕ) (hm : 1 ≤ m) :
        ∃ k : ℤ, 1 ≤ k ∧ Q.eval (10 ^ m) = 10 ^ k := by
      rw [hQ]
      apply (hr _).mp
      apply hf
      exact (hr _).mpr ⟨m, by omega, by rw [zpow_natCast]; ring⟩
    have hnz : Q ≠ 0 := by
      obtain ⟨k, _, hk⟩ := hten 1 le_rfl
      intro hz
      rw [hz, Polynomial.eval_zero] at hk
      exact (zpow_ne_zero k hne) hk.symm
    let d := Q.natDegree
    let L := Q.leadingCoeff
    let u (m : ℕ) := Q.eval (10 ^ m) / ((10 : ℝ) ^ m) ^ d
    have hu (m : ℕ) (hm : 1 ≤ m) : ∃ j : ℤ, u m = (10 : ℝ) ^ j := by
      obtain ⟨k, _, hk⟩ := hten m hm
      refine ⟨k - m * (d : ℤ), ?_⟩
      dsimp [u]
      rw [hk, zpow_sub₀ hne, zpow_mul, zpow_natCast, zpow_natCast]
    have hpow := tendsto_pow_atTop_atTop_of_one_lt ht
    have hlim : Filter.Tendsto u Filter.atTop (nhds L) := by
      have h := Q.div_tendsto_leadingCoeff_div_of_degree_eq (Polynomial.X ^ d)
        (by rw [Polynomial.degree_X_pow]; exact Polynomial.degree_eq_natDegree hnz)
      simpa [Function.comp_def, Polynomial.eval_pow, u, L] using h.comp hpow
    have hpos : 0 < L := by
      refine lt_of_le_of_ne (ge_of_tendsto hlim ?_) (Polynomial.leadingCoeff_ne_zero.mpr hnz).symm
      apply Filter.eventually_atTop.mpr
      refine ⟨1, fun m hm => ?_⟩
      obtain ⟨j, hj⟩ := hu m hm
      rw [hj]
      positivity
    -- A factor-four interval can contain at most one integral power of ten.
    have hsep (i j : ℤ) (hi : L / 2 ≤ (10 : ℝ) ^ i) (hj : (10 : ℝ) ^ j ≤ 2 * L) :
        j ≤ i := by
      by_contra! hij
      have h := zpow_le_zpow_right₀ ht.le (show i + 1 ≤ j by omega)
      rw [zpow_add₀ hne, zpow_one] at h
      linarith
    obtain ⟨N, hN⟩ := Filter.eventually_atTop.mp
      (((hlim.eventually_const_le (show L / 2 < L by linarith)).and
        (hlim.eventually_le_const (show L < 2 * L by linarith))).and
        (Filter.eventually_ge_atTop (1 : ℕ)))
    obtain ⟨c, hc⟩ := hu N (hN N le_rfl).2
    have hbounds := (hN N le_rfl).1
    rw [hc] at hbounds
    have hmono : Q = Polynomial.C ((10 : ℝ) ^ c) * Polynomial.X ^ d := by
      apply Polynomial.eq_of_infinite_eval_eq
      apply Set.infinite_of_forall_exists_gt
      intro a
      obtain ⟨m, hm, ha⟩ := ((Filter.eventually_ge_atTop N).and
        (hpow.eventually (Filter.eventually_gt_atTop a))).exists
      obtain ⟨j, hj⟩ := hu m (hN m hm).2
      have hb := (hN m hm).1
      rw [hj] at hb
      have he : j = c := le_antisymm (hsep c j hbounds.1 hb.2) (hsep j c hb.1 hbounds.2)
      rw [he] at hj
      refine ⟨10 ^ m, ?_, ha⟩
      simp only [Set.mem_setOf_eq, Polynomial.eval_mul, Polynomial.eval_C,
        Polynomial.eval_pow, Polynomial.eval_X]
      exact (div_eq_iff (by positivity : ((10 : ℝ) ^ m) ^ d ≠ 0)).mp hj
    refine ⟨d, c, ?_, ?_⟩
    · obtain ⟨k, hk, he⟩ := hten 1 le_rfl
      rw [hmono, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow,
        Polynomial.eval_X, _root_.pow_one, ← zpow_natCast, ← zpow_add₀ hne] at he
      have := (zpow_right_strictMono₀ ht).injective he
      omega
    · intro n
      have he := hQ (9 * n + 1)
      rw [hmono, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow,
        Polynomial.eval_X, show (1 / 9 : ℝ) * (9 * n + 1 - 1) = n by ring] at he
      linarith
  · rintro ⟨d, c, hc, hf⟩ n hn
    obtain ⟨m, hm, he⟩ := (hr n).mp hn
    apply (hr _).mpr
    refine ⟨c + m * d, ?_, ?_⟩
    · have := mul_le_mul_of_nonneg_right hm (Int.natCast_nonneg d)
      linarith
    · rw [hf, he, zpow_add₀ hne, zpow_mul, zpow_natCast]
      ring
