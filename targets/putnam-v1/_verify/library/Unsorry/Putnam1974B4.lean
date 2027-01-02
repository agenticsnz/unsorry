import Mathlib

open Set Nat Polynomial Filter Topology

theorem putnam_1974_b4 (f : ℝ × ℝ → ℝ)
(hfcontx : ∀ y : ℝ, Continuous (fun x => f ⟨x, y⟩))
(hfconty : ∀ x : ℝ, Continuous (fun y => f ⟨x, y⟩))
: ∃ g : ℕ → (ℝ × ℝ → ℝ), (∀ n : ℕ, Continuous (g n)) ∧ (∀ x y : ℝ, Tendsto (fun n => g n ⟨x, y⟩) atTop (𝓝 (f ⟨x, y⟩))) := by
  let r (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)
  let values (n : ℕ) (p : ℝ × ℝ) :=
    (fun t : ℝ => f (t, p.2)) '' Metric.ball p.1 (r n)
  have approx (n : ℕ) : ∃ g : C(ℝ × ℝ, ℝ),
      ∀ p, g p ∈ convexHull ℝ (values n p) := by
    apply exists_continuous_forall_mem_convex_of_local (fun p => convex_convexHull ℝ _)
    intro p
    have hr : 0 < r n := by unfold r; positivity
    refine ⟨Prod.fst ⁻¹' Metric.ball p.1 (r n),
      continuous_fst.continuousAt.preimage_mem_nhds (Metric.ball_mem_nhds _ hr),
      (fun q => f (p.1, q.2)), ((hfconty p.1).comp continuous_snd).continuousOn, ?_⟩
    intro q hq
    apply subset_convexHull ℝ (values n q)
    exact ⟨p.1, Metric.mem_ball.mpr (by rw [_root_.dist_comm]; exact Metric.mem_ball.mp hq), rfl⟩
  choose g hg using approx
  refine ⟨fun n => g n, fun n => (g n).continuous, ?_⟩
  intro x y
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  obtain ⟨δ, hδ, hd⟩ := Metric.continuousAt_iff.mp
    ((hfcontx y).continuousAt (x := x)) ε hε
  have ht : Tendsto r atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  filter_upwards [ht.eventually_lt_const hδ] with n hn
  have sub : values n (x, y) ⊆ Metric.ball (f (x, y)) ε := by
    rintro _ ⟨t, ht', rfl⟩
    exact Metric.mem_ball.mpr (hd ((Metric.mem_ball.mp ht').trans hn))
  exact Metric.mem_ball.mp (convexHull_min sub (convex_ball _ _) (hg n (x, y)))
