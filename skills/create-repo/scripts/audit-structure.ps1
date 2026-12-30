param(
    [string]$RepoPath = (Get-Location).Path,
    [ValidateSet("auto", "ai-project", "python", "node-ts", "generic")]
    [string]$Archetype = "auto"
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path $RepoPath).Path

# Auto-detect archetype
if ($Archetype -eq "auto") {
    if ((Test-Path (Join-Path $root ".agents\skills")) -or (Test-Path (Join-Path $root "skills"))) {
        $Archetype = "ai-project"
    } elseif ((Test-Path (Join-Path $root "pyproject.toml")) -or (Test-Path (Join-Path $root "requirements.txt"))) {
        $Archetype = "python"
    } elseif (Test-Path (Join-Path $root "package.json")) {
        $Archetype = "node-ts"
    } else {
        $Archetype = "generic"
    }
}

$violations = New-Object System.Collections.Generic.List[object]
$warnings   = New-Object System.Collections.Generic.List[object]

# 1. Verify scratch/ exists and is gitignored
$scratchDir = Join-Path $root "scratch"
if (-not (Test-Path $scratchDir)) {
    $violations.Add([pscustomobject]@{ code = "missing_scratch_dir"; message = "Required gitignored scratch/ directory does not exist at repo root." })
}
$gitignorePath = Join-Path $root ".gitignore"
$gitignoreContent = if (Test-Path $gitignorePath) { Get-Content $gitignorePath -Raw } else { "" }
if ($gitignoreContent -notmatch '(?m)^/?scratch/?\s*$') {
    $violations.Add([pscustomobject]@{ code = "scratch_not_ignored"; message = "scratch/ must be listed in .gitignore." })
}

# 2. Check for stray scripts or installer/scratch markdown files in repo root
$rootFiles = @(Get-ChildItem -Path $root -File -Force | Where-Object {
    $_.Name -notin @(".gitignore", "README.md", "GEMINI.md", "AGENTS.md", "DIR_MAP.md", "env.example.md", ".env.example", ".env", "env.md", "package.json", "package-lock.json", "pnpm-lock.yaml", "tsconfig.json", "pyproject.toml", "requirements.txt")
})
foreach ($f in $rootFiles) {
    $ext = $f.Extension.ToLower()
    if ($Archetype -eq "ai-project" -and $ext -in @(".py", ".ps1", ".sh", ".js", ".ts")) {
        $violations.Add([pscustomobject]@{ code = "stray_root_script"; file = $f.Name; message = "Executable script '$($f.Name)' must live in scripts/ (or inside its skill's scripts/ folder)." })
    } elseif ($f.Name -match '(?i)(installer|scratch|tmp|temp|draft|debug)') {
        $violations.Add([pscustomobject]@{ code = "stray_root_file"; file = $f.Name; message = "Stray file '$($f.Name)' should be moved to scratch/ (gitignored)." })
    }
}

# 3. Verify no secrets or raw media binaries are staged
if (Test-Path (Join-Path $root ".git")) {
    $staged = @(git -C $root diff --cached --name-only 2>$null)
    foreach ($sf in $staged) {
        if ($sf -match '(?i)(^|/)(\.env|env\.md)$') {
            $violations.Add([pscustomobject]@{ code = "secret_staged"; file = $sf; message = "Secret file '$sf' is staged for commit." })
        }
        if ($sf -match '(?i)\.(mp4|mov|mkv|avi|webm|wav|mp3|m4a)$') {
            $warnings.Add([pscustomobject]@{ code = "media_staged"; file = $sf; message = "Large media binary '$sf' is staged for commit." })
        }
    }
}

# 4. For AI projects, check skills follow agentskills.io (SKILL.md present)
if ($Archetype -eq "ai-project") {
    $skillsRoots = @(
        (Join-Path $root ".agents\skills"),
        (Join-Path $root "skills")
    ) | Where-Object { Test-Path $_ }
    foreach ($sr in $skillsRoots) {
        $skillDirs = @(Get-ChildItem -Path $sr -Directory)
        foreach ($sd in $skillDirs) {
            if (-not (Test-Path (Join-Path $sd.FullName "SKILL.md"))) {
                $warnings.Add([pscustomobject]@{ code = "missing_skill_md"; file = $sd.Name; message = "Skill directory '$($sd.Name)' is missing SKILL.md." })
            }
        }
    }
}

$report = [pscustomobject]@{
    archetype  = $Archetype
    repoPath   = $root
    ok         = ($violations.Count -eq 0)
    violations = @($violations.ToArray())
    warnings   = @($warnings.ToArray())
}

Write-Output ($report | ConvertTo-Json -Depth 6)

if ($violations.Count -gt 0) {
    exit 1
}
exit 0
