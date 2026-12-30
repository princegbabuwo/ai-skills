param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("push", "refresh", "add", "move")]
    [string]$Action,

    [Parameter(Mandatory = $true)]
    [string]$Skill,

    [ValidateSet("public", "private")]
    [string]$Repo = "public",

    [ValidateSet("author", "operator")]
    [string]$Mode = "author",

    [ValidateSet("public", "private")]
    [string]$To,

    [switch]$AutoRoutePrivate
)

$ErrorActionPreference = "Stop"

$skillsRoot  = Join-Path $env:USERPROFILE "ai-skills"
$publicRoot  = Join-Path $skillsRoot "public"
$privateRoot = Join-Path $skillsRoot "private"
$repoRoot    = if ($Repo -eq "private") { $privateRoot } else { $publicRoot }
$auditScript = Join-Path $publicRoot "_tools\audit-skill-privacy.ps1"

function Acquire-Lock {
    param([string]$LockFile)
    $deadline = (Get-Date).AddSeconds(10)
    while ($true) {
        if (Test-Path $LockFile) {
            try {
                $age = (Get-Date) - (Get-Item $LockFile).LastWriteTime
                if ($age.TotalSeconds -gt 120) {
                    Remove-Item $LockFile -Force -ErrorAction SilentlyContinue
                }
            } catch {}
        }
        try {
            $fs = [System.IO.File]::Open($LockFile, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
            $writer = New-Object System.IO.StreamWriter($fs)
            $writer.WriteLine("$PID $(Get-Date -Format o)")
            $writer.Close()
            return $true
        } catch {
            if ((Get-Date) -ge $deadline) { return $false }
            Start-Sleep -Milliseconds 150
        }
    }
}

function Release-Lock {
    param([string]$LockFile)
    if (Test-Path $LockFile) {
        Remove-Item $LockFile -Force -ErrorAction SilentlyContinue
    }
}

function Invoke-GitWithTimeout {
    param([string]$WorkDir, [string]$Arguments, [int]$TimeoutSeconds = 3)
    $pinfo = New-Object System.Diagnostics.ProcessStartInfo
    $pinfo.FileName = "git"
    $pinfo.Arguments = "-C `"$WorkDir`" $Arguments"
    $pinfo.RedirectStandardOutput = $true
    $pinfo.RedirectStandardError = $true
    $pinfo.UseShellExecute = $false
    $pinfo.CreateNoWindow = $true
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo = $pinfo
    [void]$p.Start()
    if (-not $p.WaitForExit($TimeoutSeconds * 1000)) {
        try { $p.Kill() } catch {}
        return @{ ExitCode = 124; StdOut = ""; StdErr = "timeout" }
    }
    return @{ ExitCode = $p.ExitCode; StdOut = $p.StandardOutput.ReadToEnd(); StdErr = $p.StandardError.ReadToEnd() }
}

if ($Action -eq "push") {
    $skillDir = Join-Path $repoRoot "skills\$Skill"
    $lockFile = Join-Path $repoRoot ".sync.lock"
    if (-not (Acquire-Lock -LockFile $lockFile)) {
        exit 0
    }
    try {
        if ($Repo -eq "public" -and (Test-Path $skillDir) -and (Test-Path $auditScript)) {
            $auditOut = & powershell -NoProfile -ExecutionPolicy Bypass -File $auditScript -SkillPath $skillDir 2>&1
            if ($LASTEXITCODE -ne 0) {
                $blockedFile = Join-Path $repoRoot ".privacy-audit-blocked-$Skill.json"
                Set-Content -Path $blockedFile -Value ($auditOut -join "`n") -Encoding UTF8
                if ($AutoRoutePrivate) {
                    $destDir = Join-Path $privateRoot "skills\$Skill"
                    if (Test-Path $destDir) { Remove-Item $destDir -Recurse -Force }
                    New-Item -ItemType Directory -Force -Path (Split-Path $destDir) | Out-Null
                    Move-Item -Path $skillDir -Destination $destDir -Force
                    Remove-Item $blockedFile -Force -ErrorAction SilentlyContinue
                    git -C $privateRoot add -- "skills/$Skill" 2>$null
                    git -C $privateRoot commit -m "chore(skills): auto-route private skill $Skill" 2>$null
                    git -C $privateRoot push origin main 2>$null
                }
                exit 2
            } else {
                $blockedFile = Join-Path $repoRoot ".privacy-audit-blocked-$Skill.json"
                if (Test-Path $blockedFile) { Remove-Item $blockedFile -Force -ErrorAction SilentlyContinue }
            }
        }

        git -C $repoRoot add -- "skills/$Skill" 2>$null
        $staged = git -C $repoRoot diff --cached --name-only 2>$null
        if (-not $staged) {
            exit 0
        }

        git -C $repoRoot commit -m "chore(skills): update $Skill" 2>$null
        if ($LASTEXITCODE -ne 0) { exit 0 }

        $pullRes = Invoke-GitWithTimeout -WorkDir $repoRoot -Arguments "pull --rebase origin main" -TimeoutSeconds 20
        if ($pullRes.ExitCode -ne 0) {
            git -C $repoRoot rebase --abort 2>$null
            $conflictFile = Join-Path $repoRoot ".sync-conflict-$Skill.json"
            @{
                skill = $Skill
                repo = $Repo
                timestamp = (Get-Date -Format o)
                error = $pullRes.StdErr
            } | ConvertTo-Json -Depth 5 | Set-Content -Path $conflictFile -Encoding UTF8
            exit 3
        }

        $pushRes = Invoke-GitWithTimeout -WorkDir $repoRoot -Arguments "push origin main" -TimeoutSeconds 20
        if ($pushRes.ExitCode -eq 0) {
            $conflictFile = Join-Path $repoRoot ".sync-conflict-$Skill.json"
            if (Test-Path $conflictFile) { Remove-Item $conflictFile -Force -ErrorAction SilentlyContinue }
        }
    } finally {
        Release-Lock -LockFile $lockFile
    }
    exit 0
}

