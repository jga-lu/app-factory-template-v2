param(
  [string]$Repo = "jga-lu/app-factory-template",

  [string]$SecretName = "APP_FACTORY_GITHUB_TOKEN",

  [string]$TokenEnvVar,

  [string]$TokenPath,

  [switch]$UseCurrentGhToken,

  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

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

$sources = @()
if ($UseCurrentGhToken) { $sources += "current gh token" }
if ($TokenEnvVar) { $sources += "environment variable" }
if ($TokenPath) { $sources += "token file" }

if ($sources.Count -gt 1) {
  throw "Choose only one token source: -UseCurrentGhToken, -TokenEnvVar, or -TokenPath."
}

Write-Host "Repository: $Repo"
Write-Host "Secret: $SecretName"

Invoke-Step "Verify GitHub CLI authentication" {
  gh auth status | Out-Null
}

if ($DryRun) {
  if ($sources.Count -eq 0) {
    Write-Host "Dry run: no token source selected. Without a token source, gh secret set would prompt for the secret value."
  } else {
    Write-Host "Dry run: would set $SecretName from $($sources[0])."
  }
  Write-Host "Dry run: would verify secret with gh secret list."
  exit 0
}

if ($UseCurrentGhToken) {
  Write-Host "Setting secret from current GitHub CLI token. The token will not be printed."
  $token = gh auth token
  if ([string]::IsNullOrWhiteSpace($token)) {
    throw "gh auth token returned an empty token."
  }
  gh secret set $SecretName --repo $Repo --body $token
} elseif ($TokenEnvVar) {
  Write-Host "Setting secret from environment variable '$TokenEnvVar'. The token will not be printed."
  $token = [Environment]::GetEnvironmentVariable($TokenEnvVar)
  if ([string]::IsNullOrWhiteSpace($token)) {
    throw "Environment variable '$TokenEnvVar' is empty or not set."
  }
  gh secret set $SecretName --repo $Repo --body $token
} elseif ($TokenPath) {
  $resolvedTokenPath = [System.IO.Path]::GetFullPath($TokenPath)
  Write-Host "Setting secret from token file '$resolvedTokenPath'. The token will not be printed."
  if (-not (Test-Path -LiteralPath $resolvedTokenPath)) {
    throw "Token file does not exist: $resolvedTokenPath"
  }
  $token = Get-Content -LiteralPath $resolvedTokenPath -Raw
  if ([string]::IsNullOrWhiteSpace($token)) {
    throw "Token file is empty: $resolvedTokenPath"
  }
  gh secret set $SecretName --repo $Repo --body $token.Trim()
} else {
  Write-Host "No token source selected. GitHub CLI will prompt for the secret value."
  gh secret set $SecretName --repo $Repo
}

$secretList = gh secret list --repo $Repo --app actions
if ($secretList -notmatch "(?m)^$([Regex]::Escape($SecretName))\s") {
  throw "Secret '$SecretName' was not found after setup."
}

Write-Host "Secret '$SecretName' is configured for $Repo."
