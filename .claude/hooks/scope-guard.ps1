# PowerShell sibling of scope-guard.sh for Windows-only agent runtimes.
$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd()
$scope = $env:AGENT_WORKTREE_PATH
if ([string]::IsNullOrWhiteSpace($scope)) {
  Write-Host "scope-guard: AGENT_WORKTREE_PATH not set — allowing." -ForegroundColor Yellow
  exit 0
}
if ($input -match '"file_path"\s*:\s*"([^"]+)"') {
  $file = $matches[1]
  $absFile = [System.IO.Path]::GetFullPath($file)
  $absScope = [System.IO.Path]::GetFullPath($scope)
  if (-not $absFile.StartsWith($absScope, [System.StringComparison]::OrdinalIgnoreCase)) {
    Write-Host "scope-guard: refusing edit outside worktree." -ForegroundColor Red
    Write-Host "  file:     $absFile"
    Write-Host "  worktree: $absScope"
    exit 2
  }
}
exit 0
