param(
  [Parameter(Mandatory = $true)]
  [int]$IssueNumber,

  [Parameter(Mandatory = $true)]
  [string]$Slug,

  [string]$BaseBranch = "main",

  [string]$WorktreesRoot = "../worktrees",

  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Get-SafeSlug {
  param([string]$Value)

  $safe = $Value.Trim().ToLowerInvariant()
  $safe = $safe -replace "[^a-z0-9]+", "-"
  $safe = $safe.Trim("-")

  if ([string]::IsNullOrWhiteSpace($safe)) {
    throw "Slug must contain at least one letter or number."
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

$repoRoot = (git rev-parse --show-toplevel).Trim()
$repoName = Split-Path $repoRoot -Leaf
$safeSlug = Get-SafeSlug -Value $Slug
$branchName = "issue-$IssueNumber-$safeSlug"
$resolvedRoot = [System.IO.Path]::GetFullPath((Join-Path $repoRoot $WorktreesRoot))
$worktreePath = Join-Path $resolvedRoot "$repoName-issue-$IssueNumber-$safeSlug"

Write-Host "Repository: $repoRoot"
Write-Host "Base branch: $BaseBranch"
Write-Host "Branch: $branchName"
Write-Host "Worktree: $worktreePath"

$existingBranch = git branch --list $branchName
if ($existingBranch) {
  throw "Branch '$branchName' already exists. Select the existing worktree or choose a different slug."
}

if (Test-Path -LiteralPath $worktreePath) {
  throw "Worktree path already exists: $worktreePath"
}

Invoke-Step "Create worktree root: $resolvedRoot" {
  New-Item -ItemType Directory -Force -Path $resolvedRoot | Out-Null
}

$baseRef = $BaseBranch
$hasOrigin = git remote | Where-Object { $_ -eq "origin" }
if ($hasOrigin) {
  Invoke-Step "Fetch latest refs" {
    git fetch origin
  }

  $remoteBase = "origin/$BaseBranch"
  $remoteBranch = git branch --remotes --list $remoteBase
  if ($remoteBranch) {
    $baseRef = $remoteBase
  }
}

Invoke-Step "Create worktree '$worktreePath' from '$baseRef'" {
  git worktree add -b $branchName $worktreePath $baseRef
}

Write-Host ""
Write-Host "Next:"
Write-Host "  cd `"$worktreePath`""
Write-Host "  Read AGENTS.md, docs/ORCHESTRATION.md, and docs/WORKTREES.md before editing."
