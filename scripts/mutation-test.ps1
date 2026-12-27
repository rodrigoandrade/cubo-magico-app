[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('M01','M02','M03','M04')]
    [string]$MutationId,
    [string]$LogPath,
    [string]$ReportPath
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$source = (Resolve-Path (Join-Path $root 'lib\puzzle_engine\application\services\cube_move_engine.dart')).Path
$parser = (Resolve-Path (Join-Path $PSScriptRoot 'mutation-report.ps1')).Path
if (-not $LogPath) { $LogPath = Join-Path $root "mutation-$($MutationId.ToLower())-result.txt" }
if (-not $ReportPath) { $ReportPath = Join-Path $root "docs\quality\mutation-testing\$MutationId.md" }
$log = [IO.Path]::GetFullPath($LogPath)
if ($log.Contains('"') -or $log.Contains('%') -or $log.Contains('!')) {
    throw 'Unsupported character in log path.'
}
$utf8 = [Text.UTF8Encoding]::new($false)
$bytes = [IO.File]::ReadAllBytes($source)
$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $source).Hash
$text = [IO.File]::ReadAllText($source)
$patterns = @{
    clockwise = '(?m)^([ \t]*MoveDirection\.clockwise\s*=>\s*)-normalSign(\s*,)'
    counter = '(?m)^([ \t]*MoveDirection\.counterClockwise\s*=>\s*)normalSign(\s*,)'
    double = '(?m)^([ \t]*MoveDirection\.doubleTurn\s*=>\s*)2(\s*,)'
}
$replacements = @{ clockwise='normalSign'; counter='-normalSign'; double='-normalSign' }
$targets = switch ($MutationId) {
    'M01' { 'clockwise' }
    'M02' { 'counter' }
    'M03' { 'clockwise'; 'counter' }
    'M04' { 'double' }
}
$mutated = $text
foreach ($target in $targets) {
    $rx = [regex]::new($patterns[$target])
    if ($rx.Matches($mutated).Count -ne 1) {
        throw "Expected exactly one original mapping for $target; no mutation applied."
    }
    $mutated = $rx.Replace($mutated, ('${1}' + $replacements[$target] + '${2}'), 1)
}
if ($mutated -eq $text) { throw 'Mutation did not change source.' }
[IO.File]::WriteAllText($log, "=== BASELINE BEFORE MUTATION ===`r`n", $utf8)
function Add-Log([string]$line) {
    [IO.File]::AppendAllText($log, ($line + "`r`n"), $utf8)
}
function Run-Suite {
    Push-Location $root
    try {
        & cmd.exe /d /c "flutter test --reporter expanded >> `"$log`" 2>&1"
        $code = $LASTEXITCODE
    } finally { Pop-Location }
    Add-Log "Exit code: $code"
    return $code
}
$before = Run-Suite
if ($before -ne 0) {
    Get-Content -LiteralPath $log
    throw "Initial baseline failed ($before); mutation was not applied."
}
Add-Log "=== $MutationId MUTANT ==="
$restoreOk = $false
$runError = $null
try {
    [IO.File]::WriteAllText($source, $mutated, $utf8)
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $source).Hash -eq $hash) {
        throw 'Mutation verification failed.'
    }
    $null = Run-Suite
} catch {
    $runError = $_
} finally {
    [IO.File]::WriteAllBytes($source, $bytes)
    $restoreOk = (Get-FileHash -Algorithm SHA256 -LiteralPath $source).Hash -eq $hash
    if ($restoreOk) { Add-Log 'Original source restored. SHA256: OK.' }
    else { Add-Log 'Original source restored. SHA256: FAILED.' }
}
if (-not $restoreOk) { throw 'Source restoration hash mismatch. Stop and inspect the file.' }
Add-Log '=== BASELINE AFTER RESTORE ==='
$after = Run-Suite
Add-Log "=== $MutationId RESULT ==="
Get-Content -LiteralPath $log
if ($runError) { throw $runError }
if ($after -ne 0) { throw "Restored baseline failed ($after)." }
$reportFull = if ([IO.Path]::IsPathRooted($ReportPath)) {
    [IO.Path]::GetFullPath($ReportPath)
} else { [IO.Path]::GetFullPath((Join-Path $root $ReportPath)) }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $parser `
    -LogPath $log -MutationId $MutationId -OutputPath $reportFull
$parserCode = $LASTEXITCODE
if ($parserCode -ne 0) { exit 2 }
$report = [IO.File]::ReadAllText($reportFull)
if ($report -match '- Status: \*\*KILLED\*\*') { exit 0 }
if ($report -match '- Status: \*\*SURVIVED\*\*') { exit 3 }
exit 2
