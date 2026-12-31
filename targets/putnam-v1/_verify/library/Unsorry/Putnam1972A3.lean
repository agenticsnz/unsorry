import Mathlib

section

open Filter Topology Set

private noncomputable def block72 (i : ℕ) : ℝ := if Nat.log 2 i % 2 = 0 then 1 else 0
private noncomputable def count72 (n : ℕ) := ∑ i ∈ Finset.range n, block72 i

-- On each interval [2^k, 2^(k+1)) the mask is constant and alternates between 1 and 0.
private lemma oscillate72 (L : ℝ) :
    ¬Tendsto (fun n : ℕ => count72 n / n) atTop (𝓝 L) := by
  intro h
  have h2 : Tendsto (fun n : ℕ => 2 * n) atTop atTop :=
    tendsto_atTop_mono (f := id) (by intro n; change n ≤ 2 * n; omega) tendsto_id
  have ht := ((h.comp h2).const_mul 2).sub h
  rw [show 2 * L - L = L by ring] at ht
  obtain ⟨N, hn⟩ := eventually_atTop.mp (Metric.tendsto_nhds.mp ht (1 / 3) (by norm_num))
  have bound (k : ℕ) (hk : N ≤ k) :
      |(if k % 2 = 0 then (1 : ℝ) else 0) - L| < 1 / 3 := by
    let n := 2 ^ k
    have hp : 0 < n := by unfold n; positivity
    have he : count72 (2 * n) =
        count72 n + n * (if k % 2 = 0 then (1 : ℝ) else 0) := by
      unfold count72
      rw [two_mul, Finset.sum_range_add]
      congr 1
      calc
        _ = ∑ _i ∈ Finset.range n, (if k % 2 = 0 then (1 : ℝ) else 0) := by
          refine Finset.sum_congr rfl fun i hi => ?_
          have hlt := Finset.mem_range.mp hi
          have he : Nat.log 2 (n + i) = k :=
            Nat.log_eq_of_pow_le_of_lt_pow (Nat.le_add_right n i)
              (by rw [pow_succ]; change n + i < n * 2; omega)
          rw [block72, he]
        _ = _ := by simp
    have hx := hn n (hk.trans k.lt_two_pow_self.le)
    simp only [Function.comp_apply, Real.dist_eq, Nat.cast_mul, Nat.cast_ofNat, he] at hx
    rw [show 2 * ((count72 n + n * (if k % 2 = 0 then (1 : ℝ) else 0)) /
          (2 * n)) - count72 n / n = (if k % 2 = 0 then (1 : ℝ) else 0) by
        field_simp; ring] at hx
    exact hx
  have ha := bound (2 * N) (by omega)
  have hb := bound (2 * N + 1) (by omega)
  rw [if_pos (by omega), abs_lt] at ha
  rw [if_neg (by omega), abs_lt] at hb
  linarith

end

open EuclideanGeometry Filter Topology Set
abbrev putnam_1972_a3_solution : Set (ℝ → ℝ) := {f | ∃ A B : ℝ, ∀ x ∈ Set.Icc 0 1, f x = A * x + B}

