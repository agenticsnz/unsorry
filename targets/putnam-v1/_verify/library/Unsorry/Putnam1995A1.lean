import Mathlib

theorem putnam_1995_a1 (S : Set ℝ)
(hS : ∀ a ∈ S, ∀ b ∈ S, a * b ∈ S)
(T U : Set ℝ)
(hsub : T ⊆ S ∧ U ⊆ S)
(hunion : T ∪ U = S)
(hdisj : T ∩ U = ∅)
(hT3 : ∀ a ∈ T, ∀ b ∈ T, ∀ c ∈ T, a * b * c ∈ T)
(hU3 : ∀ a ∈ U, ∀ b ∈ U, ∀ c ∈ U, a * b * c ∈ U)
: (∀ a ∈ T, ∀ b ∈ T, a * b ∈ T) ∨ (∀ a ∈ U, ∀ b ∈ U, a * b ∈ U) := by
  have cover (a b : ℝ) (ha : a ∈ S) (hb : b ∈ S) : a * b ∈ T ∨ a * b ∈ U := by
    change a * b ∈ T ∪ U
    rw [hunion]
    exact hS a ha b hb
  by_contra! h
  obtain ⟨⟨a, ha, b, hb, hab⟩, c, hc, d, hd, hcd⟩ := h
  have hu := (cover a b (hsub.1 ha) (hsub.1 hb)).resolve_left hab
  have ht := (cover c d (hsub.2 hc) (hsub.2 hd)).resolve_right hcd
  have h₁ := hT3 a ha b hb _ ht
  have h₂ := hU3 c hc d hd _ hu
  rw [mul_comm (c * d)] at h₂
  have hbad : a * b * (c * d) ∈ T ∩ U := ⟨h₁, h₂⟩
  rw [hdisj] at hbad
  exact hbad
