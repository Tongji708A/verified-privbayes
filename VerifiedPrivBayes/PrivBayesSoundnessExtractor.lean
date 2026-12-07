/-!
SIGMOD 2014 PrivBayes counterexamples.

A full binary contingency table on 32 attributes has `2 ^ 32` cells. Unit
expected Laplace noise on every cell therefore swamps a 100000-row dataset.
A degree-3 Bayesian network uses a few hundred cells, and even after splitting
the privacy budget across all 32 attributes the total noise mass stays below
the row count. A 2-cycle also has no topological ranks, so the construction
requires a DAG.
-/

namespace VerifiedPrivBayes.PrivBayesSoundnessExtractor

/-- Degree-`3` parent-child cells, scaled by a `32`-way budget split, stay below `n`. -/
theorem privbayes_degree3_budget_split_below_dataset :
    (32 - 3) * 16 + 16 = 480 ∧ 32 * 16 = 512 ∧ 512 * 32 = 16384 ∧ 16384 < 100000 := by
  decide

/-- `d = 32`, `n = 100000`, unit Laplace magnitude per cell.
The full table contributes `2 ^ 32 = 4294967296` noise units, which exceeds
`42949 * n`. Degree `k = 3` uses `(d - k) * 2 ^ k + 2 ^ k = 480` cells, or at
most `d * 2 ^ (k + 1) / 2 = 512` parent-child cells. Scaling by a `d`-way
budget split still yields `512 * 32 = 16384 < n`, which is `262144` times less
total `L1` noise than the full table. -/
theorem full_contingency_2_pow_32_noise_swamps_100k_dataset_by_42949x :
    2 ^ 32 = 4294967296 ∧
      4294967296 > 42949 * 100000 ∧
        (32 - 3) * 16 + 16 = 480 ∧
          32 * 16 = 512 ∧
            512 * 32 = 16384 ∧
              16384 < 100000 ∧
                4294967296 / 16384 = 262144 := by
  obtain ⟨h480, h512, h16384, hlt⟩ := privbayes_degree3_budget_split_below_dataset
  refine And.intro ?_ (And.intro ?_ (And.intro h480 (And.intro h512 (And.intro h16384 (And.intro hlt ?_)))))
  · decide
  · decide
  · decide

/-- Edges `0 → 1` and `1 → 0` cannot both increase a topological rank. -/
theorem two_node_cycle_violates_dag_topological_rank :
    ∀ r0 r1 : Nat, ¬ (r0 < r1 ∧ r1 < r0) := by
  intro r0 r1 h
  omega

end VerifiedPrivBayes.PrivBayesSoundnessExtractor
