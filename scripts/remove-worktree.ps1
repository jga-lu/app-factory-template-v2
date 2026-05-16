param(
  [int]$IssueNumber,

  [string]$Slug,

  [string]$Path,

  [string]$WorktreesRoot = "../worktrees",

  [switch]$Prune,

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
$resolvedRoot = [System.IO.Path]::GetFullPath((Join-Path $repoRoot $WorktreesRoot))

if ([string]::IsNullOrWhiteSpace($Path)) {
  if (-not $IssueNumber -or [string]::IsNullOrWhiteSpace($Slug)) {
    throw "Provide either -Path or both -IssueNumber and -Slug."
  }

  $safeSlug = Get-SafeSlug -Value $Slug
  $Path = Join-Path $resolvedRoot "$repoName-issue-$IssueNumber-$safeSlug"
}

$target = [System.IO.Path]::GetFullPath($Path)
$rootWithSeparator = $resolvedRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar

if (-not $target.StartsWith($rootWithSeparator, [System.StringComparison]::OrdinalIgnoreCase)) {
  throw "Refusing to remove worktree outside '$resolvedRoot': $target"
}

Write-Host "Repository: $repoRoot"
Write-Host "Worktree root: $resolvedRoot"
Write-Host "Target: $target"

if (-not (Test-Path -LiteralPath $target) -and -not $DryRun) {
  throw "Worktree path does not exist: $target"
}

if (Test-Path -LiteralPath $target) {
  $status = git -C $target status --porcelain
  if ($status) {
    throw "Refusing to remove worktree with uncommitted changes: $target"
  }
} elseif ($DryRun) {
  Write-Host "Dry run: target does not exist yet, so status check is skipped."
}

Invoke-Step "Remove worktree: $target" {
  git worktree remove $target
}

if ($Prune) {
  Invoke-Step "Prune stale worktree metadata" {
    git worktree prune
  }
}
