param([string]$Root = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$files = Get-ChildItem -LiteralPath $Root -Recurse -File -Force | Where-Object {
    $_.FullName -notmatch '[\\/](\.git|node_modules|private|test-data)[\\/]'
}
$badNames = $files | Where-Object { $_.Extension -match '^\.(pdf|pfile|ppdf|pfx|p12|pem|key|log)$' -or $_.Name -match '^\.env' }
if ($badNames) { throw 'Forbidden file type present. Do not publish.' }
$email = '[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}'
$tokens = '(?i)(ghp_[a-z0-9]{20,}|github_pat_[a-z0-9_]{20,}|-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----|https?://[^/\s]+\.(?:internal|corp|local)(?:/|\b))'
$matches = 0
foreach ($file in $files) {
    if ($file.Extension -notin @('.md','.js','.html','.css','.json','.ps1','.txt','.gitattributes','.gitignore')) { continue }
    $text = [IO.File]::ReadAllText($file.FullName)
    if ([regex]::IsMatch($text, $email, 'IgnoreCase') -or [regex]::IsMatch($text, $tokens)) {
        # Do not echo sensitive matches to logs.
        Write-Warning "Potential private information in $($file.FullName.Substring($Root.Length + 1))"
        $matches++
    }
}
if ($matches) { throw "Privacy scan failed for $matches file(s)." }
Write-Host "Heuristic privacy scan passed for $($files.Count) files. Manual review is still required."