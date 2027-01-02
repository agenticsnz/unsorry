import Mathlib

theorem putnam_1980_a4 (abcvals : ℤ → ℤ → ℤ → Prop)
    (habcvals : ∀ a b c : ℤ, abcvals a b c ↔ ¬(a = 0 ∧ b = 0 ∧ c = 0) ∧ |a| < 1000000 ∧ |b| < 1000000 ∧ |c| < 1000000) :
    (∃ a b c : ℤ,
      abcvals a b c ∧
      |a + b * Real.sqrt 2 + c * Real.sqrt 3| < 10 ^ (-(11 : ℝ))) ∧
      (∀ a b c : ℤ, abcvals a b c → |a + b * Real.sqrt 2 + c * Real.sqrt 3| > 10 ^ (-(21 : ℝ))) := by
  have hs : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have ht : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 := Real.sqrt_nonneg 2
  have ht0 := Real.sqrt_nonneg 3
  constructor
  · refine ⟨-934015, 809817, -121959, (habcvals _ _ _).mpr (by norm_num), ?_⟩
    -- Rational enclosures with eighteen decimal places suffice.
    have s1 : 1414213562373095048 / 10^18 ≤ Real.sqrt 2 := by nlinarith
    have s2 : Real.sqrt 2 ≤ 1414213562373095049 / 10^18 := by nlinarith
    have t1 : 1732050807568877293 / 10^18 ≤ Real.sqrt 3 := by nlinarith
    have t2 : Real.sqrt 3 ≤ 1732050807568877294 / 10^18 := by nlinarith
    rw [Real.rpow_neg (by norm_num), abs_lt]
    norm_num
    constructor <;> linarith
  · intro a b c h
    obtain ⟨hn,ha,hb,hc⟩ := (habcvals _ _ _).mp h
    -- An integral square cannot be a nonsquare times a nonzero square.
    have noSq (d : ℕ) (irr : Irrational (Real.sqrt d)) (u v : ℤ)
        (e : u^2 = v^2 * (d : ℤ)) : u = 0 ∧ v = 0 := by
      by_cases hv : v = 0
      · subst v
        simpa using e
      have h' : (u : ℝ)^2 = ((v : ℝ) * Real.sqrt d)^2 := by
        rw [mul_pow, Real.sq_sqrt (by positivity)]
        exact_mod_cast e
      have hi := irr.intCast_mul hv
      rcases sq_eq_sq_iff_eq_or_eq_neg.mp h' with he | he
      · exact (hi.ne_int _ he.symm).elim
      · exact (hi.neg.ne_int _ he.symm).elim
    let D := (a^2 - 2*b^2 - 3*c^2)^2 - (2*b*c)^2 * 6
    have hd : D ≠ 0 := by
      intro hz
      have hi : Irrational (Real.sqrt 6) := by
        apply irrational_sqrt_ofNat_iff.mpr
        rintro ⟨t,he⟩
        by_cases h : t ≤ 2 <;> nlinarith
      obtain ⟨h0,h1⟩ := noSq 6 (by simpa using hi) _ _ (sub_eq_zero.mp hz)
      apply hn
      rcases mul_eq_zero.mp h1 with h2 | h2
      · have hb0 : b = 0 := (mul_eq_zero.mp h2).resolve_left (by decide)
        subst b
        have h3 := noSq 3 Nat.prime_three.irrational_sqrt a c (by norm_num at h0 ⊢; linarith)
        exact ⟨h3.1,rfl,h3.2⟩
      · subst c
        have h2' := noSq 2 Nat.prime_two.irrational_sqrt a b (by norm_num at h0 ⊢; linarith)
        exact ⟨h2'.1,h2'.2,rfl⟩
    let F (u v : ℝ) := (a : ℝ) + u * Real.sqrt 2 + v * Real.sqrt 3
    have bd (u v : ℝ) (hu : |u| < 1000000) (hv : |v| < 1000000) : |F u v| ≤ 5000000 := by
      have ha' : |(a : ℝ)| < 1000000 := by exact_mod_cast ha
      unfold F
      apply (abs_add_le _ _).trans
      apply (add_le_add_left (abs_add_le _ _) _).trans
      rw [abs_mul, abs_mul, abs_of_nonneg hs0, abs_of_nonneg ht0]
      have ls : Real.sqrt 2 ≤ 2 := by nlinarith
      have lt : Real.sqrt 3 ≤ 2 := by nlinarith
      nlinarith [mul_le_mul hu.le ls hs0 (by norm_num), mul_le_mul hv.le lt ht0 (by norm_num)]
    have hb' : |(b : ℝ)| < 1000000 := by exact_mod_cast hb
    have hc' : |(c : ℝ)| < 1000000 := by exact_mod_cast hc
    have eq : F b c * F (-b) (-c) * F b (-c) * F (-b) c = (D : ℝ) := by
      have id (x y z : ℝ) :
          (x+y+z)*(x-y-z)*(x+y-z)*(x-y+z) = (x^2-y^2-z^2)^2 - 4*y^2*z^2 := by ring
      unfold F D
      simp only [neg_mul, ← sub_eq_add_neg]
      rw [id, mul_pow, mul_pow, hs, ht]
      push_cast
      ring
    have hone : (1 : ℝ) ≤ |(D : ℝ)| := by exact_mod_cast Int.one_le_abs hd
    rw [← eq, abs_mul, abs_mul, abs_mul] at hone
    have bound : (1 : ℝ) ≤ |F b c| * 5000000 * 5000000 * 5000000 := by
      apply hone.trans
      gcongr <;> apply bd <;> simpa using ‹_›
    change 10 ^ (-(21 : ℝ)) < |F b c|
    rw [Real.rpow_neg (by norm_num)]
    norm_num
    linarith
