import Mathlib

section

open Set Filter Topology Real

private def c82 (n : ℕ) := n - Nat.sqrt n
private def b82 (n : ℕ) :=
  if Nat.sqrt (n+1) = Nat.sqrt n then 2*c82 n else 2*Nat.sqrt n+1

private lemma step82 (n : ℕ) :
    (Nat.sqrt (n+1) = Nat.sqrt n ∧ c82 (n+1) = c82 n+1 ∧ b82 n = 2*c82 n) ∨
    (Nat.sqrt (n+1) = Nat.sqrt n+1 ∧ c82 (n+1) = c82 n ∧ b82 n = 2*Nat.sqrt n+1) := by
  have := Nat.sqrt_le_self n
  have : Nat.sqrt n ≤ Nat.sqrt (n+1) := Nat.sqrt_le_sqrt (Nat.le_succ n)
  have : Nat.sqrt (n+1) ≤ Nat.sqrt n+1 := Nat.sqrt_succ_le_succ_sqrt n
  unfold b82 c82
  split_ifs <;> omega

private lemma inj82 : Function.Injective b82 := by
  have hc : Monotone c82 := monotone_nat_of_le_succ (fun n => by
    rcases step82 n with h | h <;> omega)
  have h (i j : ℕ) (hij : i < j) : b82 i ≠ b82 j := by
    have := hc (show i+1 ≤ j from hij)
    have := Nat.sqrt_le_sqrt (show i+1 ≤ j from hij)
    rcases step82 i with h|h <;> rcases step82 j with h'|h' <;> omega
  intro i j he
  exact le_antisymm (le_of_not_gt fun h' => h _ _ h' he.symm) (le_of_not_gt fun h' => h _ _ h' he)

private lemma onto82 : Function.Surjective b82 := by
  have h (n : ℕ) : (∀ k < c82 n, ∃ j, b82 j = 2*k) ∧
      (∀ k < Nat.sqrt n, ∃ j, b82 j = 2*k+1) := by
    induction n with
    | zero => simp [c82]
    | succ n ih =>
      constructor
      · intro k hk
        by_cases he : k < c82 n
        · exact ih.1 k he
        exact ⟨n, by rcases step82 n with h|h <;> omega⟩
      · intro k hk
        by_cases he : k < Nat.sqrt n
        · exact ih.2 k he
        exact ⟨n, by rcases step82 n with h|h <;> omega⟩
  intro i
  let k := i/2
  have hh := h ((k+2)*(k+2))
  rw [Nat.sqrt_eq] at hh
  rcases (show i = 2*k ∨ i = 2*k+1 by dsimp [k]; omega) with he|he
  · rw [he]
    apply hh.1 k
    unfold c82
    rw [Nat.sqrt_eq]
    exact Nat.lt_sub_of_add_lt (by nlinarith)
  · rw [he]
    exact hh.2 k (by omega)

private lemma bij82 : BijOn (fun n => b82 (n-1)+1) (Ici 1) (Ici 1) := by
  refine ⟨fun _ _ => Nat.succ_pos _,?_,?_⟩
  · intro x hx y hy he
    simp only [mem_Ici] at hx hy
    have := inj82 (Nat.succ.inj he)
    omega
  · intro y hy
    obtain ⟨i,hi⟩ := onto82 (y-1)
    exact ⟨i+1,Nat.succ_pos _,by dsimp only; rw [Nat.add_sub_cancel,hi,Nat.sub_add_cancel hy]⟩

private lemma shift82 (x : ℕ → ℝ) (n : ℕ) :
    ∑ k ∈ Finset.Icc 1 n, x k = ∑ k ∈ Finset.range n, x (k+1) := by
  rw [← Finset.Ico_add_one_right_eq_Icc,Finset.sum_Ico_eq_sum_range]
  simp [add_comm]

private noncomputable def L82 (k : ℕ) := log (k+1:ℝ)
private noncomputable def a82 (k : ℕ) := 2 / (((k:ℝ)+1)*(1+L82 k))
private noncomputable def x82 (n : ℕ) :=
  if n%2 = 0 then a82 (n/2) else -(a82 (n/2)+a82 (n/2+1))/2

