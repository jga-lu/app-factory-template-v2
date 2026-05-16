param(
  [Parameter(Mandatory = $true)]
  [string]$Repo
)

$labels = @(
  @{ name = "epic"; color = "6f42c1"; description = "Product capability area spanning multiple stories." },
  @{ name = "agent-autonomous"; color = "0e8a16"; description = "Agents can complete this without human product input." },
  @{ name = "human-validation-required"; color = "fbca04"; description = "Human product validation is required before merge." },
  @{ name = "blocked-by-product-decision"; color = "d93f0b"; description = "Blocked until a human product decision is made." },
  @{ name = "test-first-required"; color = "1d76db"; description = "Work should start with a failing test or explicit validation scenario." },
  @{ name = "retrospective-improvement"; color = "5319e7"; description = "Proposed improvement to the app factory methodology." },
  @{ name = "parallel-safe"; color = "2ea44f"; description = "Work can proceed in a separate worktree with low integration risk." },
  @{ name = "integration-risk"; color = "b60205"; description = "Work touches shared contracts, schemas, auth, routing, dependencies, or deploy config." },
  @{ name = "needs-coordinator"; color = "c2e0c6"; description = "Work requires a landing order, contract owner, or cross-worktree integration plan." }
)

foreach ($label in $labels) {
  gh label create $label.name --repo $Repo --color $label.color --description $label.description --force
}
