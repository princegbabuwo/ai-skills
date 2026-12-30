param(
    [string]$RepoPath = (Get-Location).Path,
    [string]$Branch = "main",
    [switch]$ReviewBranch,
    [switch]$Apply
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path $RepoPath).Path

Write-Output "Fetching origin/$Branch ..."
git -C $root fetch origin $Branch
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to fetch origin/$Branch."
    exit 1
}

$incoming = @(git -C $root log "$Branch..origin/$Branch" --oneline 2>$null)
if ($incoming.Count -eq 0 -or ($incoming.Count -eq 1 -and -not $incoming[0])) {
    Write-Output "Local '$Branch' is already up to date with origin/$Branch."
    exit 0
}

Write-Output ""
Write-Output "=== Incoming Commits ($($incoming.Count)) ==="
$incoming | ForEach-Object { Write-Output "  $_" }

$files = @(git -C $root diff --name-only "$Branch..origin/$Branch" 2>$null | Where-Object { $_ })
$groups = @{
    "SKILL.md / Skills"     = @($files | Where-Object { $_ -match '(^|/)(skills|\.agents/skills)/' })
    "Scripts"               = @($files | Where-Object { $_ -match '^scripts/' })
    "Brand Assets"          = @($files | Where-Object { $_ -match '^brand_assets/' })
    "Workflows / Hooks"     = @($files | Where-Object { $_ -match '^(\.github/|\.agents/hooks/)' })
    "Other"                 = @($files | Where-Object { $_ -notmatch '(^|/)(skills|\.agents/skills)/' -and $_ -notmatch '^(scripts/|brand_assets/|\.github/|\.agents/hooks/)' })
}

Write-Output ""
Write-Output "=== Changed Files by Area ==="
foreach ($k in $groups.Keys) {
    $list = $groups[$k]
    if ($list.Count -gt 0) {
        Write-Output "[$k] ($($list.Count))"
        $list | ForEach-Object { Write-Output "  - $_" }
    }
}

if ($ReviewBranch) {
    Write-Output ""
    Write-Output "=== Preparing Sandbox Branch: review/incoming-$Branch ==="
    git -C $root checkout -B "review/incoming-$Branch" "origin/$Branch"
    $auditScript = Join-Path $root ".agents\hooks\audit-structure.ps1"
    if (Test-Path $auditScript) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $auditScript -RepoPath $root
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "audit-structure.ps1 reported violations on incoming branch."
        }
    }
    $pyFiles = @($files | Where-Object { $_ -match '^scripts/.*\.py$' -and (Test-Path (Join-Path $root $_)) })
    if ($pyFiles.Count -gt 0 -and (Get-Command python -ErrorAction SilentlyContinue)) {
        foreach ($pf in $pyFiles) {
            python -m py_compile (Join-Path $root $pf)
        }
        Write-Output "Python py_compile completed on $($pyFiles.Count) script(s)."
    }
}

if ($Apply) {
    $dirty = git -C $root status --porcelain
    if ($dirty) {
        Write-Error "Working tree has uncommitted changes. Commit or stash before -Apply."
        exit 1
    }
    git -C $root checkout $Branch
    git -C $root merge --ff-only "origin/$Branch"
    Write-Output "Updated local '$Branch' to origin/$Branch."
}
exit 0