private lemma lp82 (k : ℕ) : 0 ≤ L82 k :=
  log_nonneg (by simp)
private lemma lm82 : Monotone L82 := by
  intro i j h
  apply log_le_log (by positivity)
  gcongr
private lemma ap82 (k : ℕ) : 0 < a82 k := by
  have := lp82 k
  unfold a82
  positivity
private lemma ad82 : StrictAnti a82 := by
  intro i j h
  have := lp82 i
  have hh := lm82 h.le
  unfold a82
  apply div_lt_div_of_pos_left (by norm_num) (by positivity)
  exact mul_lt_mul_of_pos_of_nonneg' (by exact_mod_cast Nat.succ_lt_succ h)
    (by linarith) (by positivity) (by positivity)

private lemma pos82 (k : ℕ) : x82 (2*k) = a82 k := by simp [x82]
private lemma neg82 (k : ℕ) : x82 (2*k+1) = -(a82 k+a82 (k+1))/2 := by
  simp [x82,show (2*k+1)/2=k by omega]

private lemma anti82 : StrictAntiOn (fun n : ℕ => |x82 (n-1)|) (Ici 1) := by
  have h : StrictAnti (fun n => |x82 n|) := by
    apply strictAnti_nat_of_succ_lt
    intro n
    obtain ⟨k,rfl|rfl⟩ : ∃ k, n = 2*k ∨ n = 2*k+1 := ⟨n/2,by omega⟩
    · rw [pos82,neg82,abs_of_pos (ap82 k),abs_of_neg (by linarith [ap82 k,ap82 (k+1)])]
      linarith [ad82 (Nat.lt_succ_self k)]
    · rw [show 2*k+1+1 = 2*(k+1) by omega,pos82,neg82,
        abs_of_pos (ap82 (k+1)),abs_of_neg (by linarith [ap82 k,ap82 (k+1)])]
      linarith [ad82 (Nat.lt_succ_self k)]
  intro i hi j _ hij
  simp only [mem_Ici] at hi
  exact h (by omega : i-1 < j-1)

private lemma limL82 : Tendsto L82 atTop atTop :=
  tendsto_log_atTop.comp (show Tendsto (fun k : ℕ => (k:ℝ)+1) atTop atTop from
    tendsto_atTop_mono (fun _ => le_add_of_nonneg_right zero_le_one) tendsto_natCast_atTop_atTop)

private lemma lim82 : Tendsto (fun k : ℕ => ((k:ℝ)+1)*a82 k) atTop (𝓝 0) := by
  have h : Tendsto (fun k => 1+L82 k) atTop atTop := tendsto_atTop_mono
    (fun k => le_add_of_nonneg_left zero_le_one) limL82
  refine (tendsto_const_nhds (x := (2:ℝ)) |>.div_atTop h).congr' ?_
  filter_upwards with k
  have := lp82 k
  dsimp [a82]
  field_simp

private lemma lima82 : Tendsto a82 atTop (𝓝 0) := by
  refine squeeze_zero (fun k => (ap82 k).le) (fun k => ?_) lim82
  nlinarith [show (0:ℝ) ≤ k by positivity,ap82 k]

private lemma half82 : Tendsto (fun k : ℕ => k/2) atTop atTop := by
  refine tendsto_atTop.2 (fun n => ?_)
  filter_upwards [eventually_ge_atTop (2*n)] with k hk using by omega

