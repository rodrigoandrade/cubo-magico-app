# Cubo Magico - M03: invert both quarter-turn directions.
# Run from the Flutter project root.
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '..\lib\puzzle_engine\application\services\cube_move_engine.dart'
$source = (Resolve-Path -LiteralPath $source).Path
$backup = Join-Path ([IO.Path]::GetTempPath()) ("cubo-m03-{0}.bak" -f [guid]::NewGuid())
$original = [IO.File]::ReadAllBytes($source)
[IO.File]::WriteAllBytes($backup, $original)
$originalHash = (Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash
$encoding = [Text.UTF8Encoding]::new($false, $true)
$text = $encoding.GetString($original)
$hadBom = $text.Length -gt 0 -and [int]$text[0] -eq 0xFEFF
if ($hadBom) { $text = $text.Substring(1) }
$pattern = 'MoveDirection\.clockwise\s*=>\s*-normalSign\s*,\s*MoveDirection\.counterClockwise\s*=>\s*normalSign\s*,'
$directionMatches = [regex]::Matches($text, $pattern)
if ($directionMatches.Count -ne 1) {
    Remove-Item -LiteralPath $backup
    throw "Expected exactly one original direction block; found $($directionMatches.Count). No mutation applied."
}
function Invoke-Suite([string]$name) {
    Write-Host "`n=== $name ===" -ForegroundColor Cyan
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & flutter test --reporter expanded 2>&1 | ForEach-Object {
            Write-Host "$_"
        }
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousPreference
    }
    Write-Host "Exit code: $code"
    return $code
}
$baseline = $null
$mutant = $null
$final = $null
$problem = $null
try {
    $baseline = Invoke-Suite 'BASELINE BEFORE MUTATION'
    if ($baseline -ne 0) { throw 'Baseline failed; mutant was not applied.' }
    $m = $directionMatches[0]
    $block = [regex]::new('=>\s*-normalSign').Replace($m.Value, '=> normalSign', 1)
    $block = [regex]::new('(counterClockwise\s*=>\s*)normalSign').Replace($block, '${1}-normalSign', 1)
    $mutated = $text.Substring(0,$m.Index) + $block + $text.Substring($m.Index+$m.Length)
    $newBytes = $encoding.GetBytes($mutated)
    if ($hadBom) {
        $bom = [byte[]](0xEF,0xBB,0xBF)
        $newBytes = $bom + $newBytes
    }
    [IO.File]::WriteAllBytes($source, $newBytes)
    Write-Host 'M03 mutation applied: clockwise and counterclockwise swapped.' -ForegroundColor Yellow
    $mutant = Invoke-Suite 'M03 MUTANT'
} catch {
    $problem = $_
} finally {
    try {
        [IO.File]::WriteAllBytes($source, $original)
        $restoredHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
        if ($restoredHash -ne $originalHash) { throw 'SHA256 mismatch!' }
        Write-Host 'Original source restored. SHA256: OK.' -ForegroundColor Green
        Remove-Item -LiteralPath $backup -ErrorAction SilentlyContinue
    } catch {
        Write-Host "RESTORE FAILED. Backup: $backup" -ForegroundColor Red
        throw
    }
}
if ($problem) { throw $problem }
$final = Invoke-Suite 'BASELINE AFTER RESTORE'
Write-Host "`n=== M03 RESULT ===" -ForegroundColor Cyan
if ($final -ne 0) {
    Write-Host 'INCONCLUSIVE: restored baseline failed.' -ForegroundColor Red
    exit 2
}
if ($mutant -eq 0) {
    Write-Host 'SURVIVED: all tests passed with inverted directions.' -ForegroundColor Yellow
    exit 1
}
Write-Host 'NONZERO - REVIEW: mutant failed. Confirm assertion failures in tests.' -ForegroundColor Yellow
Write-Host 'If reference tests failed with facelet mismatches: M03 KILLED.' -ForegroundColor Green
exit 0
