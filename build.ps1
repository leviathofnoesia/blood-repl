param([string]$Output = "$PSScriptRoot\blood-repl.exe", [string]$Compiler = 'blood', [switch]$Dev)
$ErrorActionPreference = 'Stop'
$previous = $env:LINK
$storage = Join-Path ([IO.Path]::GetTempPath()) ("br-" + [guid]::NewGuid().ToString('N') + ".obj")
Push-Location -LiteralPath $PSScriptRoot
try {
    $clang = (Get-Command clang.exe -ErrorAction SilentlyContinue).Source
    if (!$clang) { $clang = "$env:ProgramFiles\LLVM\bin\clang.exe" }
    # Only storage, no instructions. All exported functions are implemented in Blood.
    @"
.bss
.balign 16
.globl br_state
br_state:
.zero 520
"@ | & $clang --target=x86_64-pc-windows-msvc -x assembler -c - -o $storage
    if ($LASTEXITCODE) { throw 'Could not reserve the callback state block' }
    $exports = foreach ($file in Get-ChildItem -LiteralPath src -File -Filter '*.blood') {
        foreach ($match in [regex]::Matches([IO.File]::ReadAllText($file.FullName),'@export\("([A-Za-z0-9_]+)"\)')) {
            '/export:' + $match.Groups[1].Value
        }
    }
    $env:LINK = @($previous, ('"' + $storage + '"'), '/export:br_state,DATA',
        '/nodefaultlib:msvcrt /nodefaultlib:vcruntime /nodefaultlib:libucrt /defaultlib:ucrt',
        ($exports -join ' ')) -join ' '
    $mode = if ($Dev) { '--dev' } else { '--release' }
    & $Compiler build blood_repl.main --offline --all-errors $mode -o $Output
    if ($LASTEXITCODE) { throw 'Blood REPL build failed' }
} finally {
    $env:LINK = $previous
    Pop-Location
    if (Test-Path -LiteralPath $storage) { Remove-Item -LiteralPath $storage -Force }
}
