param(
  [switch]$Porcelain
)

$ErrorActionPreference = "Stop"

if ($Porcelain) {
  git worktree list --porcelain
  exit $LASTEXITCODE
}

$lines = git worktree list --porcelain
$items = @()
$current = @{}

foreach ($line in $lines) {
  if ([string]::IsNullOrWhiteSpace($line)) {
    if ($current.Count -gt 0) {
      $items += [pscustomobject]$current
      $current = @{}
    }
    continue
  }

  $parts = $line.Split(" ", 2)
  $key = $parts[0]
  $value = if ($parts.Length -gt 1) { $parts[1] } else { $true }
  $current[$key] = $value
}

if ($current.Count -gt 0) {
  $items += [pscustomobject]$current
}

$items | Select-Object worktree, HEAD, branch, bare, detached, prunable | Format-Table -AutoSize

