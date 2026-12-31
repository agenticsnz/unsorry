import Mathlib

open Set MvPolynomial
abbrev putnam_1971_b2_solution : Set (ℝ → ℝ) := {fun x : ℝ => (x^3 - x^2 - 1)/(2 * x * (x - 1))}

theorem putnam_1971_b2 (S : Set ℝ)
(hS : S = univ \ {0, 1})
(P : (ℝ → ℝ) → Prop)
(hP : P = fun (F : ℝ → ℝ) => ∀ x ∈ S, F x + F ((x - 1)/x) = 1 + x)
: (∀ F ∈ putnam_1971_b2_solution, P F) ∧ ∀ f : ℝ → ℝ, P f → ∃ F ∈ putnam_1971_b2_solution, (∀ x ∈ S, f x = F x) := by
  subst P
  let T (x : ℝ) := (x - 1) / x
  let F (x : ℝ) := (x ^ 3 - x ^ 2 - 1) / (2 * x * (x - 1))
  have domain (x : ℝ) : x ∈ S ↔ x ≠ 0 ∧ x ≠ 1 := by simp [hS]
  have stable (x : ℝ) (hx : x ∈ S) : T x ∈ S := by
    obtain ⟨h0, h1⟩ := (domain x).mp hx
    apply (domain (T x)).mpr
    refine ⟨div_ne_zero (sub_ne_zero.mpr h1) h0, ?_⟩
    intro h
    have := (div_eq_iff h0).mp h
    linarith
  have cycle (x : ℝ) (hx : x ∈ S) : T (T (T x)) = x := by
    obtain ⟨h0, h1⟩ := (domain x).mp hx
    have hn := sub_ne_zero.mpr h1
    have hh : T (T x) = -1 / (x - 1) := by
      unfold T
      field_simp
      ring
    rw [hh]
    unfold T
    field_simp
    ring
  have sol (x : ℝ) (hx : x ∈ S) : F x + F (T x) = 1 + x := by
    obtain ⟨h0, h1⟩ := (domain x).mp hx
    have hn := sub_ne_zero.mpr h1
    have ht : T x - 1 = -1 / x := by
      unfold T
      field_simp
      ring
    unfold F
    rw [ht]
    unfold T
    field_simp
    ring
  change (∀ f ∈ ({F} : Set (ℝ → ℝ)), ∀ x ∈ S, f x + f (T x) = 1 + x) ∧ _
  constructor
  · rintro f (rfl : f = F)
    exact sol
  intro f hf
  refine ⟨F, rfl, ?_⟩
  intro x hx
  have neg (y : ℝ) (hy : y ∈ S) : f (T y) - F (T y) = -(f y - F y) := by
    have h : f y + f (T y) = 1 + y := hf y hy
    linarith [sol y hy]
  have h := neg (T (T x)) (stable _ (stable _ hx))
  rw [cycle x hx, neg _ (stable x hx), neg _ hx] at h
  linarith
