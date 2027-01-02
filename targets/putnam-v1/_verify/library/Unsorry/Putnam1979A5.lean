import Mathlib

open Set

private noncomputable def remainderAt (x : ℝ) (i : ℕ) : ℝ := i - (⌊i / x⌋ : ℝ) * x

private lemma remainder_bound {x : ℝ} (hx : 0 < x) (h6 : x < 6) (i : ℕ) :
    remainderAt x i ∈ Icc (0 : ℝ) 6 := by
  have h₁ := (le_div_iff₀ hx).mp (Int.floor_le ((i : ℝ) / x))
  have h₂ := (div_lt_iff₀ hx).mp (Int.lt_floor_add_one ((i : ℝ) / x))
  unfold remainderAt
  exact ⟨by linarith, by linarith⟩

private lemma translate_floor {x : ℝ} (hx : 0 < x) (k : ℕ)
    (lo : 51/10 < k*x) (hi : k*x < 59/10) {i j : ℕ} (hij : i ≤ j)
    (close : dist (remainderAt x j) (remainderAt x i) < 1/10) :
    ∃ c : ℕ, ⌊(c : ℝ)*x⌋ = 5 + (j : ℤ) - i := by
  have nonneg : 0 ≤ ⌊(j : ℝ)/x⌋ - ⌊(i : ℝ)/x⌋ :=
    sub_nonneg.mpr (Int.floor_mono (div_le_div_of_nonneg_right (by exact_mod_cast hij) hx.le))
  let q := ⌊(j : ℝ)/x⌋ - ⌊(i : ℝ)/x⌋
  have hq : (q.toNat : ℝ) = (⌊(j : ℝ)/x⌋ : ℝ) - (⌊(i : ℝ)/x⌋ : ℝ) := by
    rw [← Int.cast_natCast, Int.toNat_of_nonneg nonneg, Int.cast_sub]
  rw [Real.dist_eq, abs_lt] at close
  unfold remainderAt at close
  refine ⟨k + q.toNat, Int.floor_eq_iff.mpr ?_⟩
  push_cast
  rw [hq]
  constructor <;> linarith

theorem putnam_1979_a5 (S : ℝ → ℕ → ℤ)
(hS : S = fun x : ℝ => fun n : ℕ => Int.floor (n*x))
(P : ℝ → Prop)
(hP : ∀ x, P x ↔ x^3 - 10*x^2 + 29*x - 25 = 0)
: ∃ α β : ℝ, α ≠ β ∧ P α ∧ P β ∧ ∀ n : ℕ, ∃ m : ℤ, m > n ∧ ∃ c d : ℕ, S α c = m ∧ S β d = m := by
  let f (x : ℝ) := x^3 - 10*x^2 + 29*x - 25
  have fc : Continuous f := by unfold f; fun_prop
  obtain ⟨a, ha, fa⟩ := intermediate_value_Ioo' (by norm_num : (51 : ℝ)/20 ≤ 59/20)
    fc.continuousOn (show 0 ∈ Ioo (f (59/20)) (f (51/20)) by constructor <;> norm_num [f])
  obtain ⟨b, hb, fb⟩ := intermediate_value_Ioo (by norm_num : (51 : ℝ)/10 ≤ 59/10)
    fc.continuousOn (show 0 ∈ Ioo (f (51/10)) (f (59/10)) by constructor <;> norm_num [f])
  have pa : 0 < a := by linarith [ha.1]
  have pb : 0 < b := by linarith [hb.1]
  refine ⟨a, b, ne_of_lt (by linarith [ha.2, hb.1]), (hP a).mpr fa, (hP b).mpr fb, ?_⟩
  let u (i : ℕ) := (remainderAt a i, remainderAt b i)
  have hu (i : ℕ) : u i ∈ Icc (0 : ℝ) 6 ×ˢ Icc (0 : ℝ) 6 :=
    ⟨remainder_bound pa (by linarith [ha.2]) i, remainder_bound pb (by linarith [hb.2]) i⟩
  obtain ⟨_, _, φ, hφ, hc⟩ := (isCompact_Icc.prod isCompact_Icc).tendsto_subseq hu
  obtain ⟨N, hN⟩ := Metric.cauchySeq_iff.mp hc.cauchySeq (1/10) (by norm_num)
  intro n
  have hdist := hN (n + N) (by omega) N le_rfl
  rw [Prod.dist_eq, max_lt_iff] at hdist
  have gap := hφ.add_le_nat n N
  have hij : φ N ≤ φ (n + N) := by omega
  obtain ⟨c, ac⟩ := translate_floor pa 2 (by norm_num; linarith [ha.1])
    (by norm_num; linarith [ha.2]) hij hdist.1
  obtain ⟨d, bd⟩ := translate_floor pb 1 (by simpa using hb.1)
    (by simpa using hb.2) hij hdist.2
  rw [hS]
  exact ⟨5 + (φ (n + N) : ℤ) - φ N, by omega, c, d, ac, bd⟩