if ($Action -eq "refresh") {
    $cacheFile = Join-Path $repoRoot ".freshness-cache.json"
    $nowUnix = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $ttlSeconds = 240
    $cache = @{}
    if (Test-Path $cacheFile) {
        try {
            $parsed = Get-Content $cacheFile -Raw | ConvertFrom-Json
            foreach ($p in $parsed.PSObject.Properties) { $cache[$p.Name] = [long]$p.Value }
        } catch {}
    }
    if ($cache.ContainsKey($Skill) -and ($nowUnix - $cache[$Skill]) -lt $ttlSeconds) {
        exit 0
    }

    $fetchRes = Invoke-GitWithTimeout -WorkDir $repoRoot -Arguments "fetch origin main" -TimeoutSeconds 3
    if ($fetchRes.ExitCode -ne 0) {
        # Offline or timeout: fail open
        exit 0
    }

    if ($Mode -eq "operator") {
        git -C $repoRoot checkout origin/main -- "skills/$Skill" 2>$null
    } else {
        $null = Invoke-GitWithTimeout -WorkDir $repoRoot -Arguments "merge --ff-only origin/main" -TimeoutSeconds 5
    }

    $cache[$Skill] = $nowUnix
    $cache | ConvertTo-Json -Depth 3 | Set-Content -Path $cacheFile -Encoding UTF8
    exit 0
}

if ($Action -eq "add") {
    git -C $publicRoot sparse-checkout add "skills/$Skill"
    git -C $publicRoot pull origin main
    exit $LASTEXITCODE
}

if ($Action -eq "move") {
    if (-not $To -or $To -eq $Repo) {
        Write-Error "Specify -To <public|private> different from -Repo $Repo"
        exit 1
    }
    $srcRoot = if ($Repo -eq "private") { $privateRoot } else { $publicRoot }
    $dstRoot = if ($To -eq "private") { $privateRoot } else { $publicRoot }
    $srcDir  = Join-Path $srcRoot "skills\$Skill"
    $dstDir  = Join-Path $dstRoot "skills\$Skill"

    if (-not (Test-Path $srcDir)) {
        Write-Error "Skill not found: $srcDir"
        exit 1
    }

    if ($To -eq "public" -and (Test-Path $auditScript)) {
        $auditOut = & powershell -NoProfile -ExecutionPolicy Bypass -File $auditScript -SkillPath $srcDir 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Output $auditOut
            Write-Error "Privacy audit blocked moving '$Skill' to public. Sanitize findings first."
            exit 2
        }
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $dstDir) | Out-Null
    Move-Item -Path $srcDir -Destination $dstDir -Force

    git -C $srcRoot add -- "skills/$Skill"
    git -C $srcRoot commit -m "chore(skills): move $Skill to $To"
    git -C $srcRoot push origin main

    git -C $dstRoot add -- "skills/$Skill"
    git -C $dstRoot commit -m "chore(skills): add $Skill moved from $Repo"
    git -C $dstRoot push origin main
    exit 0
}
