param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$Output = (Join-Path (Split-Path -Parent $PSScriptRoot) 'offline\PDFSmartRouter.json')
)
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\')
$excluded = @('.git', 'node_modules', 'private', 'test-data')
$forbidden = @('.pdf', '.pfile', '.ppdf', '.pem', '.pfx', '.p12', '.key', '.log')
$dirs = New-Object 'System.Collections.Generic.List[string]'
$files = New-Object 'System.Collections.Generic.List[object]'
function Walk([string]$folder) {
    foreach ($item in (Get-ChildItem -LiteralPath $folder -Force | Sort-Object Name)) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse points cannot be packaged.' }
        $relative = $item.FullName.Substring($Root.Length + 1).Replace('\', '/')
        if ($item.PSIsContainer) {
            if ($item.Name -in $excluded) { continue }
            $dirs.Add($relative)
            Walk $item.FullName
        } else {
            if ($relative -in @('offline/PDFSmartRouter.json', 'offline/SHA256SUMS.txt')) { continue }
            if ($item.Extension.ToLowerInvariant() -in $forbidden -or $item.Name -match '^(\.env|id_rsa|id_ed25519)' -or $item.Name -match '\.local\.') { throw "Forbidden file: $relative" }
            $bytes = [IO.File]::ReadAllBytes($item.FullName)
            $sha = [Security.Cryptography.SHA256]::Create()
            try { $digest = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant() }
            finally { $sha.Dispose() }
            $files.Add([ordered]@{ path = $relative; size = $bytes.Length; sha256 = $digest; contentBase64 = [Convert]::ToBase64String($bytes) })
        }
    }
}
Walk $Root
$package = [ordered]@{
    schemaVersion = 1
    projectName = 'PDFSmartRouter'
    directories = @($dirs | Sort-Object)
    files = @($files | Sort-Object { $_.path })
}
$json = ConvertTo-Json -InputObject $package -Depth 10 -Compress
$parent = Split-Path -Parent $Output
if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
[IO.File]::WriteAllText($Output, $json, (New-Object System.Text.UTF8Encoding($false)))
$digest = (Get-FileHash -LiteralPath $Output -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText((Join-Path $parent 'SHA256SUMS.txt'), "$digest  PDFSmartRouter.json`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Exported $($files.Count) files and $($dirs.Count) directories to $Output"