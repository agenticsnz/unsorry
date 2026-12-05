import Mathlib

/-!
Goal `aime-1996-p5` (AIME 1996, Problem 5):
For distinct roots `a, b, c` of `x^3 + 3x^2 + 4x - 11`, the monic cubic `g`
with roots `a + b, b + c, c + a` has constant term
`t = -(a + b)(b + c)(c + a) = (3 + a)(3 + b)(3 + c) = 23`.
-/

private lemma cubic_vieta {p q c0 u v w : ℝ}
    (huv : u ≠ v) (hvw : v ≠ w) (huw : u ≠ w)
    (hu : u ^ 3 + p * u ^ 2 + q * u + c0 = 0)
    (hv : v ^ 3 + p * v ^ 2 + q * v + c0 = 0)
    (hw : w ^ 3 + p * w ^ 2 + q * w + c0 = 0) :
    u + v + w = -p ∧ u * v + v * w + w * u = q ∧ u * v * w = -c0 := by
  have h1 : u ^ 2 + u * v + v ^ 2 + p * (u + v) + q = 0 := by
    have h : (u - v) * (u ^ 2 + u * v + v ^ 2 + p * (u + v) + q) = 0 := by
      linear_combination hu - hv
    exact (mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr huv)
  have h2 : v ^ 2 + v * w + w ^ 2 + p * (v + w) + q = 0 := by
    have h : (v - w) * (v ^ 2 + v * w + w ^ 2 + p * (v + w) + q) = 0 := by
      linear_combination hv - hw
    exact (mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr hvw)
  have hs : u + v + w = -p := by
    have h : (u - w) * (u + v + w + p) = 0 := by
      linear_combination h1 - h2
    linarith [(mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr huw)]
  have hq : u * v + v * w + w * u = q := by
    linear_combination -h1 + (u + v) * hs
  have hp : u * v * w = -c0 := by
    linear_combination hu - u * h1 + u * v * hs
  exact ⟨hs, hq, hp⟩

theorem aime_1996_p5 (a b c r s t : ℝ) (f g : ℝ → ℝ)
    (h₀ : ∀ x, f x = x ^ 3 + 3 * x ^ 2 + 4 * x - 11)
    (h₁ : ∀ x, g x = x ^ 3 + r * x ^ 2 + s * x + t)
    (h₂ : f a = 0) (h₃ : f b = 0) (h₄ : f c = 0)
    (h₅ : g (a + b) = 0) (h₆ : g (b + c) = 0) (h₇ : g (c + a) = 0)
    (h₈ : List.Pairwise (· ≠ ·) [a, b, c]) : t = 23 := by
  simp only [List.pairwise_cons, List.mem_cons, List.not_mem_nil, or_false,
    forall_eq_or_imp, forall_eq, List.Pairwise.nil, and_true] at h₈
  obtain ⟨⟨hab, hac⟩, hbc, _⟩ := h₈
  rw [h₀] at h₂ h₃ h₄
  rw [h₁] at h₅ h₆ h₇
  obtain ⟨hsf, hqf, hpf⟩ := cubic_vieta hab hbc hac
    (by linarith : a ^ 3 + 3 * a ^ 2 + 4 * a + (-11) = 0)
    (by linarith : b ^ 3 + 3 * b ^ 2 + 4 * b + (-11) = 0)
    (by linarith : c ^ 3 + 3 * c ^ 2 + 4 * c + (-11) = 0)
  have h12 : a + b ≠ b + c := fun h => hac (by linarith)
  have h23 : b + c ≠ c + a := fun h => hab (by linarith)
  have h13 : a + b ≠ c + a := fun h => hbc (by linarith)
  obtain ⟨_, _, hpg⟩ := cubic_vieta h12 h23 h13 h₅ h₆ h₇
  have hident : (a + b) * (b + c) * (c + a) =
      (a + b + c) * (a * b + b * c + c * a) - a * b * c := by ring
  rw [hsf, hqf] at hident
  linarith
