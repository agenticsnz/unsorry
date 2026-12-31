import Mathlib

theorem putnam_1993_b4 (K : ℝ × ℝ → ℝ)
(f g : ℝ → ℝ)
(Kpos : ∀ x y : Set.Icc (0 : ℝ) 1, K (x, y) > 0)
(Kcont : ContinuousOn K {(x, y) : ℝ × ℝ | x ∈ Set.Icc 0 1 ∧ y ∈ Set.Icc 0 1})
(fgpos : ∀ x : Set.Icc (0 : ℝ) 1, f x > 0 ∧ g x > 0)
(fgcont : ContinuousOn f (Set.Icc 0 1) ∧ ContinuousOn g (Set.Icc 0 1))
(fgint : ∀ x : Set.Icc (0 : ℝ) 1, (∫ y in Set.Ioo 0 1, f y * K (x, y)) = g x ∧ (∫ y in Set.Ioo 0 1, g y * K (x, y)) = f x)
: ∀ x : Set.Icc (0 : ℝ) 1, f x = g x := by
  let R (x : ℝ) := max (f x / g x) (g x / f x)
  have pos (x : ℝ) (hx : x ∈ Set.Icc (0:ℝ) 1) : 0 < f x ∧ 0 < g x := fgpos ⟨x,hx⟩
  have cont : ContinuousOn R (Set.Icc 0 1) :=
    (fgcont.1.div fgcont.2 (fun x hx => (pos x hx).2.ne')).sup
      (fgcont.2.div fgcont.1 (fun x hx => (pos x hx).1.ne'))
  obtain ⟨a,ha,high⟩ := isCompact_Icc.exists_isMaxOn
    (Set.nonempty_Icc.mpr (by norm_num : (0:ℝ) ≤ 1)) cont
  let M := R a
  have bounds (x : ℝ) (hx : x ∈ Set.Icc (0:ℝ) 1) :
      f x ≤ M * g x ∧ g x ≤ M * f x := by
    have h : max (f x/g x) (g x/f x) ≤ M := high hx
    exact ⟨(div_le_iff₀ (pos x hx).2).mp (max_le_iff.mp h).1,
      (div_le_iff₀ (pos x hx).1).mp (max_le_iff.mp h).2⟩
  -- A strict comparison at the maximizing point persists under the positive kernel.
  have kc : ContinuousOn (fun y => K (a,y)) (Set.Icc 0 1) :=
    Kcont.comp (continuousOn_const.prodMk continuousOn_id) (fun _ hy => ⟨ha,hy⟩)
  have strict (u v : ℝ → ℝ) (hu : ContinuousOn u (Set.Icc 0 1))
      (hv : ContinuousOn v (Set.Icc 0 1)) (hle : ∀ x ∈ Set.Icc (0:ℝ) 1, u x ≤ M * v x)
      (hlt : u a < M * v a) :
      (∫ y in Set.Ioo 0 1, u y * K (a,y)) < M * ∫ y in Set.Ioo 0 1, v y * K (a,y) := by
    have kp (y : ℝ) (hy : y ∈ Set.Icc (0:ℝ) 1) : 0 < K (a,y) := Kpos ⟨a,ha⟩ ⟨y,hy⟩
    have h := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
      (by norm_num : (0:ℝ) < 1) (hu.mul kc)
      ((continuousOn_const (c := M)).mul (hv.mul kc))
      (by
        intro x hx
        have hy := Set.Ioc_subset_Icc_self hx
        change u x * K (a,x) ≤ M * (v x * K (a,x))
        rw [← mul_assoc]
        exact mul_le_mul_of_nonneg_right (hle x hy) (kp x hy).le)
      (by
        refine ⟨a,ha,?_⟩
        change u a * K (a,a) < M * (v a * K (a,a))
        rw [← mul_assoc]
        exact mul_lt_mul_of_pos_right hlt (kp a ha))
    simp only [intervalIntegral.integral_of_le (by norm_num : (0:ℝ) ≤ 1),
      MeasureTheory.integral_Ioc_eq_integral_Ioo, MeasureTheory.integral_const_mul] at h
    exact h
  have top : M ≤ 1 := by
    by_contra! gt
    have fp := (pos a ha).1
    have gp := (pos a ha).2
    have integral : (∫ y in Set.Ioo 0 1, f y * K (a,y)) = g a ∧
        (∫ y in Set.Ioo 0 1, g y * K (a,y)) = f a := fgint ⟨a,ha⟩
    rcases max_choice (f a/g a) (g a/f a) with e|e
    · have eq : f a = M * g a := (div_eq_iff gp.ne').mp e.symm
      have lt : g a < M * f a := by nlinarith
      have h := strict g f fgcont.2 fgcont.1 (fun x hx => (bounds x hx).2) lt
      rw [integral.2, integral.1, eq] at h
      exact lt_irrefl _ h
    · have eq : g a = M * f a := (div_eq_iff fp.ne').mp e.symm
      have lt : f a < M * g a := by nlinarith
      have h := strict f g fgcont.1 fgcont.2 (fun x hx => (bounds x hx).1) lt
      rw [integral.1, integral.2, eq] at h
      exact lt_irrefl _ h
  intro x
  obtain ⟨h₁,h₂⟩ := bounds x x.property
  obtain ⟨hx,hy⟩ := fgpos x
  exact le_antisymm (h₁.trans (mul_le_of_le_one_left hy.le top))
    (h₂.trans (mul_le_of_le_one_left hx.le top))