theorem putnam_1972_a3 (climit_exists : (ℕ → ℝ) → Prop)
    (supercontinuous : (ℝ → ℝ) → Prop)
    (hclimit_exists : ∀ x, climit_exists x ↔ ∃ C : ℝ, Tendsto (fun n => (∑ i ∈ Finset.range n, (x i))/(n : ℝ)) atTop (𝓝 C))
    (hsupercontinuous : ∀ f, supercontinuous f ↔ ∀ (x : ℕ → ℝ), (∀ i : ℕ, x i ∈ Icc 0 1) → climit_exists x → climit_exists (fun i => f (x i))) :
    {f | supercontinuous f} = putnam_1972_a3_solution := by
  ext f
  rw [Set.mem_setOf_eq, hsupercontinuous]
  constructor
  · intro h
    refine ⟨f 1 - f 0, f 0, ?_⟩
    intro t ht
    let a (n : ℕ) := ⌊count72 n * t⌋
    let x (n : ℕ) := if Nat.log 2 n % 2 = 0 then ((a (n + 1) - a n : ℤ) : ℝ) else t
    have step (n : ℕ) : count72 (n + 1) = count72 n + block72 n :=
      Finset.sum_range_succ _ _
    have delta (n : ℕ) : a (n + 1) - a n = 0 ∨ a (n + 1) - a n = 1 := by
      have hb : block72 n * t ∈ Icc (0 : ℝ) 1 := by
        unfold block72
        split
        · simpa using ht
        · simp
      have h1 : a n ≤ a (n + 1) := Int.floor_mono (by rw [step, add_mul]; linarith [hb.1])
      have h2 : a (n + 1) ≤ a n + 1 := by
        unfold a
        rw [← Int.floor_add_one]
        exact Int.floor_mono (by rw [step, add_mul]; linarith [hb.2])
      omega
    have hx (i : ℕ) : x i ∈ Icc (0 : ℝ) 1 := by
      unfold x
      split
      · rcases delta i with hi | hi <;> simp [hi]
      · exact ht
    -- In selected positions take successive floor differences, elsewhere use t.
    have sum (g : ℝ → ℝ) (n : ℕ) : ∑ i ∈ Finset.range n, g (x i) =
        (n - count72 n) * g t + count72 n * g 0 + a n * (g 1 - g 0) := by
      induction n with
      | zero => simp [count72, a]
      | succ n ih =>
        rw [Finset.sum_range_succ, ih, step, Nat.cast_succ]
        by_cases hn : Nat.log 2 n % 2 = 0
        · rw [block72, if_pos hn, show x n = ((a (n+1) - a n : ℤ) : ℝ) by simp only [x, if_pos hn]]
          rcases delta n with hd | hd
          · rw [hd, Int.cast_zero, show a (n + 1) = a n by omega]
            ring
          · rw [hd, Int.cast_one, show a (n + 1) = a n + 1 by omega, Int.cast_add, Int.cast_one]
            ring
        · have he : a (n+1) = a n := by simp [a, step, block72, hn]
          rw [block72, if_neg hn, he, show x n = t by simp [x, hn]]
          ring
    let e (n : ℕ) := (count72 n * t - (a n : ℝ)) / n
    have he : Tendsto e atTop (𝓝 0) := by
      refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds
        (show Tendsto (fun n : ℕ => (1 : ℝ) / n) atTop (𝓝 0) from
          tendsto_const_nhds.div_atTop tendsto_natCast_atTop_atTop) ?_ ?_
      · exact fun n => div_nonneg (sub_nonneg.mpr (Int.floor_le _)) (by positivity)
      · exact fun n => div_le_div_of_nonneg_right
          (by unfold a; linarith [Int.lt_floor_add_one (count72 n * t)]) (by positivity)
    have hcl : climit_exists x := by
      rw [hclimit_exists]
      refine ⟨t, ?_⟩
      have H := he.const_sub t
      rw [sub_zero] at H
      apply H.congr'
      filter_upwards [eventually_gt_atTop 0] with n hn
      have s := sum id n
      simp only [id_eq] at s
      rw [s]
      unfold e
      field_simp
      ring
    obtain ⟨L, hL⟩ := (hclimit_exists _).mp (h x hx hcl)
    let D := f 0 + t * (f 1 - f 0) - f t
    by_contra hneq
    have hD : D ≠ 0 := by unfold D; intro hd; apply hneq; linarith
    apply oscillate72 ((L - f t + 0 * (f 1 - f 0)) / D)
    apply (((hL.sub_const (f t)).add (he.mul_const (f 1 - f 0))).div_const D).congr'
    filter_upwards [eventually_gt_atTop 0] with n hn
    rw [sum f]
    field_simp
    unfold D
    ring
  · rintro ⟨A, B, hf⟩ x hx hcl
    obtain ⟨L, hL⟩ := (hclimit_exists _).mp hcl
    rw [hclimit_exists]
    refine ⟨A * L + B, ((hL.const_mul A).add_const B).congr' ?_⟩
    filter_upwards [eventually_gt_atTop 0] with n hn
    simp_rw [fun i => hf (x i) (hx i)]
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    field_simp
