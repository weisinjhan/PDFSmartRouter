param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Destination,
    [switch]$VerifyOnly
)
$ErrorActionPreference = 'Stop'
function CheckPath([string]$path) {
    if ([string]::IsNullOrWhiteSpace($path) -or $path.Contains('\') -or $path.StartsWith('/') -or $path.Contains(':')) { throw 'Unsafe relative path.' }
    foreach ($part in $path.Split('/')) {
        if ($part -in @('', '.', '..') -or $part -match '[<>:"|?*\x00-\x1f]' -or $part.EndsWith(' ') -or $part.EndsWith('.') -or $part -match '^(?i:(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9]))(\.|$)') { throw 'Unsafe path component.' }
    }
}
$pkg = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Source).Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
if ($pkg.schemaVersion -ne 1 -or $pkg.projectName -cne 'PDFSmartRouter' -or $null -eq $pkg.directories -or $null -eq $pkg.files) { throw 'Invalid package schema.' }
$seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
$directories = New-Object 'System.Collections.Generic.List[string]'
$items = New-Object 'System.Collections.Generic.List[object]'
foreach ($dir in $pkg.directories) {
    if ($dir -isnot [string]) { throw 'Invalid directory.' }
    CheckPath $dir
    if (-not $seen.Add("d/$dir")) { throw 'Duplicate directory.' }
    $directories.Add($dir)
}
foreach ($file in $pkg.files) {
    if ($file.path -isnot [string] -or $file.size -isnot [long] -and $file.size -isnot [int] -or $file.sha256 -notmatch '^[0-9a-f]{64}$' -or $file.contentBase64 -isnot [string]) { throw 'Invalid file record.' }
    CheckPath $file.path
    if (-not $seen.Add("f/$($file.path)")) { throw 'Duplicate file.' }
    if ($seen.Contains("d/$($file.path)")) { throw 'File/directory conflict.' }
    $parts = $file.path.Split('/')
    for ($i = 1; $i -lt $parts.Length; $i++) {
        $parent = $parts[0..($i - 1)] -join '/'
        if (-not $seen.Contains("d/$parent")) { throw 'Missing parent directory.' }
    }
    $data = [Convert]::FromBase64String($file.contentBase64)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $actual = [BitConverter]::ToString($sha.ComputeHash($data)).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
    if ($data.Length -ne $file.size -or $actual -cne $file.sha256) { throw 'File integrity check failed.' }
    $items.Add([pscustomobject]@{ path = $file.path; data = $data })
}
foreach ($dir in $directories) { if ($seen.Contains("f/$dir")) { throw 'File/directory conflict.' } }
foreach ($dir in $directories) {
    $parts = $dir.Split('/')
    for ($i = 1; $i -lt $parts.Length; $i++) {
        $parent = $parts[0..($i - 1)] -join '/'
        if (-not $seen.Contains("d/$parent") -or $seen.Contains("f/$parent")) { throw 'Missing or conflicting parent directory.' }
    }
}
if ($VerifyOnly) { Write-Host "Verified $($items.Count) files and $($directories.Count) directories."; return }
if (Test-Path -LiteralPath $Destination) { throw 'Destination must not exist.' }
$destinationFull = [IO.Path]::GetFullPath($Destination)
# Do not follow an existing junction or symbolic link in the destination's ancestry.
$ancestor = [IO.Path]::GetDirectoryName($destinationFull)
while ($ancestor) {
    if (Test-Path -LiteralPath $ancestor) {
        $entry = Get-Item -LiteralPath $ancestor -Force
        if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Destination parent is a reparse point.' }
    }
    $next = [IO.Path]::GetDirectoryName($ancestor)
    if ($next -eq $ancestor) { break }
    $ancestor = $next
}
New-Item -ItemType Directory -Path $destinationFull -Force | Out-Null
foreach ($dir in $directories) { New-Item -ItemType Directory -Path (Join-Path $destinationFull ($dir.Replace('/', '\'))) -Force | Out-Null }
foreach ($item in $items) { [IO.File]::WriteAllBytes((Join-Path $destinationFull ($item.path.Replace('/', '\'))), $item.data) }
Write-Host "Restored $($items.Count) files and $($directories.Count) directories to $destinationFull"