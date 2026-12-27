[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LogPath,
    [string]$MutationId = 'M03',
    [string]$OutputPath = 'docs/quality/mutation-report.md'
)
$ErrorActionPreference = 'Stop'
$resolved = (Resolve-Path -LiteralPath $LogPath).Path
$lines = [IO.File]::ReadAllLines($resolved)
function Get-Section([string]$start, [string]$end) {
    $a = -1; $b = $lines.Count
    for ($i=0; $i -lt $lines.Count; $i++) {
        if ($a -lt 0 -and $lines[$i] -match $start) { $a=$i; continue }
        if ($a -ge 0 -and $lines[$i] -match $end) { $b=$i; break }
    }
    if ($a -lt 0 -or $b -le $a+1) { return ,@() }
    return ,@($lines[($a+1)..($b-1)])
}
function Get-ExitCode([string[]]$section) {
    $codes = @($section | Select-String -Pattern 'Exit code:\s*(\d+)' |
        ForEach-Object { [int]$_.Matches[0].Groups[1].Value })
    if ($codes.Count -eq 0) { return $null }
    return $codes[-1]
}
function Test-Passed([string[]]$section) {
    return [bool]($section -match 'All tests passed!')
}
$idPattern = [regex]::Escape($MutationId)
$mutantMarker = "=== $idPattern MUTANT ==="
$resultMarker = "=== $idPattern RESULT ==="
$before = Get-Section '=== BASELINE BEFORE MUTATION ===' $mutantMarker
$mutant = Get-Section $mutantMarker 'Original source restored'
$after = Get-Section '=== BASELINE AFTER RESTORE ===' $resultMarker
$beforeCode = Get-ExitCode $before
$mutantCode = Get-ExitCode $mutant
$afterCode = Get-ExitCode $after
$hashOk = [bool]($lines -match 'Original source restored\.\s*SHA256:\s*OK')
$assertions = @($mutant | Select-String -Pattern '^\s*Expected:|^\s*Actual:' |
    ForEach-Object { $_.Line.Trim() })
$failed = @($mutant | Select-String -Pattern '\[E\]|Some tests failed' |
    ForEach-Object { $_.Line.Trim() })
$counts = @($mutant | Select-String -Pattern '\+(\d+)\s+-(\d+):\s+Some tests failed' |
    ForEach-Object { $_.Matches[0] })
$status = 'INCONCLUSIVE'
$reason = 'Missing or inconsistent evidence.'
if ($beforeCode -eq 0 -and $afterCode -eq 0 -and $null -ne $mutantCode -and
    (Test-Passed $before) -and (Test-Passed $after) -and $hashOk) {
    if ($mutantCode -eq 0 -and (Test-Passed $mutant) -and $assertions.Count -eq 0) {
        $status='SURVIVED'
        $reason='Both baselines passed; the mutant also passed.'
    } elseif ($mutantCode -ne 0 -and $assertions.Count -gt 0 -and $failed.Count -gt 0) {
        $status='KILLED'
        $reason='Both baselines passed; the mutant produced test failures and assertion mismatches.'
    }
}
$summary = if ($counts.Count -gt 0) { $counts[-1].Value } else { 'Not available' }
$dir = Split-Path -Parent $OutputPath
if ($dir) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$report = @(
    "# Mutation report - $MutationId", '',
    "- Status: **$status**", "- Reason: $reason", "- Source log: $resolved",
    "- Baseline before exit: $beforeCode", "- Mutant exit: $mutantCode",
    "- Baseline after exit: $afterCode", "- Source restoration SHA256: $hashOk",
    "- Mutant summary: $summary", '', '## Assertion evidence', ''
)
if ($assertions.Count -eq 0) { $report += 'No Expected/Actual assertion pairs found.' }
else { $report += @('```text') + $assertions + @('```') }
$report += @('', '## Failure evidence', '')
if ($failed.Count -eq 0) { $report += 'No failure lines found.' }
else { $report += @('```text') + $failed + @('```') }
[IO.File]::WriteAllText([IO.Path]::GetFullPath($OutputPath),
    ($report -join [Environment]::NewLine), [Text.UTF8Encoding]::new($false))
Write-Host "$MutationId : $status - $reason"
Write-Host "Report: $OutputPath"
if ($status -eq 'INCONCLUSIVE') { exit 2 }
exit 0
