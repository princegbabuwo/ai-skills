param(
    [Parameter(Mandatory = $true)]
    [string]$RepoName,
    [string]$Owner,
    [ValidateSet("private", "public")]
    [string]$Visibility,
    [switch]$Personal,
    [switch]$UpgradeOnly,
    [string]$Description = ""
)

$ErrorActionPreference = "Stop"

# Resolve gh CLI path (fallback to standard Windows install path if not yet in PATH)
$gh = Get-Command gh -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue
if (-not $gh) {
    $defaultGh = "C:\Program Files\GitHub CLI\gh.exe"
    if (Test-Path $defaultGh) { $gh = $defaultGh }
}
if (-not $gh) {
    Write-Error "ERROR: GitHub CLI (gh) not found. Install gh and authenticate before running /create-repo."
    exit 1
}

# Load defaults from ../.env (gitignored local config)
$skillDir = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $skillDir ".env"
$envVars = @{}
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            $envVars[$parts[0].Trim()] = $parts[1].Trim()
        }
    }
}

if (-not $Visibility) {
    if ($envVars.ContainsKey("DEFAULT_VISIBILITY") -and $envVars["DEFAULT_VISIBILITY"]) {
        $Visibility = $envVars["DEFAULT_VISIBILITY"]
    } else {
        $Visibility = "private"
    }
}

if ($Personal) {
    $Owner = (& $gh api user --jq ".login").Trim()
} elseif (-not $Owner) {
    if ($envVars.ContainsKey("DEFAULT_GITHUB_ORG") -and $envVars["DEFAULT_GITHUB_ORG"]) {
        $Owner = $envVars["DEFAULT_GITHUB_ORG"]
    } else {
        $Owner = (& $gh api user --jq ".login").Trim()
    }
}

$fullRepo = "$Owner/$RepoName"
Write-Output "Target repository: $fullRepo ($Visibility)"

# Check if repository exists
& $gh repo view $fullRepo --json name 2>$null | Out-Null
$repoExists = ($LASTEXITCODE -eq 0)

if (-not $repoExists) {
    if ($UpgradeOnly) {
        Write-Error "ERROR: -UpgradeOnly was specified, but repository '$fullRepo' does not exist."
        exit 1
    }
    $descArg = if ($Description) { $Description } else { "$RepoName - Initialized via /create-repo" }
    & $gh repo create $fullRepo "--$Visibility" --description $descArg
    if ($LASTEXITCODE -ne 0) {
        Write-Error "ERROR: Failed to create repository '$fullRepo'. Verify your GitHub permissions/subscription and retry."
        exit 1
    }
}

# Enable auto-merge, squash merge, and auto branch deletion
$mergeSettings = @{
    allow_auto_merge       = $true
    allow_squash_merge     = $true
    delete_branch_on_merge = $true
} | ConvertTo-Json -Depth 5

$tmpMerge = Join-Path $env:TEMP "merge-$([guid]::NewGuid().ToString()).json"
try {
    [System.IO.File]::WriteAllText($tmpMerge, $mergeSettings, [System.Text.UTF8Encoding]::new($false))
    $mRes = & $gh api "repos/$fullRepo" -X PATCH --input $tmpMerge 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Could not update repository merge settings on $fullRepo : $($mRes -join ' ')"
    } else {
        Write-Output "Enabled allow_auto_merge, allow_squash_merge, and delete_branch_on_merge on $fullRepo."
    }
} finally {
    if (Test-Path $tmpMerge) { Remove-Item $tmpMerge -Force -ErrorAction SilentlyContinue }
}

# Check existing rulesets
$existingJson = & $gh api "repos/$fullRepo/rulesets" 2>&1
if ($LASTEXITCODE -ne 0) {
    $errText = $existingJson -join "`n"
    if ($errText -match "(?i)(402|403|upgrade to github|not available|plan|billing|subscription|forbidden)") {
        Write-Error "ERROR: GitHub ruleset creation failed due to account/subscription tier or permissions. Please fix your GitHub paid subscription / token permissions and re-run. (No free-tier fallback.) Details: $errText"
        exit 1
    }
    Write-Error "ERROR: Failed to query rulesets for '$fullRepo': $errText"
    exit 1
}

$existing = @($existingJson | ConvertFrom-Json)
$alreadyActive = $existing | Where-Object { $_.name -eq "Protect default branch" } | Select-Object -First 1

# Build ~DEFAULT_BRANCH ruleset (PR required, 0 approvals, codeowner review for CI/hooks, required ci-gate check, no force-push, no deletion)
$payload = @{
    name        = "Protect default branch"
    target      = "branch"
    enforcement = "active"
    conditions  = @{
        ref_name = @{
            include = @("~DEFAULT_BRANCH")
            exclude = @()
        }
    }
    rules = @(
        @{ type = "deletion" },
        @{ type = "non_fast_forward" },
        @{
            type = "pull_request"
            parameters = @{
                required_approving_review_count   = 0
                dismiss_stale_reviews_on_push     = $false
                require_code_owner_review         = $true
                require_last_push_approval        = $false
                required_review_thread_resolution = $false
            }
        },
        @{
            type = "required_status_checks"
            parameters = @{
                strict_required_status_checks_policy = $true
                required_status_checks = @(
                    @{ context = "ci-gate" }
                )
            }
        }
    )
} | ConvertTo-Json -Depth 10

$tmpFile = Join-Path $env:TEMP "ruleset-$([guid]::NewGuid().ToString()).json"
try {
    [System.IO.File]::WriteAllText($tmpFile, $payload, [System.Text.UTF8Encoding]::new($false))
    if ($alreadyActive) {
        $res = & $gh api "repos/$fullRepo/rulesets/$($alreadyActive.id)" -X PUT --input $tmpFile 2>&1
        $verb = "Updated"
    } else {
        $res = & $gh api "repos/$fullRepo/rulesets" -X POST --input $tmpFile 2>&1
        $verb = "Created"
    }
    if ($LASTEXITCODE -ne 0) {
        $errText = $res -join "`n"
        if ($errText -match "(?i)(402|403|upgrade to github|not available|plan|billing|subscription|forbidden)") {
            Write-Error "ERROR: GitHub ruleset creation failed due to account/subscription tier or permissions. Please fix your GitHub paid subscription / token permissions and re-run. (No free-tier fallback.) Details: $errText"
            exit 1
        }
        Write-Error "ERROR: Failed to apply ruleset on '$fullRepo': $errText"
        exit 1
    }
    Write-Output "$verb active ruleset 'Protect default branch' (with ci-gate required check & CODEOWNERS protection) on $fullRepo."
} finally {
    if (Test-Path $tmpFile) { Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue }
}
exit 0
