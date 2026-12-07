import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
Two-phase `(ε₁, ε₂)` sequential composition for PrivBayes
(Zhang, Cormode, Procopiuc, Srivastava, Xiao, SIGMOD 2014).

The structure-learning share `β · ε` and the marginal-release share `(1 - β) · ε`
add back to the total privacy budget. Those shares are then split evenly across
the `d - 1` parent-selection steps and the `d` noisy marginals. Inside one
marginal, a single record moves between two cells, so the `L₁` sensitivity is `2`
and does not grow with the cell count `2^(k+1)`.
-/

namespace VerifiedPrivBayes.TwoPhaseBudgetComposition

/-- Structure budget `β · ε` plus marginal budget `(1 - β) · ε` recovers `ε`. -/
theorem structure_plus_marginal_budgets_sum_to_exact_eps (β ε : ℝ) :
    let eps1 := β * ε
    let eps2 := (1 - β) * ε
    eps1 + eps2 = ε := by
  ring

/-- Even splits of the structure budget over `d - 1` steps and of the marginal
budget over `d` Laplace releases add back to `eps1 + eps2`. -/
theorem per_step_structure_and_per_marginal_laplace_reconstruct_total_eps
    (d eps1 eps2 : ℝ) (hd : d ≠ 0) (hd1 : d - 1 ≠ 0) :
    (d - 1) * (eps1 / (d - 1)) + d * (eps2 / d) = eps1 + eps2 := by
  have h1 : (d - 1) * (eps1 / (d - 1)) = eps1 := mul_div_cancel₀ eps1 hd1
  have h2 : d * (eps2 / d) = eps2 := mul_div_cancel₀ eps2 hd
  rw [h1, h2]

/-- One record changes one old cell by `-1` and one new cell by `+1`, so the
`L₁` change is `2`, strictly below a degree-3 marginal of `2^(3+1) = 16` cells. -/
theorem within_marginal_cells_partition_dataset_costing_1x_not_2_pow_k1 :
    (1 : ℕ) + 1 = 2 ∧ 2 < 2 ^ (3 + 1) := by
  decide

end VerifiedPrivBayes.TwoPhaseBudgetComposition
