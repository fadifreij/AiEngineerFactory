# Runs every check in .harness/verify.json and exits 1 unless all of them pass.
# Usage: powershell -NoProfile -File scripts/verify.ps1 [-Group backend]
param([string]$Group = 'all')
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$checks = @((Get-Content -Raw (Join-Path $root '.harness/verify.json') | ConvertFrom-Json).checks)
if ($Group -ne 'all') { $checks = @($checks | Where-Object { $_.group -eq $Group }) }
if ($checks.Count -eq 0) { Write-Host "No checks found for group '$Group'."; exit 2 }

$runDir = Join-Path $root ('.harness/runs/' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force $runDir | Out-Null

$status = @{}
$rows = foreach ($c in $checks) {
    if ($c.needs -and $status.ContainsKey($c.needs) -and $status[$c.needs] -ne 'PASS') {
        $status[$c.name] = 'SKIPPED'
        Write-Host ("SKIPPED {0} ({1} did not pass)" -f $c.name, $c.needs)
        [pscustomobject]@{ Check = $c.name; Result = 'SKIPPED'; Exit = '-'; Seconds = 0; Command = $c.run }
        continue
    }
    $log = Join-Path $runDir ($c.name + '.log')
    $timer = [Diagnostics.Stopwatch]::StartNew()
    Push-Location (Join-Path $root $c.dir)
    # cmd handles the redirect because Windows PowerShell turns native stderr into errors.
    try { cmd /c "$($c.run) > `"$log`" 2>&1"; $code = $LASTEXITCODE } finally { Pop-Location }
    $status[$c.name] = if ($code -eq 0) { 'PASS' } else { 'FAIL' }
    Write-Host ("{0,-7} {1} ({2:n0}s)" -f $status[$c.name], $c.name, $timer.Elapsed.TotalSeconds)
    if ($code -ne 0) {
        Write-Host "--- last lines of $log"
        Get-Content $log -Tail 25 | ForEach-Object { Write-Host "    $_" }
    }
    [pscustomobject]@{ Check = $c.name; Result = $status[$c.name]; Exit = $code; Seconds = [int]$timer.Elapsed.TotalSeconds; Command = $c.run }
}

$bad = @($rows | Where-Object { $_.Result -ne 'PASS' }).Count
$verdict = if ($bad -eq 0) { 'PASS' } else { 'FAIL' }
$changed = @(git -C $root status --porcelain).Count
$summary = @("# Verify: $verdict", '', "- Group: $Group", "- Commit: $(git -C $root rev-parse HEAD)", "- Uncommitted files: $changed", '', '| Check | Result | Exit | Seconds | Command |', '|---|---|---|---|---|')
$summary += $rows | ForEach-Object { "| $($_.Check) | $($_.Result) | $($_.Exit) | $($_.Seconds) | ``$($_.Command)`` |" }
$summary | Set-Content -Encoding utf8 (Join-Path $runDir 'summary.md')

Write-Host "VERIFY: $verdict  ($runDir)"
if ($bad -ne 0) { exit 1 }
exit 0
