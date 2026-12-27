[CmdletBinding()]
param(
    [string]$ParserPath
)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($ParserPath)) {
    $ParserPath = Join-Path $PSScriptRoot 'mutation-report.ps1'
}
$ParserPath = (Resolve-Path -LiteralPath $ParserPath).Path
$fixtureDir = Join-Path ([IO.Path]::GetTempPath()) ("cubo-parser-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $fixtureDir | Out-Null
$passed = 0
$failed = 0

$goodBefore = @('All tests passed!', 'Exit code: 0')
$goodAfter = @('All tests passed!', 'Exit code: 0')
$killed = @('reference test [E]', 'Expected: red', 'Actual: blue',
            '+0 -1: Some tests failed', 'Exit code: 1')
$survived = @('All tests passed!', 'Exit code: 0')
$errorBody = @('Error: simulated compilation failure', 'Exit code: 1')

$cases = @(
    @{ Name='KILLED mutation'; Body=$killed; Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='KILLED'; Code=0 },
    @{ Name='SURVIVED mutation'; Body=$survived; Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='SURVIVED'; Code=0 },
    @{ Name='Compilation error'; Body=$errorBody; Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Failed baseline'; Body=$killed; Before=@('Some tests failed','Exit code: 1'); After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Missing SHA256'; Body=$killed; Before=$goodBefore; After=$goodAfter; Restore='Original source restored.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Invalid restoration'; Body=$killed; Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: FAILED.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Missing mutant exit code'; Body=@('reference test [E]','Expected: red','Actual: blue','+0 -1: Some tests failed'); Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Missing assertion evidence'; Body=@('reference test [E]','+0 -1: Some tests failed','Exit code: 1'); Before=$goodBefore; After=$goodAfter; Restore='Original source restored. SHA256: OK.'; Expected='INCONCLUSIVE'; Code=2 },
    @{ Name='Incomplete log'; Body=@(); Before=$goodBefore; After=@(); Restore=''; Expected='INCONCLUSIVE'; Code=2 }
)

try {
    for ($i = 0; $i -lt $cases.Count; $i++) {
        $c = $cases[$i]
        $log = Join-Path $fixtureDir "case-$i.txt"
        $report = Join-Path $fixtureDir "case-$i.md"
        $lines = @('=== BASELINE BEFORE MUTATION ===') + $c.Before +
                 @('=== M03 MUTANT ===') + $c.Body
        if ($c.Restore) {
            $lines += @($c.Restore, '=== BASELINE AFTER RESTORE ===') +
                      $c.After + @('=== M03 RESULT ===')
        }
        [IO.File]::WriteAllLines($log, [string[]]$lines, [Text.UTF8Encoding]::new($false))
        $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ParserPath `
            -LogPath $log -MutationId M03 -OutputPath $report 2>&1
        $code = $LASTEXITCODE
        $statusOk = $false
        if (Test-Path -LiteralPath $report) {
            $text = [IO.File]::ReadAllText($report)
            $statusOk = $text -match [regex]::Escape("- Status: **$($c.Expected)**")
        }
        if ($code -eq $c.Code -and $statusOk) {
            Write-Host "[PASS] $($c.Name)" -ForegroundColor Green
            $passed++
        } else {
            Write-Host "[FAIL] $($c.Name) (expected $($c.Expected)/$($c.Code), exit=$code)" -ForegroundColor Red
            $output | ForEach-Object { Write-Host $_ }
            $failed++
        }
    }
} finally {
    Remove-Item -LiteralPath $fixtureDir -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "Mutation report parser tests: $passed/$($cases.Count) passed"
if ($failed -gt 0) { exit 1 }
exit 0
