param(
  [Parameter(Mandatory=$true)][string]$Owner,
  [Parameter(Mandatory=$true)][string]$Name,
  [ValidateSet('private','public')][string]$Visibility = 'private'
)
$ErrorActionPreference = 'Stop'

$visFlag = if ($Visibility -eq 'public') { '--public' } else { '--private' }
$repo = "$Owner/$Name"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw "gh CLI is required" }

# Safety guard: refuse to run outside the template folder
if (-not (Test-Path 'AGENTS.md') -or -not (Test-Path '.github') -or -not (Test-Path 'package.json')) {
  Write-Host 'ERROR: this script must be run from the unzipped app-factory-template-v2 folder.' -ForegroundColor Red
  Write-Host ('  Current dir: ' + (Get-Location))
  Write-Host '  Expected files in current dir: AGENTS.md, package.json, and a .github directory.'
  Write-Host '  cd into the unzipped template folder and try again.'
  exit 1
}

gh auth status | Out-Null

Write-Host "==> Creating repo $repo"
gh repo create $repo $visFlag --description 'App factory template v2 - PRD-first, agent-orchestrated, governance-enforced.' --disable-wiki

Write-Host '==> Initialising local git and pushing'
if (-not (Test-Path '.git')) { git init -b main }
git add -A
git -c user.email='bot@local' -c user.name='publish-template' commit -m 'Initial template v2' 2>$null
if (git remote 2>$null | Where-Object { $_ -eq "origin" }) { git remote remove origin }
git remote add origin "https://github.com/$repo.git"
git push -u origin main

Write-Host '==> Marking as template repo'
gh repo edit $repo --template

Write-Host '==> Enabling secret scanning + push protection (may require GHAS on private repos)'
try {
  gh api -X PATCH "repos/$repo" -f security_and_analysis.secret_scanning.status=enabled -f security_and_analysis.secret_scanning_push_protection.status=enabled | Out-Null
} catch { Write-Host '    (skipped)' -ForegroundColor Yellow }

Write-Host '==> Applying labels'
node scripts/apply-github-labels.mjs --repo $repo

Write-Host '==> Importing branch ruleset for main'
gh api -X POST "repos/$repo/rulesets" --input .github/rulesets/main.json | Out-Null

Write-Host "==> Creating 'launch' Environment with required reviewer ($Owner)"
$reviewerId = gh api "users/$Owner" --jq '.id'
gh api -X PUT "repos/$repo/environments/launch" `
  -F "wait_timer=0" `
  -F "reviewers[][type]=User" `
  -F "reviewers[][id]=$reviewerId" | Out-Null

Write-Host '==> Setting APP_FACTORY_GITHUB_TOKEN secret'
Write-Host "Paste a fine-grained PAT scoped to $Owner with Administration:write + Contents:write + Issues:write."
Write-Host '(If you do not have a PAT ready, press Ctrl+C now - everything above already completed.)'
$token = Read-Host -AsSecureString 'Token'
$plain = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($token))
$plain | gh secret set APP_FACTORY_GITHUB_TOKEN --repo $repo --body -

Write-Host ''
Write-Host "Done. Template URL: https://github.com/$repo"