private lemma bound82 : Tendsto
    (fun n : ℕ => |(b82 (n-1)+1 : ℕ) - (n:ℤ)| * |x82 (n-1)|) atTop (𝓝 0) := by
  rw [← tendsto_add_atTop_iff_nat 1]
  have h := (lim82.comp half82).const_mul 2
  rw [mul_zero] at h
  refine squeeze_zero (fun n => by positivity) (fun n => ?_) h
  simp only [Nat.add_sub_cancel,Function.comp_apply]
  have hb : b82 n ≤ 2*n+1 := by
    have := Nat.sqrt_le_self n
    unfold b82 c82
    split_ifs <;> omega
  have hh : |((b82 n + 1:ℕ) : ℤ) - ((n+1:ℕ) : ℤ)| ≤ 2*((n/2:ℕ):ℤ) + 2 := by
    rw [abs_le]
    omega
  rw [← mul_assoc]
  apply mul_le_mul _ _ (abs_nonneg _) (by positivity)
  · have hc : (↑|((b82 n + 1:ℕ) : ℤ) - ((n+1:ℕ) : ℤ)| : ℝ) ≤ 2*((n/2:ℕ):ℝ)+2 := by
      have he := Int.cast_le (R := ℝ) |>.mpr hh
      push_cast at he ⊢
      exact he
    linarith
  obtain ⟨k,rfl|rfl⟩ : ∃ k, n = 2*k ∨ n = 2*k+1 := ⟨n/2,by omega⟩
  · simp [pos82,abs_of_pos (ap82 k)]
  · rw [neg82,abs_of_neg (by linarith [ap82 k,ap82 (k+1)]),show (2*k+1)/2=k by omega]
    linarith [ad82 (Nat.lt_succ_self k)]

private lemma even82 (n : ℕ) :
    (∑ j ∈ Finset.range (2*n), x82 j) = 1-a82 n/2 := by
  induction n with
  | zero => norm_num [a82,L82]
  | succ n ih =>
    rw [show 2*(n+1) = 2*n+1+1 by omega,Finset.sum_range_succ,Finset.sum_range_succ,
      ih,pos82,neg82]
    ring

private lemma series82 :
    Tendsto (fun n => ∑ k ∈ Finset.Icc 1 n, x82 (k-1)) atTop (𝓝 1) := by
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  have h := (lima82.comp half82).div_const 2
  rw [zero_div] at h
  refine h.congr' ?_
  filter_upwards with n
  rw [shift82,Real.norm_eq_abs]
  simp only [Nat.add_sub_cancel,Function.comp_apply]
  obtain ⟨k,rfl|rfl⟩ : ∃ k, n = 2*k ∨ n = 2*k+1 := ⟨n/2,by omega⟩
  · rw [even82,show 2*k/2=k by omega,abs_of_neg (by linarith [ap82 k])]
    ring
  rw [Finset.sum_range_succ,even82,pos82,show (2*k+1)/2=k by omega,
    abs_of_pos (by linarith [ap82 k])]
  ring

private lemma reorder82 (n : ℕ) :
    ∑ k ∈ Finset.range n, x82 (b82 k) = (∑ k ∈ Finset.range (c82 n), a82 k) +
      ∑ k ∈ Finset.range (Nat.sqrt n), x82 (2*k+1) := by
  induction n with
  | zero => simp [c82]
  | succ n ih =>
    rw [Finset.sum_range_succ,ih]
    rcases step82 n with ⟨h₁,h₂,h₃⟩|⟨h₁,h₂,h₃⟩
    · rw [h₁,h₂,h₃,pos82,Finset.sum_range_succ]
      ring
    · rw [h₁,h₂,h₃,Finset.sum_range_succ]
      ring

private lemma pair82 (n : ℕ) :
    (∑ k ∈ Finset.range n, a82 k) + (∑ k ∈ Finset.range n, x82 (2*k+1)) =
    1-a82 n/2 := by
  induction n with
  | zero => norm_num [a82,L82]
  | succ n ih =>
    rw [Finset.sum_range_succ,Finset.sum_range_succ,neg82]
    linarith

private lemma logstep82 {k m : ℕ} (h : k ≤ m) :
    2 * (L82 (k+1) - L82 k) ≤ (1+L82 m)*a82 k := by
  have h₁ : L82 (k+1) - L82 k ≤ 1 / (k+1:ℝ) := by
    unfold L82
    rw [← log_div (by positivity) (by positivity)]
    apply (log_le_sub_one_of_pos (by positivity)).trans
    push_cast
    field_simp
    linarith
  have hp := lp82 k
  calc
    _ ≤ 2*(1/(k+1:ℝ)) := by linarith
    _ = (1+L82 k)*a82 k := by unfold a82; field_simp
    _ ≤ _ := mul_le_mul_of_nonneg_right (by linarith [lm82 h]) (ap82 k).le

