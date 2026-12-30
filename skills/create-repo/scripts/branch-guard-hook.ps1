$ErrorActionPreference = "SilentlyContinue"

# Read PreToolUse JSON payload from stdin
$rawInput = [Console]::In.ReadToEnd()
if (-not $rawInput) {
    Write-Output '{"decision":"allow"}'
    exit 0
}

try {
    $payload = $rawInput | ConvertFrom-Json
} catch {
    Write-Output '{"decision":"allow"}'
    exit 0
}

$cmd = [string]$payload.toolCall.args.CommandLine
$cwd = [string]$payload.cwd
if (-not $cwd) { $cwd = (Get-Location).Path }

# Allow bypass during initial repo bootstrap lock
if (Test-Path (Join-Path $cwd ".agents\.bootstrap-lock")) {
    Write-Output '{"decision":"allow"}'
    exit 0
}

# Only inspect git commit / git push commands (ignore --help)
if ($cmd -match '(?i)\bgit\s+(commit|push)\b' -and $cmd -notmatch '--help') {
    $branch = (& git -C $cwd rev-parse --abbrev-ref HEAD 2>$null)
    if ($branch) { $branch = $branch.Trim() }
    if ($branch -in @("main", "master")) {
        $resp = @{
            decision = "deny"
            reason   = "Direct commits/pushes to '$branch' are forbidden by .agents/hooks.json. Run: git checkout -b <person>/<short-topic>"
        } | ConvertTo-Json -Compress
        Write-Output $resp
        exit 0
    }
}

Write-Output '{"decision":"allow"}'
exit 0
