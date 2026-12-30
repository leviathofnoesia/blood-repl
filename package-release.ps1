param([string]$Executable = "$PSScriptRoot\blood-repl.exe")
$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $Executable).Path
$banner = & $exe --version
if ($LASTEXITCODE -or $banner -notmatch '^blood-repl (\d+\.\d+\.\d+(?:-[a-zA-Z0-9.-]+)?)$') {
    throw 'Cannot identify the Blood REPL executable'
}
$version = $Matches[1]
$source = [IO.File]::ReadAllText("$PSScriptRoot\src\main.blood")
if (!$source.Contains('VERSION: str = "' + $version + '"')) { throw 'Executable and source versions differ' }
$dist = Join-Path $PSScriptRoot 'dist'
[void][IO.Directory]::CreateDirectory($dist)
$name = "blood-repl-$version-windows-x64.zip"
$archive = Join-Path $dist $name
$entries = @('LICENSE','README.md','docs/hero.svg','docs/session.svg','COMPATIBILITY.md','THIRD_PARTY_NOTICES.md',
    'vendor/psychoscript/LICENSE','vendor/regex/LICENSE','vendor/regex/UNICODE-LICENSE.txt',
    'vendor/regex/THIRD-PARTY-NOTICES.md')
$files = [ordered]@{ 'blood-repl.exe' = $exe }
foreach ($entry in $entries) {
    $files[$entry] = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot $entry)).Path
}
$tmp = Join-Path $dist ([guid]::NewGuid().ToString('N') + '.tmp')
try {
    $zip = [IO.Compression.ZipFile]::Open($tmp, 'Create')
    try {
        foreach ($entry in $files.Keys) {
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$files[$entry],$entry,'Optimal')
        }
    } finally { $zip.Dispose() }
    $zip = [IO.Compression.ZipFile]::OpenRead($tmp)
    try {
        foreach ($entry in $files.Keys) {
            $stream = $zip.GetEntry($entry).Open()
            try { $actual = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream)) }
            finally { $stream.Dispose() }
            if ($actual -ne (Get-FileHash -LiteralPath $files[$entry] -Algorithm SHA256).Hash) {
                throw "Archive verification failed for $entry"
            }
        }
    } finally { $zip.Dispose() }
    [IO.File]::Move($tmp,$archive,$true)
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
}
$digest = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
"$digest  $name" | Set-Content -LiteralPath "$archive.sha256" -Encoding ascii
Get-Item -LiteralPath $archive, "$archive.sha256" | Select-Object Name, Length
