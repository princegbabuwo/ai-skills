param(
    [Parameter(Mandatory = $true)]
    [string]$SkillPath,
    [string]$BlocklistPath = (Join-Path $env:USERPROFILE ".gemini\config\privacy-blocklist.txt")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $SkillPath)) {
    Write-Output "[]"
    exit 0
}

$resolvedSkill = (Resolve-Path $SkillPath).Path
$blockTerms = @()
if (Test-Path $BlocklistPath) {
    $blockTerms = @(Get-Content $BlocklistPath | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") })
}

# Patterns that must never appear in public skills
$regexRules = @(
    @{ Name = "secret_github_token"; Pattern = '\b(ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b' },
    @{ Name = "secret_openai_key";   Pattern = '\bsk-[A-Za-z0-9_-]{20,}\b' },
    @{ Name = "secret_aws_key";      Pattern = '\bAKIA[0-9A-Z]{16}\b' },
    @{ Name = "secret_private_key";  Pattern = '-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----' },
    @{ Name = "hardcoded_win_user";  Pattern = '(?i)C:\\Users\\(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+' },
    @{ Name = "hardcoded_mac_user";  Pattern = '/Users/(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+' },
    @{ Name = "hardcoded_lnx_user";  Pattern = '/home/(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+' },
    @{ Name = "personal_email";      Pattern = '(?i)(?<!\w)(?!git@github\.com\b)[A-Za-z0-9._%+-]+@(?!example\.com\b|domain\.com\b|your-company\.com\b)[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b' },
    @{ Name = "private_ipv4";        Pattern = '\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b' }
)

$findings = New-Object System.Collections.Generic.List[object]

$files = @(Get-ChildItem -Path $resolvedSkill -Recurse -File | Where-Object {
    $name = $_.Name
    if ($name -eq ".env" -or ($name.EndsWith(".env") -and $name -ne ".env.example")) { return $false }
    if ($_.FullName -match '\\\.git\\|\\__pycache__\\') { return $false }
    return $true
})

foreach ($file in $files) {
    $ext = $file.Extension.ToLower()
    if ($ext -in @(".png", ".jpg", ".jpeg", ".webp", ".gif", ".ico", ".pdf", ".zip", ".mp4", ".mov", ".wav", ".mp3")) {
        continue
    }
    $relPath = $file.FullName.Substring($resolvedSkill.Length).TrimStart('\', '/')
    $lines = @(Get-Content -Path $file.FullName -ErrorAction SilentlyContinue)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = [string]$lines[$i]
        $lineNum = $i + 1

        foreach ($rule in $regexRules) {
            $m = [regex]::Match($line, $rule.Pattern)
            if ($m.Success) {
                $findings.Add([pscustomobject]@{
                    file    = $relPath
                    line    = $lineNum
                    pattern = $rule.Name
                    match   = $m.Value
                })
            }
        }

        foreach ($term in $blockTerms) {
            $escaped = [regex]::Escape($term)
            if ($line -match "(?i)$escaped") {
                $findings.Add([pscustomobject]@{
                    file    = $relPath
                    line    = $lineNum
                    pattern = "blocklist_term"
                    match   = $term
                })
            }
        }
    }
}

$json = ConvertTo-Json -InputObject @($findings.ToArray()) -Depth 5
Write-Output $json

if ($findings.Count -gt 0) {
    exit 1
}
exit 0
