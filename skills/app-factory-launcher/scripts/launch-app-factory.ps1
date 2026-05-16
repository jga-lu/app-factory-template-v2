param(
  [Parameter(Mandatory = $true)]
  [string]$AppName,

  [string]$Owner = "jga-lu",

  [ValidateSet("private", "public")]
  [string]$Visibility = "private",

  [string]$TemplateRepo = "jga-lu/app-factory-template",

  [string]$ClonePath,

  [string]$PrdPath,

  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Get-SafeRepoName {
  param([string]$Value)

  $safe = $Value.Trim().ToLowerInvariant()
  $safe = $safe -replace "[^a-z0-9._-]+", "-"
  $safe = $safe.Trim("-")

  if ([string]::IsNullOrWhiteSpace($safe)) {
    throw "AppName must contain at least one letter or number."
  }

  return $safe
}

function Invoke-Step {
  param(
    [string]$Description,
    [scriptblock]$Action
  )

  Write-Host $Description

  if (-not $DryRun) {
    & $Action
  }
}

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

$repoName = Get-SafeRepoName -Value $AppName
$fullRepo = "$Owner/$repoName"
$visibilityFlag = if ($Visibility -eq "public") { "--public" } else { "--private" }
$repoUrl = "https://github.com/$fullRepo"
$cloneTarget = $null

if ($ClonePath) {
  $cloneRoot = [System.IO.Path]::GetFullPath($ClonePath)
  $cloneTarget = Join-Path $cloneRoot $repoName
}

Write-Host "App name: $AppName"
Write-Host "Repository: $fullRepo"
Write-Host "Template: $TemplateRepo"
Write-Host "Visibility: $Visibility"
if ($cloneTarget) {
  Write-Host "Local clone: $cloneTarget"
}
if ($PrdPath) {
  Write-Host "PRD source: $PrdPath"
}

if (-not $DryRun) {
  gh auth status | Out-Null
}

Invoke-Step "Create repository from template: $fullRepo" {
  gh repo create $fullRepo --template $TemplateRepo $visibilityFlag
}

foreach ($label in $labels) {
  Invoke-Step "Apply label: $($label.name)" {
    gh label create $label.name --repo $fullRepo --color $label.color --description $label.description --force
  }
}

if ($cloneTarget) {
  if (Test-Path -LiteralPath $cloneTarget) {
    throw "Clone target already exists: $cloneTarget"
  }

  Invoke-Step "Create clone parent: $cloneRoot" {
    New-Item -ItemType Directory -Force -Path $cloneRoot | Out-Null
  }

  Invoke-Step "Clone repository locally" {
    gh repo clone $fullRepo $cloneTarget
  }

  if ($PrdPath) {
    $resolvedPrdPath = [System.IO.Path]::GetFullPath($PrdPath)
    if (-not (Test-Path -LiteralPath $resolvedPrdPath)) {
      throw "PRD file does not exist: $resolvedPrdPath"
    }

    Invoke-Step "Write PRD into docs/PRD.md" {
      Copy-Item -LiteralPath $resolvedPrdPath -Destination (Join-Path $cloneTarget "docs/PRD.md") -Force
      git -C $cloneTarget add docs/PRD.md
      git -C $cloneTarget commit -m "Add initial PRD"
      git -C $cloneTarget push
    }
  }
} elseif ($PrdPath) {
  Write-Host "PRD file was provided, but no ClonePath was set. Skipping PRD write because the repo was created cloud-only."
}

$issueBody = @"
This repository was created from the app-factory template.

Next steps:

- Define or review docs/PRD.md.
- Do not start implementation until the PRD is approved.
- After approval, convert the PRD into epics, features, user stories, acceptance criteria, test scenarios, and GitHub issues.
- Use one issue, one branch, one worktree, and one pull request.

Template source: $TemplateRepo
"@

Invoke-Step "Create starter PRD issue" {
  gh issue create --repo $fullRepo --title "Define and approve PRD" --body $issueBody --label "human-validation-required"
}

Write-Host ""
Write-Host "Launched: $repoUrl"
if ($cloneTarget) {
  Write-Host "Local path: $cloneTarget"
}
Write-Host "Next: open the repo in Codex and start with docs/PRD.md."