private lemma logsum82 {n m : ℕ} (hn : 4 ≤ n) (hL : 1 ≤ L82 n) (hm : m = n*n-n) :
    1/3 ≤ ∑ k ∈ Finset.Ico n m, a82 k := by
  have hnm : n ≤ m := by rw [hm]; exact Nat.le_sub_of_add_le (by nlinarith)
  have hr : (n:ℝ)*(n:ℝ)-(n:ℝ) = m := by
    rw [hm,Nat.cast_sub (Nat.le_mul_self _),Nat.cast_mul]
  have hn' : (4:ℝ) ≤ n := by exact_mod_cast hn
  have ht : ((n:ℝ)+1)^3 ≤ ((m:ℝ)+1)^2 := by
    have hh : ((n:ℝ)+1)^2 ≤ 2*((m:ℝ)+1) := by nlinarith
    have hi : 4*((n:ℝ)+1) ≤ ((n:ℝ)+1)^2 := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_right hi (sq_nonneg ((n:ℝ)+1)),
      pow_le_pow_left₀ (sq_nonneg ((n:ℝ)+1)) hh 2]
  have hlog : 3*L82 n ≤ 2*L82 m := by
    have hl := log_le_log (by positivity) ht
    rw [log_pow,log_pow] at hl
    norm_num at hl
    exact hl
  have hb := Finset.sum_le_sum (s := Finset.Ico n m)
    (fun k hk => logstep82 (Finset.mem_Ico.mp hk).2.le)
  rw [← Finset.mul_sum,← Finset.mul_sum,Finset.sum_Ico_eq_sub _ hnm,
    Finset.sum_range_sub,Finset.sum_range_sub] at hb
  apply le_of_mul_le_mul_left _ (show 0 < 1+L82 m by linarith)
  linarith

end

open Set Function Filter Topology Polynomial Real
abbrev putnam_1982_a6_solution : Prop := False

theorem putnam_1982_a6 :
  (∀ b : ℕ → ℕ,
    ∀ x : ℕ → ℝ,
      BijOn b (Ici 1) (Ici 1) →
      StrictAntiOn (fun n : ℕ => |x n|) (Ici 1) →
      Tendsto (fun n : ℕ => |b n - (n : ℤ)| * |x n|) atTop (𝓝 0) →
      Tendsto (fun n : ℕ => ∑ k ∈ Finset.Icc 1 n, x k) atTop (𝓝 1) →
      Tendsto (fun n : ℕ => ∑ k ∈ Finset.Icc 1 n, x (b k)) atTop (𝓝 1))
  ↔ putnam_1982_a6_solution := by
  refine iff_false_intro ?_
  intro hall
  have h := hall _ _ bij82 anti82 bound82 series82
  have ht : Tendsto (fun n : ℕ => n*n) atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_mul_self n) tendsto_id
  obtain ⟨n,hn,hl,ha,hb⟩ := ((eventually_ge_atTop 4).and
    ((limL82.eventually (eventually_ge_atTop 1)).and
      ((lima82.eventually (gt_mem_nhds (by norm_num : (0:ℝ) < 1/6))).and
      ((h.comp ht).eventually (gt_mem_nhds (by norm_num : (1:ℝ) < 7/6)))))).exists
  simp only [Function.comp_apply,shift82,Nat.add_sub_cancel] at hb
  rw [reorder82,Nat.sqrt_eq] at hb
  have hm : c82 (n*n) = n*n-n := by rw [c82,Nat.sqrt_eq]
  have hnm : n ≤ c82 (n*n) := by rw [hm]; exact Nat.le_sub_of_add_le (by nlinarith)
  have hs := logsum82 hn hl hm
  rw [Finset.sum_Ico_eq_sub _ hnm] at hs
  linarith [pair82 n]
